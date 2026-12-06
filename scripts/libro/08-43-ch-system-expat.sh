# 8.43. Expat-2.8.3
# id: ch-system-expat
# paquete: expat-2.8.3.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/expat-2.8.3

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install

# --- bloque 5 ---
install -v -m644 doc/*.{html,css} /usr/share/doc/expat-2.8.3
