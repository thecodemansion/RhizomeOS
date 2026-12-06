# xorgproto-2025.1
# id: xorgproto
# descarga: https://xorg.freedesktop.org/archive/individual/proto/xorgproto-2025.1.tar.xz
# md5: 15534fa6fb13a6a70afe7561c1424f3c
# obligatorias: util-macros-1.20.2
# recomendadas: -
# opcionales: fop-2.11, libxslt-1.1.45, xmlto-0.0.29, Asciidoc-10.2.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=$XORG_PREFIX .. &&
ninja

# --- bloque 2 (como root) ---
ninja install &&
mv -v $XORG_PREFIX/share/doc/xorgproto{,-2025.1}
