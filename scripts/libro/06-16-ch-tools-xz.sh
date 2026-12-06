# 6.16. Xz-5.8.3
# id: ch-tools-xz
# paquete: xz-5.8.3.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr                     \
            --host=$LFS_TGT                   \
            --build=$(build-aux/config.guess) \
            --disable-static                  \
            --docdir=/usr/share/doc/xz-5.8.3

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install

# --- bloque 4 ---
rm -v $LFS/usr/lib/liblzma.la
