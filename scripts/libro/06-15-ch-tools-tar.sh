# 6.15. Tar-1.35
# id: ch-tools-tar
# paquete: tar-1.35.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
