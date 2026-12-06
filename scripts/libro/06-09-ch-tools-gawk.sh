# 6.9. Gawk-5.4.1
# id: ch-tools-gawk
# paquete: gawk-5.4.1.tar.xz

# --- bloque 1 ---
sed -i 's/extras//' Makefile.in

# --- bloque 2 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

# --- bloque 3 ---
make

# --- bloque 4 ---
make DESTDIR=$LFS install
