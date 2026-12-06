# 8.64. Groff-1.24.1
# id: ch-system-groff
# paquete: groff-1.24.1.tar.gz
# avisos: REEMPLAZAR TESTS

# --- bloque 1 ---
PAGE=<paper_size> ./configure --prefix=/usr

# --- bloque 2 ---
make -j1

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
