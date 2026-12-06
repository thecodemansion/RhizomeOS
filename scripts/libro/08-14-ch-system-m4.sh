# 8.14. M4-1.4.21
# id: ch-system-m4
# paquete: m4-1.4.21.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
