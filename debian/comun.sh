#!/bin/bash
# Común a los capítulos de la imagen Debian de Rhizome OS: cada capítulo lo carga con «source».
# Se ejecuta como root en el anfitrión (el Ubuntu-24.04 de WSL), igual que los scripts del LFS.
set -euo pipefail

AQUI=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
LOGS=$AQUI/logs/debian
R=/mnt/rhizome                        # raíz del sistema nuevo (el subvolumen @) mientras se construye
SUITE=trixie                          # Debian 13
ESPEJO=http://deb.debian.org/debian
SEGURIDAD=http://deb.debian.org/debian-security
LLAVERO=/usr/share/keyrings/debian-archive-keyring.gpg
ETQ_EFI=RHIZOME-EFI                   # etiqueta de la partición EFI (en FAT, 11 caracteres como mucho)
ETQ_RAIZ=rhizome                      # etiqueta del btrfs
TAM=$((64 * 1024 * 1024 * 1024))      # 64 GiB exactos, lo que crea disco.ps1 (dinámico: ocupa lo que se usa)
mkdir -p "$LOGS"

# capitulo D3 "Sistema base": la salida va también a logs/debian/D3.log y, al terminar, se apunta
# en logs/progreso.tsv (el mismo resumen que el LFS) con el tiempo y OK o FALLO.
capitulo() {
    CAP_ID=$1; CAP_TITULO=$2; CAP_INI=$(date +%s)
    exec > >(tee -a "$LOGS/$CAP_ID.log") 2>&1
    echo "== $(date '+%F %T') $CAP_ID $CAP_TITULO"
    trap 'fin_capitulo $?' EXIT
}
fin_capitulo() {
    local rc=$1 estado=OK
    [ "$rc" -eq 0 ] || estado=FALLO
    printf '%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "$CAP_ID" "Debian: $CAP_TITULO" "$estado" \
        "$(( $(date +%s) - CAP_INI ))" >> "$AQUI/logs/progreso.tsv"
    echo "== $CAP_ID: $estado"
}

dispositivo() { blkid -t "LABEL=$1" -o device 2>/dev/null | head -1 || true; }

# Monta solo el subvolumen @ en $R (mmdebstrap quiere la raíz vacía, sin nada montado dentro)
montar_raiz() {
    mountpoint -q "$R" && return 0
    local raiz; raiz=$(dispositivo "$ETQ_RAIZ")
    [ -n "$raiz" ] || { echo "No encuentro el disco de Rhizome (btrfs «$ETQ_RAIZ»): ejecuta antes debian\\disco.ps1"; exit 1; }
    mkdir -p "$R"
    mount -o subvol=@,compress=zstd:1,noatime "$raiz" "$R"
}

# Monta todo, como quedará en el fstab: @ en /, @home, @snapshots y la partición EFI
montar() {
    montar_raiz
    local raiz efi; raiz=$(dispositivo "$ETQ_RAIZ"); efi=$(dispositivo "$ETQ_EFI")
    [ -n "$efi" ] || { echo "No encuentro la partición EFI «$ETQ_EFI»"; exit 1; }
    mkdir -p "$R/home" "$R/.snapshots" "$R/boot/efi"
    mountpoint -q "$R/home"       || mount -o subvol=@home,compress=zstd:1,noatime "$raiz" "$R/home"
    mountpoint -q "$R/.snapshots" || mount -o subvol=@snapshots,noatime "$raiz" "$R/.snapshots"
    mountpoint -q "$R/boot/efi"   || mount -o umask=0077 "$efi" "$R/boot/efi"
}

# Sistemas de archivos del kernel para entrar con chroot (como en el capítulo 7 del LFS)
montar_kernfs() {
    mountpoint -q "$R/dev"     || mount --bind /dev "$R/dev"
    mountpoint -q "$R/dev/pts" || mount -t devpts devpts -o gid=5,mode=0620 "$R/dev/pts"
    mountpoint -q "$R/proc"    || mount -t proc proc "$R/proc"
    mountpoint -q "$R/sys"     || mount -t sysfs sysfs "$R/sys"
    mountpoint -q "$R/run"     || mount -t tmpfs tmpfs "$R/run"
}

# Ejecuta dentro del sistema nuevo el script que llegue por la entrada estándar
dentro() {
    chroot "$R" /usr/bin/env -i HOME=/root TERM="${TERM:-xterm}" LANG=C.UTF-8 \
        PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive /bin/bash -euo pipefail
}

desmontar() { if mountpoint -q "$R"; then umount -R "$R"; fi; }
