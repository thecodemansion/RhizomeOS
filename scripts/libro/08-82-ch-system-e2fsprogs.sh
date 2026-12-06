# 8.82. E2fsprogs-1.47.4
# id: ch-system-e2fsprogs
# paquete: e2fsprogs-1.47.4.tar.gz
# avisos: TESTS

# --- bloque 1 ---
mkdir -v build
cd       build

# --- bloque 2 ---
../configure --prefix=/usr       \
             --sysconfdir=/etc   \
             --enable-elf-shlibs \
             --disable-libblkid  \
             --disable-libuuid   \
             --disable-uuidd     \
             --disable-fsck

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make check

# --- bloque 5 ---
make install

# --- bloque 6 ---
rm -fv /usr/lib/{libcom_err,libe2p,libext2fs,libss}.a

# --- bloque 7 ---
gunzip -v /usr/share/info/libext2fs.info.gz
install-info --dir-file=/usr/share/info/dir /usr/share/info/libext2fs.info

# --- bloque 8 ---
makeinfo -o      doc/com_err.info ../lib/et/com_err.texinfo
install -v -m644 doc/com_err.info /usr/share/info
install-info --dir-file=/usr/share/info/dir /usr/share/info/com_err.info

# --- bloque 9 ---
sed 's/metadata_csum_seed,//' -i /etc/mke2fs.conf
