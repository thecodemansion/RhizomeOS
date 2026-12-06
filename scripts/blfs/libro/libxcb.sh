# libxcb-1.17.0
# id: libxcb
# descarga: https://xorg.freedesktop.org/archive/individual/lib/libxcb-1.17.0.tar.xz
# md5: 96565523e9f9b701fcb35d31f1d4086e
# obligatorias: libXau-1.0.12, xcb-proto-1.17.0
# recomendadas: libXdmcp-1.1.5, Mesa-26.1.7
# opcionales: Doxygen-1.18.0, libxslt-1.1.45

# --- bloque 1 ---
./configure $XORG_CONFIG      \
            --without-doxygen \
            --docdir='${datadir}'/doc/libxcb-1.17.0 &&
LC_ALL=en_US.UTF-8 make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
chown -Rv root:root $XORG_PREFIX/share/doc/libxcb-1.17.0
