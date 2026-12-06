# Wget-1.25.0
# id: wget
# descarga: https://ftpmirror.gnu.org/wget/wget-1.25.0.tar.gz
# md5: c70ba58b36f944e8ba1d655ace552881
# obligatorias: -
# recomendadas: libpsl-0.23.3, make-ca-1.16.1
# opcionales: GnuTLS-3.8.13, HTTP::Daemon-6.17, IO::Socket::SSL-2.099, libidn2-2.3.8, libproxy-0.5.12, Valgrind-3.27.1

# --- bloque 1 ---
NEW_LINE='#if !defined OPENSSL_NO_SSL3_METHOD '
NEW_LINE+='&& OPENSSL_VERSION_NUMBER < 0x40000000L'

sed -i "/SSL3/c $NEW_LINE" src/openssl.c

unset NEW_LINE 

# --- bloque 2 ---
./configure --prefix=/usr      \
            --sysconfdir=/etc  \
            --with-ssl=openssl &&
make

# --- bloque 3 (como root) ---
make install
