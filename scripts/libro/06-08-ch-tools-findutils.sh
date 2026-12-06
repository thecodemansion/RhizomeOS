# 6.8. Findutils-4.11.0
# id: ch-tools-findutils
# paquete: findutils-4.11.0.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr                   \
            --localstatedir=/var/lib/locate \
            --host=$LFS_TGT                 \
            --build=$(build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
