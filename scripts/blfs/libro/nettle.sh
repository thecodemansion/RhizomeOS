# Nettle-4.0
# id: nettle
# descarga: https://ftpmirror.gnu.org/nettle/nettle-4.0.tar.gz
# md5: 144401453f9f35e53938bcacfc59800e
# obligatorias: -
# recomendadas: -
# opcionales: Valgrind-3.27.1

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install &&
chmod   -v   755 /usr/lib/lib{hogweed,nettle}.so &&
install -v -m755 -d /usr/share/doc/nettle-4.0 &&
install -v -m644 nettle.{html,pdf} /usr/share/doc/nettle-4.0
