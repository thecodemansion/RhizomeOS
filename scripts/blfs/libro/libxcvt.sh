# libxcvt-0.1.3
# id: libxcvt
# descarga: https://www.x.org/pub/individual/lib/libxcvt-0.1.3.tar.xz
# md5: 7fb9c51d33a680f724f34da41768b1d0
# obligatorias: Setting up the Xorg Build Environment
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=$XORG_PREFIX --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
