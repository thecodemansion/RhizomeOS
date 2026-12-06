# 8.35. Psmisc-23.7
# id: ch-system-psmisc
# paquete: psmisc-23.7.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
