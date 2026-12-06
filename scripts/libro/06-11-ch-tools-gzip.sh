# 6.11. Gzip-1.14
# id: ch-tools-gzip
# paquete: gzip-1.14.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr --host=$LFS_TGT

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
