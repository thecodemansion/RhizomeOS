# Jansson-2.15.1
# id: jansson
# descarga: https://github.com/akheron/jansson/releases/download/v2.15.1/jansson-2.15.1.tar.bz2
# md5: d78dc70210ed2052fe1f97cf3fd3ed72
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
