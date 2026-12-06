# 7.11. mpdecimal-4.0.1
# id: ch-tools-mpdecimal
# paquete: mpdecimal-4.0.1.tar.gz

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/mpdecimal-4.0.1

# --- bloque 2 ---
make

# --- bloque 3 ---
make install
