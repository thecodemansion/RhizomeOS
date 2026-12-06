# libmnl-1.0.5
# id: libmnl
# descarga: https://netfilter.org/projects/libmnl/files/libmnl-1.0.5.tar.bz2
# md5: 0bbb70573119ec5d49435114583e7a49
# obligatorias: -
# recomendadas: -
# opcionales: Doxygen-1.18.0

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
