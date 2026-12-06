# 10.3. Linux-7.1.8
# id: ch-bootable-kernel
# paquete: linux-7.1.8.tar.xz

# --- bloque 1 ---
make mrproper

# --- bloque 2 ---
make menuconfig

# --- bloque 3 ---
make

# --- bloque 4 ---
make modules_install

# --- bloque 5 ---
mount /boot

# --- bloque 6 ---
cp -iv arch/x86/boot/bzImage /boot/vmlinuz-7.1.8-lfs-13.1-systemd

# --- bloque 7 ---
cp -iv System.map /boot/System.map-7.1.8

# --- bloque 8 ---
cp -iv .config /boot/config-7.1.8

# --- bloque 9 ---
cp -r Documentation -T /usr/share/doc/linux-7.1.8
