# Capitulo 11.3 - Primer arranque del LFS en Hyper-V.
# Suelta el disco de WSL, crea la maquina virtual "Rhizome LFS" (1.a generacion: arranque por BIOS,
# porque el disco tiene tabla MBR; 4 GB, 4 procesadores, red del "Default Switch") si no existe,
# y la arranca. Despues espera a que el sistema le pase a Windows su nombre y su IP (demonio KVP
# compilado en el capitulo 11): eso prueba que el kernel, systemd y la red por DHCP funcionan.
#
# Exige administrador: se relanza a si mismo y Windows pide confirmacion (UAC).
# Para volver a trabajar en el disco desde WSL: apagar la maquina y pasar scripts\montar-disco.ps1.
# Uso:  powershell -ExecutionPolicy Bypass -File scripts\lfs-hyperv.ps1
param([switch]$Elevado)

$base = Split-Path -Parent $PSScriptRoot
$vhdx = Join-Path $base 'disco\lfs.vhdx'
$log  = Join-Path $base 'logs\lfs-hyperv.log'
$distro = 'Ubuntu-24.04'
$vm = 'Rhizome LFS'

$yo = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin) {
    # Que no quede nada montado dentro de WSL antes de soltar el disco
    wsl.exe -d $distro -u root -- bash -c 'if mountpoint -q /mnt/lfs; then umount -R /mnt/lfs; fi'
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
         -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado"
    if (Test-Path $log) { Get-Content $log }
    exit $p.ExitCode
}

# --- A partir de aqui corre como administrador ---
$out = @("== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Primer arranque del LFS en Hyper-V")
function Apunta($t) { $script:out += $t; $script:out | Set-Content -Encoding utf8 $log }

# Lo que el sistema invitado cuenta a Hyper-V (nombre, sistema)
function Datos-Invitado {
    $cs = Get-CimInstance -Namespace root\virtualization\v2 -ClassName Msvm_ComputerSystem -Filter "ElementName='$vm'"
    $kvp = Get-CimAssociatedInstance -InputObject $cs -ResultClassName Msvm_KvpExchangeComponent
    $d = @{}
    foreach ($i in $kvp.GuestIntrinsicExchangeItems) {
        $x = [xml]$i
        $n = ($x.INSTANCE.PROPERTY | Where-Object { $_.NAME -eq 'Name' }).VALUE
        $v = ($x.INSTANCE.PROPERTY | Where-Object { $_.NAME -eq 'Data' }).VALUE
        $d[$n] = $v
    }
    return $d
}

try {
    $r = (& wsl.exe --unmount "$vhdx" 2>&1 | Out-String) -replace "`0",''
    Apunta "wsl --unmount: codigo $LASTEXITCODE $($r.Trim())"

    if (-not (Get-VM -Name $vm -ErrorAction SilentlyContinue)) {
        $sw = Get-VMSwitch | Where-Object Name -eq 'Default Switch' | Select-Object -First 1
        if (-not $sw) { $sw = Get-VMSwitch | Select-Object -First 1 }
        $nueva = @{ Name = $vm; Generation = 1; MemoryStartupBytes = 4GB; VHDPath = $vhdx }
        if ($sw) { $nueva.SwitchName = $sw.Name }
        New-VM @nueva | Out-Null
        # Memoria fija: con la dinamica, Hyper-V le quita al invitado la RAM que no usa (hv_balloon) y se
        # queda en 600 MB. glycin limita la memoria de cada decodificador de imagenes al 80 % de la libre
        # menos 200 MB, asi que con la VM encogida el limite se queda en casi nada: xfce4-session aborto y
        # xfwm4 se quedo colgado con la pantalla en negro (06-12-2026)
        Set-VMMemory -VMName $vm -DynamicMemoryEnabled $false -StartupBytes 4GB
        Set-VMProcessor -VMName $vm -Count 4
        Set-VM -Name $vm -AutomaticCheckpointsEnabled $false
        Apunta "Maquina virtual creada: $vm (1.a generacion, BIOS, 4 GB, 4 CPU, red: $($sw.Name))"
    }
    Start-VM -Name $vm
    Apunta "Arrancada. Esperando a que el sistema diga su nombre y su IP (hasta 3 minutos)..."

    $fin = (Get-Date).AddMinutes(3)
    do {
        Start-Sleep -Seconds 5
        $d = Datos-Invitado
        $ips = (Get-VMNetworkAdapter -VMName $vm).IPAddresses | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' }
    } until (($d['FullyQualifiedDomainName'] -and $ips) -or (Get-Date) -gt $fin)

    $m = Get-VM -Name $vm
    Apunta "Estado: $($m.State), latido: $($m.Heartbeat), segundos encendida: $([int]$m.Uptime.TotalSeconds)"
    Apunta "Nombre: $($d['FullyQualifiedDomainName'])"
    Apunta "Sistema: $($d['OSName']) $($d['OSVersion'])"
    Apunta "IP: $($ips -join ', ')"
    if (-not ($d['FullyQualifiedDomainName'] -and $ips)) { Apunta "FALLO: no ha dicho su nombre o su IP a tiempo (mira la consola de la maquina en el Administrador de Hyper-V)"; exit 3 }
    Apunta "== OK"
    exit 0
} catch {
    Apunta "ERROR: $_"
    exit 1
}
