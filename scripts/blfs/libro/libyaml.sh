# libyaml-0.2.5
# id: libyaml
# descarga: https://github.com/yaml/libyaml/releases/download/0.2.5/yaml-0.2.5.tar.gz
# md5: bb15429d8fb787e7d3f1c83ae129a999
# obligatorias: -
# recomendadas: -
# opcionales: Doxygen-1.18.0

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
