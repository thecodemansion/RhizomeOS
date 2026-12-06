# libpng-1.6.58
# id: libpng
# descarga: https://downloads.sourceforge.net/libpng/libpng-1.6.58.tar.xz
# md5: c6c372a9d7754c66e0b77a8d34987a3b
# obligatorias: -
# recomendadas: -
# opcionales: -
# extra: https://downloads.sourceforge.net/sourceforge/libpng-apng/libpng-1.6.58-apng.patch.gz -

# --- bloque 1 ---
zcat ../libpng-1.6.58-apng.patch.gz | patch -p1

# --- bloque 2 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 3 (como root) ---
make install &&
install -vDm644 README libpng-manual.txt -t /usr/share/doc/libpng-1.6.58
