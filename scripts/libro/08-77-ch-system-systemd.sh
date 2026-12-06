# 8.77. Systemd-261.2
# id: ch-system-systemd
# paquete: systemd-261.2.tar.gz
# avisos: TESTS

# --- bloque 1 ---
sed -e 's/GROUP="render"/GROUP="video"/' \
    -e 's/GROUP="sgx", //'               \
    -i rules.d/50-udev-default.rules.in

# --- bloque 2 ---
mkdir -p build
cd       build

meson setup ..                \
      --prefix=/usr           \
      --buildtype=release     \
      -D default-dnssec=no    \
      -D firstboot=false      \
      -D install-tests=false  \
      -D ldconfig=false       \
      -D sysusers=false       \
      -D rpmmacrosdir=no      \
      -D homed=disabled       \
      -D man=disabled         \
      -D mode=release         \
      -D pamconfdir=no        \
      -D dev-kvm-mode=0660    \
      -D nobody-group=nogroup \
      -D sysupdate=disabled   \
      -D ukify=disabled       \
      -D docdir=/usr/share/doc/systemd-261.2

# --- bloque 3 ---
ninja

# --- bloque 4 --- tests
echo 'NAME="Linux From Scratch"' > /etc/os-release
unshare -m ninja test

# --- bloque 5 ---
ninja install

# --- bloque 6 ---
tar -xf ../../systemd-man-pages-261.2.tar.xz \
    --no-same-owner --strip-components=1     \
    -C /usr/share/man

# --- bloque 7 ---
systemd-machine-id-setup

# --- bloque 8 ---
systemctl preset-all
