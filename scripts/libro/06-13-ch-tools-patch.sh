# 6.13. Patch-2.8
# id: ch-tools-patch
# paquete: patch-2.8.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
