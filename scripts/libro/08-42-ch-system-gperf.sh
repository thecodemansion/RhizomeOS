# 8.42. Gperf-3.3
# id: ch-system-gperf
# paquete: gperf-3.3.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr --docdir=/usr/share/doc/gperf-3.3

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
