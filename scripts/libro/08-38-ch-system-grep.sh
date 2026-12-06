# 8.38. Grep-3.12
# id: ch-system-grep
# paquete: grep-3.12.tar.xz
# avisos: TESTS

# --- bloque 1 ---
sed -i "s/echo/#echo/" src/egrep.sh

# --- bloque 2 ---
./configure --prefix=/usr

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make check

# --- bloque 5 ---
make install
