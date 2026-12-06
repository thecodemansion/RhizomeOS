# 8.45. Less-704
# id: ch-system-less
# paquete: less-704.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
