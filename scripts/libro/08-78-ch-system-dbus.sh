# 8.78. D-Bus-1.16.2
# id: ch-system-dbus
# paquete: dbus-1.16.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
mkdir build
cd    build

meson setup --prefix=/usr --buildtype=release --wrap-mode=nofallback ..

# --- bloque 2 ---
ninja

# --- bloque 3 --- tests
ninja test

# --- bloque 4 ---
ninja install

# --- bloque 5 ---
ln -sfv /etc/machine-id /var/lib/dbus
