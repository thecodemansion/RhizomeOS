# 6.17. Binutils-2.47 - Pass 2
# id: ch-tools-binutils-pass2
# paquete: binutils-2.47.tar.xz

# --- bloque 1 ---
sed '6031s/$add_dir//' -i ltmain.sh

# --- bloque 2 ---
mkdir -v build
cd       build

# --- bloque 3 ---
../configure                   \
    --prefix=/usr              \
    --build=$(../config.guess) \
    --host=$LFS_TGT            \
    --disable-nls              \
    --enable-shared            \
    --enable-gprofng=no        \
    --disable-werror           \
    --enable-64-bit-bfd        \
    --enable-new-dtags         \
    --enable-default-hash-style=gnu

# --- bloque 4 ---
make

# --- bloque 5 ---
make DESTDIR=$LFS install

# --- bloque 6 ---
rm -v $LFS/usr/lib/lib{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
