# libXdmcp-1.1.5
# id: libXdmcp
# descarga: https://www.x.org/pub/individual/lib/libXdmcp-1.1.5.tar.xz
# md5: ce0af51de211e4c99a111e64ae1df290
# obligatorias: xorgproto-2025.1
# recomendadas: -
# opcionales: xmlto-0.0.29, fop-2.11, libxslt-1.1.45

# --- bloque 1 ---
./configure $XORG_CONFIG --docdir='${datadir}'/doc/libXdmcp-1.1.5 &&
make

# --- bloque 2 (como root) ---
make install
