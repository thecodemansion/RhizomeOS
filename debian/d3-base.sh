#!/bin/bash
# D3 · Sistema base Debian 13 con mmdebstrap (en el LFS, los capítulos 3 a 8: horas de compilar).
# Aquí no se compila nada: mmdebstrap descarga los paquetes ya hechos de Debian, comprueba sus firmas
# y los instala en el subvolumen @. Es lo que hace Kali, y por eso todo lo de Debian funciona igual.
#
# Variante «minbase» (lo imprescindible más apt) y, encima, solo lo que se nombra en PAQUETES.
# El cargador de arranque (GRUB) va en D5, con la partición EFI ya montada.
source "$(dirname "$0")/comun.sh"
capitulo D3 "Sistema base Debian 13"

montar_raiz
if [ -e "$R/etc/debian_version" ]; then
    echo "Ya hay un Debian en el disco: $(cat "$R/etc/debian_version")"; exit 0
fi
if [ -n "$(ls -A "$R")" ]; then
    echo "ERROR: $R no está vacío y no tiene un Debian completo: un intento a medias. Revísalo a mano."; ls -A "$R"; exit 1
fi

# De dónde salen los paquetes: Debian 13 y sus actualizaciones normales y de seguridad.
# non-free-firmware: el firmware de tarjetas de red y gráficas, para cuando arranque en máquinas reales.
F=$(mktemp -d)/debian.sources
cat > "$F" << EOF
Types: deb
URIs: $ESPEJO
Suites: $SUITE $SUITE-updates
Components: main non-free-firmware
Signed-By: $LLAVERO

Types: deb
URIs: $SEGURIDAD
Suites: $SUITE-security
Components: main non-free-firmware
Signed-By: $LLAVERO
EOF

PAQUETES=(
    # arranque y núcleo (el kernel de Debian; en D5 se comprueba que trae Landlock y hv_sock)
    systemd-sysv udev kmod linux-image-amd64 initramfs-tools zstd
    # disco
    btrfs-progs dosfstools
    # red: systemd-networkd ya viene con systemd; el DNS lo hace systemd-resolved
    systemd-resolved systemd-timesyncd libnss-myhostname iproute2 iputils-ping ca-certificates curl
    # idioma, teclado, consola y hora
    locales console-setup keyboard-configuration tzdata
    # Hyper-V: el sistema le pasa a Windows su IP y su nombre, y permite copias en caliente
    hyperv-daemons
    # lo mínimo para trabajar
    dbus sudo less nano bash-completion procps man-db debian-archive-keyring
)
mmdebstrap --variant=minbase --include="$(IFS=,; echo "${PAQUETES[*]}")" \
    --aptopt='Acquire::Retries "3"' "$SUITE" "$R" "$F"

echo "-- Resultado"
echo "Debian $(cat "$R/etc/debian_version"), $(chroot "$R" dpkg-query -W -f '.\n' | wc -l) paquetes, $(du -sh --exclude=proc "$R" | cut -f1)"
ls "$R/boot"
