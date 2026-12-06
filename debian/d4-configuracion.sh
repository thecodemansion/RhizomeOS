#!/bin/bash
# D4 · Configuración: las mismas decisiones del capítulo 9 del LFS (06-12-2026), a la manera de Debian.
#   - Nombre: rhizome-XXXXXXXX. systemd sustituye cada «?» de /etc/hostname por un dígito hexadecimal
#     sacado del machine-id (hostname(5)): cada máquina tiene el suyo, único y estable.
#   - machine-id vacío: se genera en el primer arranque, así cada copia de la imagen tiene el suyo
#     (y con él, su propio nombre).
#   - Red: DHCP en cualquier interfaz cableada, con systemd-networkd y systemd-resolved.
#   - root: la contraseña la elige el usuario al instalar. Sin instalador (instalación desatendida)
#     es «toor», caducada: hay que cambiarla en el primer inicio de sesión.
#   - Idioma: en_US.UTF-8 y es_ES.UTF-8 generados; esta imagen de pruebas arranca en español,
#     con teclado español y la hora de Madrid. El instalador lo preguntará.
source "$(dirname "$0")/comun.sh"
capitulo D4 "Configuración"
montar
montar_kernfs

dentro << 'DENTRO'
echo "== Red: DHCP con systemd-networkd"
cat > /etc/systemd/network/10-dhcp.network << "EOF"
# Rhizome OS: DHCP en cualquier interfaz cableada
[Match]
Name=en* eth*

[Network]
DHCP=yes

[DHCPv4]
UseDomains=true
EOF
systemctl enable systemd-networkd systemd-resolved systemd-timesyncd

echo "== Nombre de la máquina"
echo 'rhizome-????????' > /etc/hostname
# El propio nombre lo resuelve «myhostname» de /etc/nsswitch.conf (paquete libnss-myhostname)
cat > /etc/hosts << "EOF"
127.0.0.1  localhost
::1        localhost ip6-localhost ip6-loopback
ff02::1    ip6-allnodes
ff02::2    ip6-allrouters
EOF

echo "== Idioma"
sed -i -E 's/^# *((en_US|es_ES)\.UTF-8 UTF-8)/\1/' /etc/locale.gen
locale-gen
update-locale LANG=es_ES.UTF-8

echo "== Teclado y consola: español"
cat > /etc/default/keyboard << "EOF"
XKBMODEL="pc105"
XKBLAYOUT="es"
XKBVARIANT=""
XKBOPTIONS=""
BACKSPACE="guess"
EOF
cat > /etc/default/console-setup << "EOF"
ACTIVE_CONSOLES="/dev/tty[1-6]"
CHARMAP="UTF-8"
CODESET="Lat15"
FONTFACE="Terminus"
FONTSIZE="8x16"
VIDEOMODE=
EOF
setupcon --save-only || echo "(setupcon no ha podido guardar la caché: la hará en el primer arranque)"

echo "== Hora: Europe/Madrid"
ln -sf /usr/share/zoneinfo/Europe/Madrid /etc/localtime
echo Europe/Madrid > /etc/timezone

echo "== Que la primera consola no se borre al arrancar (se ven los mensajes del arranque)"
mkdir -p /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/noclear.conf << "EOF"
[Service]
TTYVTDisallocate=no
EOF

echo "== «ll» es «ls -l» para todos (decisión del usuario, 06-12-2026)"
# En Debian, /etc/bash.bashrc lo leen todos los shells interactivos (también los de inicio de sesión, vía /etc/profile)
grep -q "^alias ll=" /etc/bash.bashrc || printf "\n# Rhizome OS\nalias ll='ls -l'\n" >> /etc/bash.bashrc

echo "== root: contraseña de la instalación desatendida, caducada"
echo 'root:toor' | chpasswd
chage -d 0 root

echo "== machine-id vacío: lo genera el primer arranque"
: > /etc/machine-id
[ -L /var/lib/dbus/machine-id ] || rm -f /var/lib/dbus/machine-id

echo "== Comprobación"
cat /etc/hostname /etc/default/locale
grep -E '^hosts:' /etc/nsswitch.conf
locale -a | grep -iE '^(es_ES|en_US)\.utf8$'
chage -l root | head -2
ls /etc/apt/sources.list.d/ /etc/systemd/system/multi-user.target.wants/ | tr '\n' ' '; echo
DENTRO
