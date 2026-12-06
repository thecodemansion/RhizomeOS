# xcb-proto-1.17.0
# id: xcb-proto
# descarga: https://xorg.freedesktop.org/archive/individual/proto/xcb-proto-1.17.0.tar.xz
# md5: c415553d2ee1a8cea43c3234a079b53f
# obligatorias: -
# recomendadas: Setting up the Xorg Build Environment
# opcionales: libxml2-2.15.3

# --- bloque 1 ---
PYTHON=python3 ./configure $XORG_CONFIG

# --- bloque 2 (como root) ---
make install

# --- bloque 3 ---
rm -f $XORG_PREFIX/lib/pkgconfig/xcb-proto.pc
