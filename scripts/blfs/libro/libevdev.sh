# libevdev 1.13.6
# id: libevdev
# descarga: https://www.freedesktop.org/software/libevdev/libevdev-1.13.6.tar.xz
# md5: 4202ff132e3efe95fe9ca2c4f8f119f7
# obligatorias: -
# recomendadas: -
# opcionales: Doxygen-1.18.0, Valgrind-3.27.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..                  \
      --prefix=$XORG_PREFIX     \
      --buildtype=release       \
      -D documentation=disabled \
      -D tests=disabled         &&
ninja

# --- bloque 2 (como root) ---
ninja install
