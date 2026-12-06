# Engancha el disco de Rhizome OS (disco\rhizome.vhdx) a WSL2 y lo prepara (capitulo D2).
# Si el disco no existe, lo crea: VHDX dinamico de 64 GB (ocupa solo lo que se usa).
#
# Enganchar un disco a WSL exige administrador: si no lo eres, el script se relanza
# a si mismo y Windows pide confirmacion (UAC). Hay que repetirlo tras reiniciar el PC,
# tras "wsl --shutdown" y despues de arrancar el sistema en Hyper-V (el disco no puede
# estar a la vez en WSL y en la maquina virtual).
#
# Uso:  powershell -ExecutionPolicy Bypass -File debian\disco.ps1
param([switch]$Elevado)

$base = Split-Path -Parent $PSScriptRoot
$vhdx = Join-Path $base 'disco\rhizome.vhdx'
$log  = Join-Path $base 'logs\debian\disco.log'
$distro = 'Ubuntu-24.04'
$vm = 'Rhizome OS'
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null

$yo = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin) {
    # 1) Parte que necesita administrador: crear el VHDX y engancharlo a WSL.
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
         -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado"
    if (Test-Path $log) { Get-Content $log }
    if ($p.ExitCode -ne 0) { Write-Error "Fallo al enganchar el disco (codigo $($p.ExitCode))"; exit $p.ExitCode }

    # 2) Parte normal: particionar (solo la primera vez) dentro de Ubuntu.
    $sh = '/mnt/' + ($PSScriptRoot.Substring(0,1).ToLower()) + ($PSScriptRoot.Substring(2) -replace '\\','/') + '/d2-disco.sh'
    wsl.exe -d $distro -u root -- bash $sh
    exit $LASTEXITCODE
}

# --- A partir de aqui corre como administrador ---
$out = @()
try {
    $m = Get-VM -Name $vm -ErrorAction SilentlyContinue
    if ($m -and $m.State -ne 'Off') { throw "La maquina virtual '$vm' esta encendida ($($m.State)): apagala antes de enganchar su disco a WSL" }
    if (-not (Test-Path $vhdx)) {
        $dp = Join-Path $env:TEMP 'rhizome-diskpart.txt'
        "create vdisk file=`"$vhdx`" maximum=65536 type=expandable" | Set-Content -Encoding ascii $dp
        $out += "Creando $vhdx (dinamico, maximo 64 GB)"
        $out += (diskpart /s $dp | Out-String)
        Remove-Item $dp -ErrorAction SilentlyContinue
        if (-not (Test-Path $vhdx)) { throw "diskpart no ha creado el VHDX" }
    }
    $r = (& wsl.exe --mount --vhd "$vhdx" --bare 2>&1 | Out-String) -replace "`0",''
    $code = $LASTEXITCODE
    $out += "wsl --mount: codigo $code  $r"
    # Si ya estaba enganchado, WSL devuelve error pero no es un problema.
    if ($code -ne 0 -and $r -notmatch 'already|ya est|ERROR_SHARING_VIOLATION|in use|en uso') { $out | Set-Content -Encoding utf8 $log; exit 2 }
    $out | Set-Content -Encoding utf8 $log
    exit 0
} catch {
    $out += "ERROR: $_"
    $out | Set-Content -Encoding utf8 $log
    exit 1
}
