# 5.6. Libstdc++ from GCC-16.2.0
# id: ch-tools-libstdcpp
# paquete: gcc-16.2.0.tar.xz

# --- bloque 1 ---
mkdir -v build
cd       build

# --- bloque 2 ---
../libstdc++-v3/configure      \
    --host=$LFS_TGT            \
    --build=$(../config.guess) \
    CXX=$LFS_TGT-gcc           \
    --prefix=/usr              \
    --disable-multilib         \
    --disable-nls              \
    --disable-libstdcxx-pch    \
    --with-gxx-include-dir=/tools/$LFS_TGT/include/c++/16.2.0

# --- bloque 3 ---
make

# --- bloque 4 ---
make DESTDIR=$LFS install

# --- bloque 5 ---
rm -v $LFS/usr/lib/lib{stdc++{,exp,fs},supc++}.la
