# 6.5. Coreutils-9.11
# id: ch-tools-coreutils
# paquete: coreutils-9.11.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr                     \
            --host=$LFS_TGT                   \
            --build=$(build-aux/config.guess) \
            --enable-install-program=hostname

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install

# --- bloque 4 ---
mv -v $LFS/usr/bin/chroot              $LFS/usr/sbin
mkdir -pv $LFS/usr/share/man/man8
mv -v $LFS/usr/share/man/man1/chroot.1 $LFS/usr/share/man/man8/chroot.8
sed -i 's/"1"/"8"/'                    $LFS/usr/share/man/man8/chroot.8
