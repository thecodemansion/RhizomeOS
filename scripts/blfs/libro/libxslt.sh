# libxslt-1.1.45
# id: libxslt
# descarga: https://download.gnome.org/sources/libxslt/1.1/libxslt-1.1.45.tar.xz
# md5: 84bb3f6ba7f5ee98af5dcd72e828c73e
# obligatorias: libxml2-2.15.3
# recomendadas: docbook-xml-4.5, docbook-xsl-nons-1.79.2
# opcionales: libgcrypt-1.12.2

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --without-python \
            --docdir=/usr/share/doc/libxslt-1.1.45 &&
make

# --- bloque 2 (como root) ---
make install
