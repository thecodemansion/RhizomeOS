# 5.2. Binutils-2.47 - Pass 1
# id: ch-tools-binutils-pass1
# paquete: binutils-2.47.tar.xz

# --- bloque 1 ---
mkdir -v build
cd       build

# --- bloque 2 ---
../configure --prefix=$LFS/tools \
             --with-sysroot=$LFS \
             --target=$LFS_TGT   \
             --disable-nls       \
             --enable-gprofng=no \
             --disable-werror    \
             --enable-new-dtags  \
             --enable-default-hash-style=gnu

# --- bloque 3 ---
make

# --- bloque 4 ---
make install
