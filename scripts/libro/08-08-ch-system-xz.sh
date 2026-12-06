# 8.8. Xz-5.8.3
# id: ch-system-xz
# paquete: xz-5.8.3.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/xz-5.8.3

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
