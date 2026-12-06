# 8.28. Libcap-2.78
# id: ch-system-libcap
# paquete: libcap-2.78.tar.xz
# avisos: TESTS

# --- bloque 1 ---
sed -i '/install -m.*STA/d' libcap/Makefile

# --- bloque 2 ---
make prefix=/usr lib=lib

# --- bloque 3 --- tests
make test

# --- bloque 4 ---
make prefix=/usr lib=lib install
