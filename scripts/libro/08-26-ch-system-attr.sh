# 8.26. Attr-2.6.0
# id: ch-system-attr
# paquete: attr-2.6.0.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr     \
            --disable-static  \
            --sysconfdir=/etc \
            --docdir=/usr/share/doc/attr-2.6.0

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
