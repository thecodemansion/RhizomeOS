# 6.10. Grep-3.12
# id: ch-tools-grep
# paquete: grep-3.12.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
