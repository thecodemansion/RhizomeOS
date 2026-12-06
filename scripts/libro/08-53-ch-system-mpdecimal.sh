# 8.53. mpdecimal-4.0.1
# id: ch-system-mpdecimal
# paquete: mpdecimal-4.0.1.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/mpdecimal-4.0.1

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check_local

# --- bloque 4 ---
make install
