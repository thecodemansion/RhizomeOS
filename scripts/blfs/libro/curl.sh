# cURL-8.21.0
# id: curl
# descarga: https://curl.se/download/curl-8.21.0.tar.xz
# md5: 230131079987135cbe1eadb77a04af57
# obligatorias: -
# recomendadas: libpsl-0.23.3, nghttp2-1.70.0, make-ca-1.16.1
# opcionales: brotli-1.2.0, c-ares-1.34.8, GnuTLS-3.8.13, libidn2-2.3.8, libssh2-1.11.1, MIT Kerberos V5-1.22.2, OpenLDAP-2.7.0, Samba-4.24.6, Apache-2.4.68, stunnel-5.80, OpenSSH-10.5p1, Valgrind-3.27.1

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
