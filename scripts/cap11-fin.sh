#!/bin/bash
# Capítulo 11 de LFS 13.1-systemd: «The End». Pone el nombre y la versión del sistema (11.1) y lo deja
# listo para arrancar (11.3), con dos cosas de Rhizome OS:
#   - /etc/os-release dice Rhizome OS, variante Linux From Scratch (el libro trae un hueco
#     «<your name here>» para el nombre en clave: se pasa como argumento).
#   - El demonio KVP de Hyper-V, compilado desde el propio código del kernel (tools/hv): le pasa a
#     Windows el nombre y la IP del sistema. Es lo que en Debian hace el paquete hyperv-daemons.
# Se ejecuta como root en el anfitrión (WSL) cuando el capítulo 10 ha terminado.
# Uso: cap11-fin.sh [nombre-en-clave]
set -euo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
CLAVE=${1:-}
mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh"
[ -e $LFS/boot/vmlinuz-7.1.8-lfs-13.1-systemd ] || { echo "Falta el kernel: el capítulo 10 no ha terminado"; exit 1; }

mountpoint -q $LFS/dev     || mount -v --bind /dev $LFS/dev
mountpoint -q $LFS/dev/pts || mount -vt devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mountpoint -q $LFS/proc    || mount -vt proc proc $LFS/proc
mountpoint -q $LFS/sys     || mount -vt sysfs sysfs $LFS/sys
mountpoint -q $LFS/run     || mount -vt tmpfs tmpfs $LFS/run

chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin CLAVE="$CLAVE" \
    /bin/bash -euo pipefail <<'DENTRO' 2>&1 | tee "$AQUI/logs/cap11-fin.log"

echo "== 11.1 Nombre y versión del sistema"
echo 13.1-systemd > /etc/lfs-release
cat > /etc/lsb-release << EOF
DISTRIB_ID="Rhizome OS"
DISTRIB_RELEASE="0.1"
DISTRIB_CODENAME="$CLAVE"
DISTRIB_DESCRIPTION="Rhizome OS 0.1 (Linux From Scratch 13.1-systemd)"
EOF
cat > /etc/os-release << EOF
NAME="Rhizome OS"
VERSION="0.1${CLAVE:+ ($CLAVE)}"
ID=rhizome
VERSION_ID="0.1"
VERSION_CODENAME="$CLAVE"
VARIANT="Linux From Scratch 13.1-systemd"
VARIANT_ID=lfs
PRETTY_NAME="Rhizome OS 0.1${CLAVE:+ «$CLAVE»} (LFS 13.1-systemd)"
HOME_URL="https://github.com/thecodemansion/RhizomeOS"
RELEASE_TYPE="experimental"
EOF
cat /etc/os-release

echo "== Hyper-V: demonio KVP (nombre e IP para Windows), desde el código del kernel"
cd /sources/linux-7.1.8/tools/hv
make clean >/dev/null 2>&1 || true
make            # compila también los demonios de copias (VSS) y de archivos (fcopy); de momento solo se instala KVP
install -v -m755 hv_kvp_daemon /usr/sbin/hv_kvp_daemon
cat > /etc/systemd/system/hv-kvp-daemon.service << "EOF"
[Unit]
Description=Hyper-V KVP: pasa a Windows el nombre y la IP del sistema
ConditionPathExists=/dev/vmbus/hv_kvp
After=network.target

[Service]
ExecStart=/usr/sbin/hv_kvp_daemon -n

[Install]
WantedBy=multi-user.target
EOF
systemctl enable hv-kvp-daemon
DENTRO

echo "== 11.3 Desmontar, para arrancar el disco en Hyper-V"
umount -R $LFS
echo "Capítulo 11 listo. Log: logs/cap11-fin.log. Siguiente: scripts\\lfs-hyperv.ps1 (arranque en Hyper-V)"
