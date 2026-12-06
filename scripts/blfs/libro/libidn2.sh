# libidn2-2.3.8
# id: libidn2
# descarga: https://ftpmirror.gnu.org/libidn/libidn2-2.3.8.tar.gz
# md5: a8e113e040d57a523684e141970eea7a
# obligatorias: -
# recomendadas: libunistring-1.4.2
# opcionales: Git-2.55.0, GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
