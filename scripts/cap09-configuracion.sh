#!/bin/bash
# Capítulo 9 de LFS 13.1-systemd: configuración del sistema, con las decisiones de Rhizome OS.
# En el libro este capítulo son ejemplos para rellenar a mano; aquí van ya rellenos. Se ejecuta
# como root en el anfitrión (WSL) cuando el capítulo 8 ha terminado; trabaja dentro del chroot.
#
# Decisiones (06-12-2026):
#   - Nombre: rhizome-XXXXXXXX. systemd sustituye cada «?» de /etc/hostname por un dígito hexadecimal
#     sacado del machine-id (hostname(5)): cada máquina tiene el suyo, único y estable.
#   - Red: DHCP en cualquier interfaz cableada, con systemd-networkd y systemd-resolved.
#   - root: la contraseña la elige el usuario al instalar. Sin instalador (instalación desatendida)
#     es «toor», caducada: hay que cambiarla en el primer inicio de sesión.
#   - Idioma: en_US.UTF-8 y es_ES.UTF-8 generados; esta imagen de pruebas arranca en español
#     con teclado español. El instalador lo preguntará.
#   - Reloj: UTC (lo que el libro da por defecto), sin /etc/adjtime.
set -euo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh"
[ -x $LFS/usr/lib/systemd/systemd ] || { echo "Falta systemd: el capítulo 8 no ha terminado"; exit 1; }

# Sistemas de archivos virtuales del kernel, si no siguen montados del capítulo 8
mountpoint -q $LFS/dev     || mount -v --bind /dev $LFS/dev
mountpoint -q $LFS/dev/pts || mount -vt devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mountpoint -q $LFS/proc    || mount -vt proc proc $LFS/proc
mountpoint -q $LFS/sys     || mount -vt sysfs sysfs $LFS/sys
mountpoint -q $LFS/run     || mount -vt tmpfs tmpfs $LFS/run

mkdir -p "$AQUI/logs"
chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin \
    /bin/bash -euo pipefail <<'DENTRO' 2>&1 | tee "$AQUI/logs/cap09-configuracion.log"

echo "== 9.2 Red: DHCP con systemd-networkd"
cat > /etc/systemd/network/10-dhcp.network << "EOF"
# Rhizome OS: DHCP en cualquier interfaz cableada
[Match]
Name=en* eth*

[Network]
DHCP=yes

[DHCPv4]
UseDomains=true
EOF
# DNS a través de systemd-resolved (el preset de systemd ya lo activa)
ln -sfv ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

echo "== 9.2 Nombre de la máquina"
echo 'rhizome-????????' > /etc/hostname
# El propio nombre lo resuelve «myhostname» de /etc/nsswitch.conf; aquí solo lo fijo
cat > /etc/hosts << "EOF"
127.0.0.1  localhost
::1        localhost ip6-localhost ip6-loopback
ff02::1    ip6-allnodes
ff02::2    ip6-allrouters
EOF

echo "== 9.6 Consola: teclado español"
cat > /etc/vconsole.conf << "EOF"
KEYMAP=es
FONT=Lat2-Terminus16
EOF

echo "== 9.7 Idioma"
localedef -i es_ES -f UTF-8 es_ES.UTF-8
localedef -i en_US -f UTF-8 en_US.UTF-8
cat > /etc/locale.conf << "EOF"
LANG=es_ES.UTF-8
EOF
# /etc/profile del libro: en la consola de texto (TERM=linux) usa C.UTF-8, que sus fuentes sí pueden mostrar
cat > /etc/profile << "EOF"
for i in $(locale); do
  unset ${i%=*}
done

if [[ "$TERM" = linux ]]; then
  export LANG=C.UTF-8
else
  source /etc/locale.conf

  for i in $(locale); do
    key=${i%=*}
    if [[ -v $key ]]; then
      export $key
    fi
  done
fi
EOF

echo "== 9.8 /etc/inputrc (tal cual el libro)"
cat > /etc/inputrc << "EOF"
# Modified by Chris Lynn <roryo@roryo.dynup.net>

# Allow the command prompt to wrap to the next line
set horizontal-scroll-mode Off

# Enable 8-bit input
set meta-flag On
set input-meta On

# Turns off 8th bit stripping
set convert-meta Off

# Keep the 8th bit for display
set output-meta On

# none, visible or audible
set bell-style none

# All of the following map the escape sequence of the value
# contained in the 1st argument to the readline specific functions
"\eOd": backward-word
"\eOc": forward-word

# for linux console
"\e[1~": beginning-of-line
"\e[4~": end-of-line
"\e[5~": beginning-of-history
"\e[6~": end-of-history
"\e[3~": delete-char
"\e[2~": quoted-insert

# for xterm
"\eOH": beginning-of-line
"\eOF": end-of-line

# for Konsole
"\e[H": beginning-of-line
"\e[F": end-of-line
EOF

echo "== 9.9 /etc/shells"
cat > /etc/shells << "EOF"
/bin/sh
/bin/bash
EOF

echo "== 9.10 Que la primera consola no se borre al arrancar (se ven los mensajes del arranque)"
mkdir -pv /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/noclear.conf << "EOF"
[Service]
TTYVTDisallocate=no
EOF

echo "== root: contraseña de la instalación desatendida, caducada"
echo 'root:toor' | chpasswd
chage -d 0 root   # obliga a cambiarla en el primer inicio de sesión

echo "== Comprobación"
cat /etc/hostname /etc/locale.conf /etc/vconsole.conf
locale -a | grep -iE '^(es_ES|en_US)\.utf8$'
chage -l root | head -2
DENTRO
echo "Capítulo 9 terminado. Log: logs/cap09-configuracion.log"
