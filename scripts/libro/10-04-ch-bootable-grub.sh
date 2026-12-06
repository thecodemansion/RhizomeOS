# 10.4. Using GRUB to Set Up the Boot Process
# id: ch-bootable-grub
# avisos: REEMPLAZAR

# --- bloque 1 ---
cd /tmp
grub-mkrescue --output=grub-img.iso
xorriso -as cdrecord -v dev=/dev/cdrw blank=as_needed grub-img.iso

# --- bloque 2 ---
grub-install /dev/sda --target=i386-pc

# --- bloque 3 ---
grub-install --target=x86_64-efi --removable

# --- bloque 4 ---
mountpoint /sys/firmware/efi/efivars ||
  mount -v -t efivarfs efivarfs /sys/firmware/efi/efivars

# --- bloque 5 ---
efibootmgr -c -d /dev/sd<x> \
  -p <y> -L "LFS" -l '\EFI\BOOT\BOOT>.EFI'

# --- bloque 6 ---
umount -v /sys/firmware/efi/efivars

# --- bloque 7 ---
cat > /boot/grub/grub.cfg << "EOF"
# Begin /boot/grub/grub.cfg
set default=0
set timeout=5

insmod part_gpt
insmod ext2

set root=(hd0,2)
set gfxpayload=1024x768x32

menuentry "GNU/Linux, Linux 7.1.8-lfs-13.1-systemd" {
        linux   /boot/vmlinuz-7.1.8-lfs-13.1-systemd root=/dev/sda2 ro
}
EOF
