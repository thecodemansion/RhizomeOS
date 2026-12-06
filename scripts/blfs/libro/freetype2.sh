# FreeType-2.14.3
# id: freetype2
# descarga: https://downloads.sourceforge.net/freetype/freetype-2.14.3.tar.xz
# md5: 5e78e6fdce5a61d3075e4c25e9852f84
# obligatorias: -
# recomendadas: harfBuzz-14.3.1, libpng-1.6.58
# opcionales: brotli-1.2.0, librsvg-2.62.3
# extra: https://downloads.sourceforge.net/freetype/freetype-doc-2.14.3.tar.xz a9a92aa403d7c1b4eed6ee452dc23305

# --- bloque 1 ---
tar -xf ../freetype-doc-2.14.3.tar.xz --strip-components=2 -C docs

# --- bloque 2 ---
sed -ri "s:.*(AUX_MODULES.*valid):\1:" modules.cfg &&

sed -r "s:.*(#.*SUBPIXEL_RENDERING) .*:\1:" \
    -i include/freetype/config/ftoption.h   &&

./configure --prefix=/usr            \
            --disable-static         \
            --enable-freetype-config \
            --with-harfbuzz=dynamic  &&
make

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
cp -v -R docs -T /usr/share/doc/freetype-2.14.3 &&
rm -v /usr/share/doc/freetype-2.14.3/freetype-config.1
