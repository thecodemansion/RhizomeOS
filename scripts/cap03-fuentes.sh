#!/bin/bash
# Capítulo 3: paquetes y parches. Se ejecuta como root en Ubuntu-24.04, con /mnt/lfs montado.
# Descarga todo lo de libro/wget-list (LFS 13.1-systemd) a $LFS/sources y comprueba los md5.
# Si la web original de un paquete falla, lo baja del espejo de LFS (ftp.osuosl.org),
# que guarda todos los paquetes de cada versión del libro.
set -uo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)        # .../linux-from-scratch
LIBRO=$AQUI/libro
ESPEJO=https://ftp.osuosl.org/pub/lfs/lfs-packages/13.1

# WSL apaga la distro cuando nadie la usa y se pierde el montaje: se vuelve a montar.
# (Si tampoco está enganchado el disco, porque se ha reiniciado el PC, falla y hay que
#  lanzar antes scripts\montar-disco.ps1 desde Windows.)
mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh" || exit 1

mkdir -pv $LFS/sources
chmod -v a+wt $LFS/sources
cp -v "$LIBRO/md5sums" $LFS/sources/md5sums

# 1) Webs originales, como dice el libro
wget --input-file="$LIBRO/wget-list" --continue --directory-prefix=$LFS/sources \
     --no-verbose --tries=3 --timeout=60 2>&1 | grep -v '^\s*$' | tail -n 200

# 2) Lo que falte, del espejo de LFS
cd $LFS/sources
faltan=0
while read -r sum fich; do
    if [ ! -s "$fich" ] || ! echo "$sum  $fich" | md5sum -c --quiet - >/dev/null 2>&1; then
        echo ">> $fich: falta o está mal, lo bajo del espejo"
        rm -f "$fich"
        wget --no-verbose --tries=3 --timeout=60 "$ESPEJO/$fich" || faltan=$((faltan+1))
    fi
done < md5sums

# 3) Comprobación final de todo
echo "===== md5sum -c ====="
if md5sum -c md5sums | grep -v ': OK$'; then
    echo "HAY PAQUETES MAL O SIN BAJAR (arriba)"; exit 1
fi
chown root:root $LFS/sources/*
echo "OK: $(wc -l < md5sums) paquetes y parches verificados. Ocupan $(du -sh $LFS/sources | cut -f1)."
