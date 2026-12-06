# 8.29. Libxcrypt-4.5.2
# id: ch-system-libxcrypt
# paquete: libxcrypt-4.5.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
sed -i '/strchr/s/const//' lib/crypt-{sm3,gost}-yescrypt.c

# --- bloque 2 ---
./configure --prefix=/usr                \
            --enable-hashes=strong,glibc \
            --enable-obsolete-api=no     \
            --disable-static             \
            --disable-failure-tokens

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make check

# --- bloque 5 ---
make install

# --- bloque 6 ---
make distclean
./configure --prefix=/usr                \
            --enable-hashes=strong,glibc \
            --enable-obsolete-api=glibc  \
            --disable-static             \
            --disable-failure-tokens
make
cp -av --remove-destination .libs/libcrypt.so.1* /usr/lib
