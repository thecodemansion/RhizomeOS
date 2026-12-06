# 8.51. Libffi-3.8.0
# id: ch-system-libffi
# paquete: libffi-3.8.0.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --with-gcc-arch=native

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
