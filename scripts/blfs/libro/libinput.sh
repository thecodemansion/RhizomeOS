# libinput-1.31.3
# id: libinput
# descarga: https://gitlab.freedesktop.org/libinput/libinput/-/archive/1.31.3/libinput-1.31.3.tar.gz
# md5: 022aa3838b0cf8b932c0e4a4dbeac150
# obligatorias: libevdev 1.13.6
# recomendadas: -
# opcionales: Valgrind-3.27.1, GTK-3.24.52, libunwind-1.8.3, libwacom-2.19.1, Graphviz-15.1.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..              \
      --prefix=$XORG_PREFIX \
      --buildtype=release   \
      -D debug-gui=false    \
      -D tests=false        \
      -D libwacom=false     \
      -D udev-dir=/usr/lib/udev &&
ninja

# --- bloque 2 (como root) ---
ninja install

# --- bloque 3 (como root) ---
install -v -dm755      /usr/share/doc/libinput-1.31.3/html &&
cp -rv Documentation/* /usr/share/doc/libinput-1.31.3/html
