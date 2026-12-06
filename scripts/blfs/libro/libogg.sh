# libogg-1.3.6
# id: libogg
# descarga: https://downloads.xiph.org/releases/ogg/libogg-1.3.6.tar.xz
# md5: 529275432dff072f63d4ed0f1f961384
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/libogg-1.3.6 &&
make

# --- bloque 2 (como root) ---
make install
