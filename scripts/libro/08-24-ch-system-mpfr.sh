# 8.24. MPFR-4.2.2
# id: ch-system-mpfr
# paquete: mpfr-4.2.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr        \
            --disable-static     \
            --enable-thread-safe \
            --docdir=/usr/share/doc/mpfr-4.2.2

# --- bloque 2 ---
make
make html

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
make install-html
