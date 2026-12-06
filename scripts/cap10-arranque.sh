#!/bin/bash
# Capítulo 10 de LFS 13.1-systemd: hacer el sistema arrancable (fstab, kernel y GRUB), con las decisiones
# de Rhizome OS. Como el capítulo 9, en el libro son pasos para rellenar a mano; aquí van ya rellenos.
# Se ejecuta como root en el anfitrión (WSL) y trabaja dentro del chroot.
#
# Decisiones (06-12-2026):
#   - Arranque por BIOS: el disco del LFS tiene tabla MBR, así que GRUB va en el MBR (target i386-pc) y la
#     máquina virtual de Hyper-V es de 1.ª generación. (Debian, en cambio, arranca por UEFI.)
#   - Sin initramfs, como el libro: el kernel tiene que leer el disco y montar ext4 él solo, así que los
#     drivers del disco (y los de Hyper-V) van compilados dentro (=y), no como módulos.
#   - Configuración del kernel: «make defconfig» (el libro lo propone como punto de partida) y encima
#     tres grupos de opciones: las que exige el libro, las de Hyper-V y las que necesitará Rhizome para
#     limitar a los agentes (Landlock, eBPF en cgroups, nftables). Al final se comprueban una a una.
#   - El root se da por PARTUUID (no /dev/sda1): no depende del orden en que aparezcan los discos.
#   - Sin swap: el disco no tiene partición de intercambio.
set -euo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh"
[ -e $LFS/sources/linux-7.1.8.tar.xz ] || { echo "Falta linux-7.1.8.tar.xz en /sources"; exit 1; }

mountpoint -q $LFS/dev     || mount -v --bind /dev $LFS/dev
mountpoint -q $LFS/dev/pts || mount -vt devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mountpoint -q $LFS/proc    || mount -vt proc proc $LFS/proc
mountpoint -q $LFS/sys     || mount -vt sysfs sysfs $LFS/sys
mountpoint -q $LFS/run     || mount -vt tmpfs tmpfs $LFS/run

# El disco y la partición del LFS, tal como los ve el anfitrión ahora mismo
PART=$(blkid -L LFS)
DISCO=/dev/$(lsblk -no PKNAME "$PART")
UUID=$(blkid -s UUID -o value "$PART")
PARTUUID=$(blkid -s PARTUUID -o value "$PART")
[ "$(lsblk -dbno SIZE "$DISCO")" = $((40 * 1024 * 1024 * 1024)) ] || { echo "ERROR: $DISCO no es el disco de 40 GiB del LFS"; exit 1; }
echo "Disco del LFS: $DISCO · partición $PART · UUID $UUID · PARTUUID $PARTUUID"

mkdir -p "$AQUI/logs"
chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin MAKEFLAGS=-j$(nproc) \
    DISCO="$DISCO" UUID="$UUID" PARTUUID="$PARTUUID" \
    /bin/bash -euo pipefail <<'DENTRO' 2>&1 | tee "$AQUI/logs/cap10-arranque.log"

echo "== 10.2 /etc/fstab"
cat > /etc/fstab << EOF
# Begin /etc/fstab

# file system                                  mount-point  type  options   dump  fsck
#                                                                                 order

UUID=$UUID      /            ext4  defaults  1     1

# End /etc/fstab
EOF
cat /etc/fstab

echo "== 10.3 Linux-7.1.8: preparar el código"
cd /sources
rm -rf linux-7.1.8
tar -xf linux-7.1.8.tar.xz
cd linux-7.1.8
make mrproper
make defconfig

echo "== 10.3 Configuración (en vez de «make menuconfig»)"
C=scripts/config
# 1) Lo que exige el libro
$C -d WERROR -e PSI -d PSI_DEFAULT_DISABLED -d IKHEADERS \
   -e CGROUPS -e MEMCG -e CGROUP_SCHED -d RT_GROUP_SCHED -d EXPERT \
   -e RELOCATABLE -e RANDOMIZE_BASE -e STACKPROTECTOR -e STACKPROTECTOR_STRONG \
   -e NET -e INET -e IPV6 \
   -d UEVENT_HELPER -e DEVTMPFS -e DEVTMPFS_MOUNT -d FW_LOADER_USER_HELPER \
   -e DMIID -e SYSFB_SIMPLEFB -e TTY -d LEGACY_TIOCSTI \
   -e DRM -e DRM_PANIC --set-str DRM_PANIC_SCREEN kmsg -e DRM_FBDEV_EMULATION -e DRM_SIMPLEDRM \
   -e FRAMEBUFFER_CONSOLE -e INOTIFY_USER -e TMPFS -e TMPFS_POSIX_ACL
# ...y lo que el libro recomienda en un sistema de 64 bits
$C -e X86_X2APIC -e PCI -e PCI_MSI -e IOMMU_SUPPORT -e IRQ_REMAP
# 2) Hyper-V, dentro del kernel: bus, disco, red, teclado, ratón, pantalla, apagado/latido (hv_utils),
#    globo de memoria y hv_sock (conexión directa máquina virtual <-> Windows)
$C -e HYPERVISOR_GUEST -e PARAVIRT -e HYPERV -e HYPERV_UTILS -e HYPERV_BALLOON \
   -e HYPERV_STORAGE -e HYPERV_NET -e HYPERV_KEYBOARD -e HID_HYPERV_MOUSE -e DRM_HYPERV \
   -e VSOCKETS -e HYPERV_VSOCKETS
# 3) Rhizome: con qué se limitará a los agentes sin contenedores
#    Landlock (qué archivos puede tocar cada proceso), eBPF en cgroups y nftables (a qué red puede salir)
$C -e SECURITY -e SECURITY_LANDLOCK --set-str LSM "landlock,lockdown,yama,integrity,bpf" \
   -e BPF_SYSCALL -e BPF_JIT -e CGROUP_BPF \
   -e NETFILTER -e NF_TABLES -e NF_TABLES_INET -e NFT_CT -e NFT_SOCKET -e NFT_REJECT
#    ...y lo que añadió BLFS 04 (06-12-2026) para el cortafuegos: apuntar lo descartado (log, con límite de
#    ritmo), cuotas de tráfico por agente, NAT (la red de los agentes) y fib (comprobar el origen)
$C -e NFT_LOG -e NF_LOG_SYSLOG -e NFT_LIMIT -e NFT_QUOTA -e NFT_NAT -e NFT_MASQ \
   -e NFT_FIB_INET -e NFT_FIB_IPV4 -e NFT_FIB_IPV6
# 4) Lo que añadió BLFS 07 para X11: el dibujo por CPU de Mesa (llvmpipe necesita VGEM) y la entrada por evdev
$C -e DRM_VGEM -e INPUT_EVDEV -e INPUT_UINPUT
# 5) Lo que añadió BLFS 09: «user namespaces», para las cajas de bubblewrap sin ser root (glycin, y los agentes)
$C -e USER_NS
make olddefconfig

echo "== 10.3 Comprobación de la configuración"
mal=0
for o in PSI CGROUPS MEMCG CGROUP_SCHED RELOCATABLE RANDOMIZE_BASE STACKPROTECTOR STACKPROTECTOR_STRONG \
         NET INET IPV6 DEVTMPFS DEVTMPFS_MOUNT DMIID SYSFB_SIMPLEFB TTY DRM DRM_PANIC DRM_FBDEV_EMULATION \
         DRM_SIMPLEDRM FRAMEBUFFER_CONSOLE INOTIFY_USER TMPFS TMPFS_POSIX_ACL X86_X2APIC PCI_MSI IRQ_REMAP \
         EXT4_FS BLK_DEV_SD MSDOS_PARTITION \
         HYPERV HYPERV_UTILS HYPERV_BALLOON HYPERV_STORAGE HYPERV_NET HYPERV_KEYBOARD HID_HYPERV_MOUSE \
         DRM_HYPERV HYPERV_VSOCKETS \
         SECURITY_LANDLOCK BPF_SYSCALL CGROUP_BPF NF_TABLES \
         NFT_LOG NF_LOG_SYSLOG NFT_LIMIT NFT_QUOTA NFT_NAT NFT_MASQ NFT_FIB_INET \
         DRM_VGEM INPUT_EVDEV INPUT_UINPUT USER_NS; do
    if grep -q "^CONFIG_$o=y$" .config; then echo "  sí  $o"; else echo "  FALTA $o ($(grep -E "CONFIG_$o[= ]" .config || echo 'no aparece'))"; mal=1; fi
done
for o in WERROR PSI_DEFAULT_DISABLED IKHEADERS RT_GROUP_SCHED EXPERT UEVENT_HELPER FW_LOADER_USER_HELPER LEGACY_TIOCSTI; do
    if grep -q "^CONFIG_$o=y$" .config; then echo "  SOBRA $o"; mal=1; else echo "  no  $o"; fi
done
grep -E '^CONFIG_(DRM_PANIC_SCREEN|LSM)=' .config
[ $mal -eq 0 ] || { echo "La configuración no ha quedado como se pidió: paro antes de compilar"; exit 1; }

echo "== 10.3 Compilar e instalar (sin initramfs: lo necesario va dentro)"
make
make modules_install
cp -v arch/x86/boot/bzImage /boot/vmlinuz-7.1.8-lfs-13.1-systemd
cp -v System.map /boot/System.map-7.1.8
cp -v .config /boot/config-7.1.8
cp -r Documentation -T /usr/share/doc/linux-7.1.8
# El libro: si se guarda el código del kernel (aquí sí, para recompilarlo), que sea de root
chown -R 0:0 /sources/linux-7.1.8

echo "== 10.4 GRUB en el MBR del disco del LFS (arranque por BIOS)"
grub-install --target=i386-pc "$DISCO"
cat > /boot/grub/grub.cfg << EOF
# Begin /boot/grub/grub.cfg
set default=0
set timeout=5

insmod part_msdos
insmod ext2
search --no-floppy --fs-uuid --set=root $UUID
set gfxpayload=1024x768x32

menuentry "Rhizome OS (LFS 13.1-systemd), Linux 7.1.8" {
        linux   /boot/vmlinuz-7.1.8-lfs-13.1-systemd root=PARTUUID=$PARTUUID ro
}
EOF
cat /boot/grub/grub.cfg

echo "== Comprobación"
ls -l /boot
du -sh /usr/lib/modules/7.1.8
DENTRO
echo "Capítulo 10 terminado. Log: logs/cap10-arranque.log"
