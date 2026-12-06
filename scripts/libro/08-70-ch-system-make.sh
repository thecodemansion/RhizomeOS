# 8.70. Make-4.4.1
# id: ch-system-make
# paquete: make-4.4.1.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
chown -R tester .
su tester -c "PATH=$PATH make check"

# --- bloque 4 ---
make install
