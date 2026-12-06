# 8.10. Zstd-1.5.7
# id: ch-system-zstd
# paquete: zstd-1.5.7.tar.gz
# avisos: TESTS

# --- bloque 1 ---
make prefix=/usr

# --- bloque 2 --- tests
make check

# --- bloque 3 ---
make prefix=/usr install

# --- bloque 4 ---
rm -v /usr/lib/libzstd.a
