# 8.22. Binutils-2.47
# id: ch-system-binutils
# paquete: binutils-2.47.tar.xz
# avisos: TESTS

# --- bloque 1 ---
mkdir -v build
cd       build

# --- bloque 2 ---
../configure --prefix=/usr       \
             --sysconfdir=/etc   \
             --enable-ld=default \
             --enable-plugins    \
             --enable-shared     \
             --disable-werror    \
             --enable-64-bit-bfd \
             --enable-new-dtags  \
             --with-system-zlib  \
             --with-lib-path=/usr/lib \
             --enable-default-hash-style=gnu

# --- bloque 3 ---
make tooldir=/usr

# --- bloque 4 --- tests
make -k check

# --- bloque 5 --- tests
grep '^FAIL:' $(find -name '*.log')

# --- bloque 6 ---
make tooldir=/usr install

# --- bloque 7 ---
rm -rfv /usr/lib/lib{bfd,ctf,ctf-nobfd,gprofng,opcodes,sframe}.a \
        /usr/share/doc/gprofng/
