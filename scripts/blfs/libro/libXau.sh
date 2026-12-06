# libXau-1.0.12
# id: libXau
# descarga: https://www.x.org/pub/individual/lib/libXau-1.0.12.tar.xz
# md5: 4c9f81acf00b62e5de56a912691bd737
# obligatorias: xorgproto-2025.1
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
