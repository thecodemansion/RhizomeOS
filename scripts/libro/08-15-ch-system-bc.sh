# 8.15. Bc-7.0.3
# id: ch-system-bc
# paquete: bc-7.0.3.tar.xz
# avisos: TESTS

# --- bloque 1 ---
CC='gcc -std=c99' ./configure --prefix=/usr -G -O3 -r

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make test

# --- bloque 4 ---
make install
