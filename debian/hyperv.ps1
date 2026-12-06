# D7 - Primer arranque en Hyper-V (en el LFS, el capitulo 11).
# Suelta el disco de WSL, crea la maquina virtual "Rhizome OS" (2.a generacion, UEFI con arranque
# seguro, 4 GB, 4 procesadores, red del "Default Switch") si no existe, y la arranca.
# Despues espera a que el sistema le pase a Windows su nombre y su IP por el canal de Hyper-V
# (hyperv-daemons): eso prueba que ha arrancado, que tiene red por DHCP y que su nombre es rhizome-XXXXXXXX.
#
# Exige administrador: se relanza a si mismo y Windows pide confirmacion (UAC).
# Uso:  powershell -ExecutionPolicy Bypass -File debian\hyperv.ps1
param([switch]$Elevado)

$base = Split-Path -Parent $PSScriptRoot
$vhdx = Join-Path $base 'disco\rhizome.vhdx'
$log  = Join-Path $base 'logs\debian\D7.log'
$distro = 'Ubuntu-24.04'
$vm = 'Rhizome OS'
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null

$yo = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin) {
    # Que no quede nada montado dentro de WSL antes de soltar el disco
    wsl.exe -d $distro -u root -- bash -c 'if mountpoint -q /mnt/rhizome; then umount -R /mnt/rhizome; fi'
    $ini = Get-Date
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
         -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado"
    if (Test-Path $log) { Get-Content $log }
    $estado = if ($p.ExitCode -eq 0) { 'OK' } else { 'FALLO' }
    $seg = [int]((Get-Date) - $ini).TotalSeconds
    $tsv = Join-Path $base 'logs\progreso.tsv'
    "$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))`tD7`tDebian: Primer arranque en Hyper-V`t$estado`t$seg" |
        Out-File -Append -Encoding utf8 $tsv
    exit $p.ExitCode
}

# --- A partir de aqui corre como administrador ---
$out = @("== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') D7 Primer arranque en Hyper-V")
function Apunta($t) { $script:out += $t; $script:out | Set-Content -Encoding utf8 $log }

# Lo que el sistema invitado cuenta a Hyper-V (nombre, sistema, IP)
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
        $nueva = @{ Name = $vm; Generation = 2; MemoryStartupBytes = 4GB; VHDPath = $vhdx }
        if ($sw) { $nueva.SwitchName = $sw.Name }
        New-VM @nueva | Out-Null
        Set-VMProcessor -VMName $vm -Count 4
        Set-VMFirmware -VMName $vm -EnableSecureBoot On -SecureBootTemplate MicrosoftUEFICertificateAuthority
        Set-VM -Name $vm -AutomaticCheckpointsEnabled $false
        Enable-VMIntegrationService -VMName $vm -Name 'Guest Service Interface' -ErrorAction SilentlyContinue
        Apunta "Maquina virtual creada: $vm (2.a generacion, arranque seguro, 4 GB, 4 CPU, red: $($sw.Name))"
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
    if (-not ($d['FullyQualifiedDomainName'] -and $ips)) { Apunta "FALLO: no ha dicho su nombre o su IP a tiempo"; exit 3 }
    Apunta "== D7: OK"
    exit 0
} catch {
    Apunta "ERROR: $_"
    exit 1
}
