# 8.41. GDBM-1.26
# id: ch-system-gdbm
# paquete: gdbm-1.26.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --enable-libgdbm-compat

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
