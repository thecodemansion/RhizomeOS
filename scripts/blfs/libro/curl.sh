# cURL-8.21.0
# id: curl
# descarga: https://curl.se/download/curl-8.21.0.tar.xz
# md5: 230131079987135cbe1eadb77a04af57
# obligatorias: -
# recomendadas: libpsl-0.23.3, make-ca-1.16.1
# opcionales: brotli-1.2.0, OpenLDAP-2.7.0, Apache-2.4.68, OpenSSH-10.5p1

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --with-openssl   \
            --with-ca-path=/etc/ssl/certs &&
make

# --- bloque 2 (como root) ---
make install &&

rm -rf docs/examples/.deps &&

find docs \( -name Makefile\* -o  \
             -name \*.1       -o  \
             -name \*.3       -o  \
             -name CMakeLists.txt \) -delete &&

cp -v -R docs -T /usr/share/doc/curl-8.21.0
