# 8.48. Automake-1.18.1
# id: ch-system-automake
# paquete: automake-1.18.1.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr --docdir=/usr/share/doc/automake-1.18.1

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make -j$(($(nproc)>4?$(nproc):4)) check

# --- bloque 4 ---
make install
