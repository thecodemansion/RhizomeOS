# 8.36. Gettext-1.0
# id: ch-system-gettext
# paquete: gettext-1.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/gettext-1.0

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
chmod -v 0755 /usr/lib/preloadable_libintl.so
