# 8.40. Libtool-2.6.2
# id: ch-system-libtool
# paquete: libtool-2.6.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install

# --- bloque 5 ---
rm -fv /usr/lib/libltdl.a
