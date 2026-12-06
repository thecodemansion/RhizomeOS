# 8.25. MPC-1.4.1
# id: ch-system-mpc
# paquete: mpc-1.4.1.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/mpc-1.4.1

# --- bloque 2 ---
make
make html

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
make install-html
