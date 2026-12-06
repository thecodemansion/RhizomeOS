# xclock-1.2.1
# id: xclock
# descarga: https://www.x.org/pub/individual/app/xclock-1.2.1.tar.xz
# md5: 73ae5b4b4b839e13891f9c7d6970b150
# obligatorias: Xorg Libraries
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
