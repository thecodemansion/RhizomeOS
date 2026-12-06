# 8.63. Findutils-4.11.0
# id: ch-system-findutils
# paquete: findutils-4.11.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr --localstatedir=/var/lib/locate

# --- bloque 2 ---
make

# --- bloque 3 --- tests
chown -R tester .
su tester -c "PATH=$PATH make check -k"

# --- bloque 4 ---
make install
