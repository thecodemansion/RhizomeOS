# libgpg-error-1.61
# id: libgpg-error
# descarga: https://www.gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.61.tar.bz2
# md5: c89a8c6825cb64c527d5c1c0fb36f245
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install &&
install -v -m644 -D README /usr/share/doc/libgpg-error-1.61/README
