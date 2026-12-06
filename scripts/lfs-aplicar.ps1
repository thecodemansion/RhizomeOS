# Aplica cambios al LFS en un solo paso y con un solo permiso de administrador (UAC):
#   1. apaga la maquina virtual "Rhizome LFS" (apagado ordenado, como el boton Apagar de Hyper-V);
#   2. engancha su disco a WSL y hace, con scripts/lfs-aplicar.sh, lo indicado: paquetes de BLFS
#      (curl, wget...), scripts (scripts/blfs/NN-algo.sh) y variables NOMBRE=valor para los scripts;
#   3. suelta el disco y vuelve a arrancar la maquina, esperando a que diga su nombre y su IP.
# Uso:  powershell -ExecutionPolicy Bypass -File scripts\lfs-aplicar.ps1 curl wget scripts/blfs/02-perfil-d.sh [...]
param([switch]$Elevado, [Parameter(ValueFromRemainingArguments = $true)][string[]]$Scripts)

$base = Split-Path -Parent $PSScriptRoot
$vhdx = Join-Path $base 'disco\lfs.vhdx'
$log  = Join-Path $base 'logs\lfs-aplicar.log'
$distro = 'Ubuntu-24.04'
$vm = 'Rhizome LFS'
if (-not $Scripts) { Write-Error 'Uso: lfs-aplicar.ps1 <paquete BLFS | scripts/blfs/NN-algo.sh | NOMBRE=valor> [...]'; exit 1 }

$yo = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin) {
    $lista = ($Scripts | ForEach-Object { "`"$_`"" }) -join ' '
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
         -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado $lista"
    if (Test-Path $log) { Get-Content $log }
    exit $p.ExitCode
}

# --- A partir de aqui corre como administrador ---
$out = @("== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Aplicar al LFS: $($Scripts -join ', ')")
function Apunta($t) { $script:out += $t; $script:out | Set-Content -Encoding utf8 $log }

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
    # 1. Apagar
    $m = Get-VM -Name $vm -ErrorAction Stop
    if ($m.State -ne 'Off') {
        Apunta "Apagando $vm (apagado ordenado)..."
        Stop-VM -Name $vm -Force -Confirm:$false
        $fin = (Get-Date).AddMinutes(2)
        while ((Get-VM -Name $vm).State -ne 'Off') {
            if ((Get-Date) -gt $fin) { throw "La maquina no se ha apagado en 2 minutos: no toco el disco" }
            Start-Sleep -Seconds 2
        }
    }
    Apunta "Apagada."

    # 2. Enganchar el disco a WSL y aplicar los scripts
    $r = (& wsl.exe --mount --vhd "$vhdx" --bare 2>&1 | Out-String) -replace "`0",''
    Apunta "wsl --mount: codigo $LASTEXITCODE $($r.Trim())"
    $sh = '/mnt/' + ($PSScriptRoot.Substring(0,1).ToLower()) + ($PSScriptRoot.Substring(2) -replace '\\','/') + '/lfs-aplicar.sh'
    $salida = (& wsl.exe -d $distro -u root -- bash $sh @Scripts 2>&1 | Out-String) -replace "`0",''
    $codigo = $LASTEXITCODE
    Apunta $salida.TrimEnd()
    $r = (& wsl.exe --unmount "$vhdx" 2>&1 | Out-String) -replace "`0",''
    Apunta "wsl --unmount: codigo $LASTEXITCODE $($r.Trim())"
    if ($codigo -ne 0) { Apunta "FALLO al aplicar (codigo $codigo): la maquina se queda apagada"; exit 2 }

    # 3. Arrancar y esperar a que diga su nombre y su IP
    Start-VM -Name $vm
    Apunta "Arrancada. Esperando a que diga su nombre y su IP..."
    $fin = (Get-Date).AddMinutes(3)
    do {
        Start-Sleep -Seconds 5
        $d = Datos-Invitado
        $ips = (Get-VMNetworkAdapter -VMName $vm).IPAddresses | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' }
    } until (($d['FullyQualifiedDomainName'] -and $ips) -or (Get-Date) -gt $fin)
    Apunta "Nombre: $($d['FullyQualifiedDomainName']) - IP: $($ips -join ', ') - latido: $((Get-VM -Name $vm).Heartbeat)"
    if (-not ($d['FullyQualifiedDomainName'] -and $ips)) { Apunta "FALLO: no ha dicho su nombre o su IP a tiempo"; exit 3 }
    Apunta "== OK"
    exit 0
} catch {
    Apunta "ERROR: $_"
    exit 1
}
