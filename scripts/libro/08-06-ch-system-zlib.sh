# 8.6. Zlib-1.3.2
# id: ch-system-zlib
# paquete: zlib-1.3.2.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install

# --- bloque 5 ---
rm -fv /usr/lib/libz.a
