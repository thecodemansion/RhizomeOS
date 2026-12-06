# nghttp2-1.70.0
# id: nghttp2
# descarga: https://github.com/nghttp2/nghttp2/releases/download/v1.70.0/nghttp2-1.70.0.tar.xz
# md5: 3df2b4b51caa13b76032bfd2d11d4ab2
# obligatorias: -
# recomendadas: libxml2-2.15.3
# opcionales: c-ares-1.34.8, Jansson-2.15.1, libevent-2.1.13, Sphinx-9.1.0

# --- bloque 1 ---
./configure --prefix=/usr     \
            --disable-static  \
            --enable-lib-only \
            --docdir=/usr/share/doc/nghttp2-1.70.0 &&
make

# --- bloque 2 (como root) ---
make install
