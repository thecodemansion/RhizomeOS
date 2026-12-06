# libarchive-3.8.9
# id: libarchive
# descarga: https://github.com/libarchive/libarchive/releases/download/v3.8.9/libarchive-3.8.9.tar.xz
# md5: 535e3afec5f61d493f0b1b9e8bcf7539
# obligatorias: -
# recomendadas: -
# opcionales: libxml2-2.15.3, LZO-2.10, Nettle-4.0

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
ln -sfv bsdunzip /usr/bin/unzip
