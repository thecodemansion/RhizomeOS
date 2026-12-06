# mtdev-1.1.7
# id: mtdev
# descarga: https://bitmath.org/code/mtdev/mtdev-1.1.7.tar.bz2
# md5: 483ed7fdf7c1e7b7375c05a62848cce7
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
