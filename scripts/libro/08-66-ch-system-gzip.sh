# 8.66. Gzip-1.14
# id: ch-system-gzip
# paquete: gzip-1.14.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
