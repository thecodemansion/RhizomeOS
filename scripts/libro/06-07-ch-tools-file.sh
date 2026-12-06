# 6.7. File-5.48
# id: ch-tools-file
# paquete: file-5.48.tar.gz

# --- bloque 1 ---
mkdir build
pushd build
  ../configure --disable-bzlib      \
               --disable-libseccomp \
               --disable-xzlib      \
               --disable-zlib
  make
popd

# --- bloque 2 ---
./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess)

# --- bloque 3 ---
make FILE_COMPILE=$(pwd)/build/src/file

# --- bloque 4 ---
make DESTDIR=$LFS install

# --- bloque 5 ---
rm -v $LFS/usr/lib/libmagic.la
