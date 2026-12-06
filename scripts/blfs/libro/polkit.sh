# Polkit-127
# id: polkit
# descarga: https://github.com/polkit-org/polkit/archive/127/polkit-127.tar.gz
# md5: 2cc95f1b02fc1de6c9e52db986642ec4
# obligatorias: duktape-2.7.0, Systemd-261.2
# recomendadas: libxslt-1.1.45, Linux-PAM-1.7.2
# opcionales: GTK-Doc-1.36.1, polkit-gnome-0.105, lxqt-policykit-2.4.0

# --- bloque 1 (como root) ---
groupadd -fg 27 polkitd &&
useradd -c "PolicyKit Daemon Owner" -d /etc/polkit-1 -u 27 \
        -g polkitd -s /bin/false polkitd

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..                   \
      --prefix=/usr              \
      --buildtype=release        \
      -D man=true                \
      -D session_tracking=logind \
      -D tests=true

# --- bloque 3 ---
ninja

# --- bloque 4 (como root) ---
ninja install
