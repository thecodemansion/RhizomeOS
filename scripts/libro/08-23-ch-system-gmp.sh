# 8.23. GMP-6.3.0
# id: ch-system-gmp
# paquete: gmp-6.3.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
ABI=32 ./configure ...

# --- bloque 2 ---
sed -i '/long long t1;/,+1s/()/(...)/' configure

# --- bloque 3 ---
./configure --prefix=/usr    \
            --enable-cxx     \
            --disable-static \
            --docdir=/usr/share/doc/gmp-6.3.0

# --- bloque 4 ---
make
make html

# --- bloque 5 --- tests
make check

# --- bloque 6 ---
cat $(find -name '*.log') | grep -c ^PASS

# --- bloque 7 ---
make install
make install-html
