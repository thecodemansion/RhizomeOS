# Engancha el disco del LFS (disco\lfs.vhdx) a WSL2 y lo monta en /mnt/lfs dentro de Ubuntu-24.04.
# Si el disco no existe, lo crea (VHDX dinámico de 40 GB: ocupa solo lo que se usa).
#
# Enganchar un disco a WSL exige administrador: si no lo eres, el script se relanza
# a sí mismo y Windows pide confirmación (UAC). Hay que repetirlo tras reiniciar el PC
# o tras «wsl --shutdown»; mientras WSL siga encendido, el disco sigue enganchado.
#
# Uso:  powershell -ExecutionPolicy Bypass -File scripts\montar-disco.ps1
param([switch]$Elevado)

$base = Split-Path -Parent $PSScriptRoot
$vhdx = Join-Path $base 'disco\lfs.vhdx'
$log  = Join-Path $base 'logs\montar-disco.log'
$distro = 'Ubuntu-24.04'

$yo = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$esAdmin = $yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin) {
    # 1) Parte que necesita administrador: crear el VHDX y engancharlo a WSL.
    $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
         -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevado"
    if (Test-Path $log) { Get-Content $log }
    if ($p.ExitCode -ne 0) { Write-Error "Fallo al enganchar el disco (código $($p.ExitCode))"; exit $p.ExitCode }

    # 2) Parte normal: particionar (solo la primera vez) y montar dentro de Ubuntu.
    $sh = '/mnt/' + ($PSScriptRoot.Substring(0,1).ToLower()) + ($PSScriptRoot.Substring(2) -replace '\\','/') + '/lfs-disco.sh'
    wsl.exe -d $distro -u root -- bash $sh
    exit $LASTEXITCODE
}

# --- A partir de aquí corre como administrador ---
$out = @()
try {
    if (-not (Test-Path $vhdx)) {
        $dp = Join-Path $env:TEMP 'lfs-diskpart.txt'
        "create vdisk file=`"$vhdx`" maximum=40960 type=expandable" | Set-Content -Encoding ascii $dp
        $out += "Creando $vhdx (dinámico, máximo 40 GB)"
        $out += (diskpart /s $dp | Out-String)
        Remove-Item $dp -ErrorAction SilentlyContinue
        if (-not (Test-Path $vhdx)) { throw "diskpart no ha creado el VHDX" }
    }
    $r = (& wsl.exe --mount --vhd "$vhdx" --bare 2>&1 | Out-String) -replace "`0",''
    $code = $LASTEXITCODE
    $out += "wsl --mount: código $code  $r"
    # Si ya estaba enganchado, WSL devuelve error pero no es un problema.
    if ($code -ne 0 -and $r -notmatch 'already|ya est|ERROR_SHARING_VIOLATION|in use|en uso') { $out | Set-Content -Encoding utf8 $log; exit 2 }
    $out | Set-Content -Encoding utf8 $log
    exit 0
} catch {
    $out += "ERROR: $_"
    $out | Set-Content -Encoding utf8 $log
    exit 1
}
