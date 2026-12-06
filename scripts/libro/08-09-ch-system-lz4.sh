# 8.9. Lz4-1.10.0
# id: ch-system-lz4
# paquete: lz4-1.10.0.tar.gz
# avisos: TESTS

# --- bloque 1 ---
make BUILD_STATIC=no PREFIX=/usr

# --- bloque 2 --- tests
make -j1 check

# --- bloque 3 ---
make BUILD_STATIC=no PREFIX=/usr install
