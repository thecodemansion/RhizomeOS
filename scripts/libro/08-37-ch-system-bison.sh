# 8.37. Bison-3.8.2
# id: ch-system-bison
# paquete: bison-3.8.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr --docdir=/usr/share/doc/bison-3.8.2

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
