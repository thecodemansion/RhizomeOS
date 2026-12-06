# 8.11. File-5.48
# id: ch-system-file
# paquete: file-5.48.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
