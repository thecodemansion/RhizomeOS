# 8.71. Patch-2.8
# id: ch-system-patch
# paquete: patch-2.8.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
