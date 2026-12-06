#!/bin/bash
# D1 · Anfitrión: lo que necesita el Ubuntu-24.04 de WSL para montar un Debian (en el LFS, el capítulo 2).
#  - mmdebstrap: monta un Debian en una carpeta descargando los paquetes ya hechos (no compila nada).
#  - debian-archive-keyring: las llaves con las que Debian firma su archivo; sin ellas apt no se fía.
#  - btrfs-progs, dosfstools y gdisk: para el disco (btrfs, la partición EFI en FAT32 y la tabla GPT).
source "$(dirname "$0")/comun.sh"
capitulo D1 "Anfitrión"

apt-get update -qq
apt-get install -y --no-install-recommends mmdebstrap debian-archive-keyring btrfs-progs dosfstools gdisk gpg curl
echo "-- Versiones"
mmdebstrap --version
mkfs.btrfs --version | head -1

# El llavero de Ubuntu es de 2023. Debian firma su archivo con varias llaves a la vez, entre ellas la de
# Debian 12, así que debería valer para Debian 13. Se comprueba con la firma real y con el criterio de apt:
# basta una firma buena de una llave de confianza y ninguna mala (gpgv, en cambio, falla en cuanto no
# puede comprobar una). Si no valiera, se para aquí, antes de tocar ningún disco.
echo "-- ¿Valen estas llaves para la firma de Debian 13 ($SUITE)?"
T=$(mktemp -d)
curl -fsSL "$ESPEJO/dists/$SUITE/InRelease" -o "$T/InRelease"
gpgv --status-fd 1 --keyring "$LLAVERO" "$T/InRelease" > "$T/estado" 2> "$T/gpgv" || true
cat "$T/gpgv"
if grep -q '^\[GNUPG:\] GOODSIG' "$T/estado" && ! grep -qE '^\[GNUPG:\] (BADSIG|EXPKEYSIG|REVKEYSIG)' "$T/estado"; then
    echo "Firma correcta: $(grep '^\[GNUPG:\] GOODSIG' "$T/estado" | cut -d' ' -f4-)"
else
    echo "ERROR: el llavero de Debian de Ubuntu no verifica $SUITE. Hace falta uno más nuevo."; exit 1
fi
rm -rf "$T"
