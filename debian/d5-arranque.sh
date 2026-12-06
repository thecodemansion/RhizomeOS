#!/bin/bash
# D5 · Arranque (en el LFS, el capítulo 10): fstab, GRUB para UEFI con arranque seguro, e initramfs.
#  - Arranque seguro: shim, firmado por Microsoft, carga el GRUB firmado por Debian, que carga el kernel
#    firmado por Debian. Así arranca en Hyper-V de 2.ª generación y en PCs con Secure Boot sin tocar nada.
#  - GRUB se instala dos veces en la partición EFI: en EFI/debian (lo normal) y en EFI/BOOT (la ruta de
#    «disco extraíble», la única que un firmware recién creado mira sin entradas en su NVRAM).
source "$(dirname "$0")/comun.sh"
capitulo D5 "Arranque: fstab, GRUB e initramfs"
montar
montar_kernfs

UUID_RAIZ=$(blkid -s UUID -o value "$(dispositivo "$ETQ_RAIZ")")
UUID_EFI=$(blkid -s UUID -o value "$(dispositivo "$ETQ_EFI")")
cat > "$R/etc/fstab" << EOF
# Rhizome OS. Un único btrfs con subvolúmenes (@ el sistema, @home, @snapshots) y la partición EFI.
UUID=$UUID_RAIZ  /            btrfs  subvol=@,compress=zstd:1,noatime      0  0
UUID=$UUID_RAIZ  /home        btrfs  subvol=@home,compress=zstd:1,noatime  0  0
UUID=$UUID_RAIZ  /.snapshots  btrfs  subvol=@snapshots,noatime             0  0
UUID=$UUID_EFI   /boot/efi    vfat   umask=0077                            0  1
EOF
cat "$R/etc/fstab"

# DNS para apt dentro del chroot: el sistema nuevo pregunta a systemd-resolved, que aquí no corre.
# Se le da el resolv.conf del anfitrión en /run, que es un tmpfs y desaparece al desmontar.
mkdir -p "$R/run/systemd/resolve"
cp /etc/resolv.conf "$R/run/systemd/resolve/stub-resolv.conf"

dentro << 'DENTRO'
echo "== Drivers de Hyper-V en el initramfs (bus, disco, red y teclado)"
cat > /etc/initramfs-tools/modules << "EOF"
# Rhizome OS: para arrancar en Hyper-V
hv_vmbus
hv_storvsc
hv_netvsc
hyperv_keyboard
EOF

echo "== GRUB para UEFI con arranque seguro"
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d   # que no arranque servicios
cat << "EOF" | debconf-set-selections
grub-efi-amd64 grub2/update_nvram boolean false
grub-efi-amd64 grub2/force_efi_extra_removable boolean true
EOF
apt-get update -q
apt-get install -y -q grub-efi-amd64 grub-efi-amd64-signed shim-signed efibootmgr
rm -f /usr/sbin/policy-rc.d
cat > /etc/default/grub.d/rhizome.cfg << "EOF"
# Rhizome OS
GRUB_TIMEOUT=3
GRUB_DISABLE_OS_PROBER=true
EOF
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=debian --uefi-secure-boot --no-nvram
grub-install --target=x86_64-efi --efi-directory=/boot/efi --uefi-secure-boot --no-nvram --removable

echo "== initramfs y menú de GRUB"
update-initramfs -u -k all
update-grub
apt-get clean

echo "== Comprobación"
find /boot/efi -type f | sort
grep -m2 -E '^\s*linux\s' /boot/grub/grub.cfg
echo "-- Kernel: lo que necesitan los agentes (Landlock, cgroups, eBPF) y Hyper-V (hv_sock, disco, red)"
K=$(ls /boot/config-* | tail -1); echo "$K"
grep -E '^CONFIG_(SECURITY_LANDLOCK|LSM|CGROUP_BPF|BPF_SYSCALL|BTRFS_FS|HYPERV|HYPERV_VSOCKETS|HYPERV_STORAGE|HYPERV_NET)=' "$K"
DENTRO
