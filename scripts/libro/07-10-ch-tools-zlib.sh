# 7.10. Zlib-1.3.2
# id: ch-tools-zlib
# paquete: zlib-1.3.2.tar.gz

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 ---
make install

# --- bloque 4 ---
rm -fv /usr/lib/libz.a
