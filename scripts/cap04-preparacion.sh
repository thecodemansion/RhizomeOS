#!/bin/bash
# Capítulo 4: estructura mínima de carpetas en $LFS, usuario lfs y su entorno.
# Se ejecuta como root en Ubuntu-24.04, con /mnt/lfs montado. Se puede repetir sin daño.
set -euo pipefail
export LFS=/mnt/lfs
# WSL apaga la distro cuando nadie la usa y se pierde el montaje: se vuelve a montar.
mountpoint -q $LFS || bash "$(dirname "$0")/lfs-disco.sh"

# 4.2 Jerarquía mínima (bin, lib y sbin son enlaces a usr/, como en las distros actuales)
mkdir -pv $LFS/{etc,var} $LFS/usr/{bin,lib,sbin}
for i in bin lib sbin; do
    [ -L $LFS/$i ] || ln -sv usr/$i $LFS/$i
done
case $(uname -m) in
    x86_64) mkdir -pv $LFS/lib64 ;;
esac
mkdir -pv $LFS/tools          # aquí irá el compilador cruzado del capítulo 5

# 4.3 Usuario lfs: compila los capítulos 5 y 6 sin privilegios, para que un error
#     en un paquete no pueda instalar nada en el Ubuntu anfitrión.
getent group lfs >/dev/null || groupadd lfs
getent passwd lfs >/dev/null || useradd -s /bin/bash -g lfs -m -k /dev/null lfs
chown -v lfs $LFS/{usr{,/*},var,etc,tools}
case $(uname -m) in
    x86_64) chown -v lfs $LFS/lib64 ;;
esac

# 4.4 Entorno del usuario lfs (para cuando se entre a mano con «su - lfs»).
#     Los scripts de compilación no usan estos archivos: arrancan con «env -i» y el mismo entorno.
cat > /home/lfs/.bash_profile << "EOF"
exec env -i HOME=$HOME TERM=$TERM PS1='\u:\w\$ ' /bin/bash
EOF
cat > /home/lfs/.bashrc << EOF
set +h
umask 022
LFS=/mnt/lfs
LC_ALL=POSIX
LFS_TGT=\$(uname -m)-lfs-linux-gnu
PATH=/usr/bin
if [ ! -L /bin ]; then PATH=/bin:\$PATH; fi
PATH=\$LFS/tools/bin:\$PATH
CONFIG_SITE=\$LFS/usr/share/config.site
export LFS LC_ALL LFS_TGT PATH CONFIG_SITE
export MAKEFLAGS=-j$(nproc)
EOF
chown lfs:lfs /home/lfs/.bash_profile /home/lfs/.bashrc

# El libro pide apartar /etc/bash.bashrc del anfitrión para que no contamine el entorno de lfs.
# No lo hacemos: los scripts compilan con un entorno limpio (env -i) que no lee ese archivo,
# y así el Ubuntu anfitrión queda como estaba.
echo "OK: estructura y usuario lfs listos."
ls -la $LFS
