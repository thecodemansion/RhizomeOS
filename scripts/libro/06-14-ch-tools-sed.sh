# 6.14. Sed-4.10
# id: ch-tools-sed
# paquete: sed-4.10.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
