# GnuTLS-3.8.13
# id: gnutls
# descarga: https://www.gnupg.org/ftp/gcrypt/gnutls/v3.8/gnutls-3.8.13.tar.xz
# md5: a97671c1839340c6b43c23ccb3237180
# obligatorias: Nettle-4.0
# recomendadas: make-ca-1.16.1, p11-kit-0.26.5
# opcionales: brotli-1.2.0, GTK-Doc-1.36.1, Net-tools-2.10, texlive-20260301-source

# --- bloque 1 ---
./configure --prefix=/usr \
            --docdir=/usr/share/doc/gnutls-3.8.13 \
            --with-default-trust-store-pkcs11="pkcs11:" &&
make

# --- bloque 2 (como root) ---
make install
