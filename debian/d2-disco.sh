#!/bin/bash
# D2 · Disco (en el LFS, 2.4 a 2.7). Lo lanza disco.ps1 después de enganchar el VHDX de 64 GiB a WSL.
#  - Si ya tiene el btrfs «rhizome»: no toca nada.
#  - Si está completamente vacío (sin firma alguna): tabla GPT, partición EFI y btrfs con subvolúmenes.
#  - Cualquier otra cosa: se para sin tocar nada, para no borrar nunca un disco ajeno.
source "$(dirname "$0")/comun.sh"
capitulo D2 "Disco: GPT, EFI y btrfs"

if [ -n "$(dispositivo "$ETQ_RAIZ")" ]; then
    echo "El disco ya está preparado"; lsblk -o NAME,SIZE,FSTYPE,LABEL "$(dispositivo "$ETQ_RAIZ")"; exit 0
fi

mapfile -t DISCOS < <(lsblk -dbno NAME,SIZE,TYPE | awk -v t="$TAM" '$2==t && $3=="disk"{print "/dev/"$1}')
if [ "${#DISCOS[@]}" -ne 1 ]; then
    echo "ERROR: esperaba un único disco de 64 GiB y hay ${#DISCOS[@]}: ${DISCOS[*]:-ninguno}"; lsblk -o NAME,SIZE,TYPE,LABEL; exit 1
fi
D=${DISCOS[0]}
if [ -n "$(wipefs -n "$D")" ] || [ -n "$(lsblk -no NAME "$D" | tail -n +2)" ]; then
    echo "ERROR: $D tiene datos o particiones y no es el disco de Rhizome. No lo toco."; wipefs -n "$D"; exit 1
fi
echo ">> Disco nuevo y vacío: $D"

# 1: EFI, 512 MiB, FAT32: la lee el firmware UEFI y lleva el cargador de arranque.
# 2: el resto, btrfs. El tipo 8304 es «raíz Linux x86-64» de la especificación de particiones de systemd.
sgdisk -n 1:1MiB:+512MiB -t 1:EF00 -c 1:EFI -n 2:0:0 -t 2:8304 -c 2:rhizome "$D"
partprobe "$D" 2>/dev/null || blockdev --rereadpt "$D" || true
sleep 1
[ -b "${D}1" ] && [ -b "${D}2" ] || { echo "ERROR: no aparecen ${D}1 y ${D}2"; exit 1; }
mkfs.vfat -F 32 -n "$ETQ_EFI" "${D}1"
mkfs.btrfs -L "$ETQ_RAIZ" "${D}2"

# Subvolúmenes: @ es el sistema, @home los usuarios y @snapshots las copias para deshacer.
# Van separados para poder volver atrás el sistema sin perder lo que haya en /home.
T=$(mktemp -d)
mount "${D}2" "$T"
btrfs subvolume create "$T/@"
btrfs subvolume create "$T/@home"
btrfs subvolume create "$T/@snapshots"
btrfs subvolume list "$T"
umount "$T"; rmdir "$T"
lsblk -o NAME,SIZE,FSTYPE,LABEL,PARTLABEL "$D"
