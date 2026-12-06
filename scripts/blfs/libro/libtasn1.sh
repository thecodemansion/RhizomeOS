# libtasn1-4.21.0
# id: libtasn1
# descarga: https://ftpmirror.gnu.org/libtasn1/libtasn1-4.21.0.tar.gz
# md5: 2ee1d9f3aa66f1e308c46a283aa9a8c2
# obligatorias: -
# recomendadas: -
# opcionales: GTK-Doc-1.36.1, Valgrind-3.27.1

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
make -C doc/reference install-data-local
