# 6.12. Make-4.4.1
# id: ch-tools-make
# paquete: make-4.4.1.tar.gz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
