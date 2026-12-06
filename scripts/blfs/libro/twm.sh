# twm-1.0.13.1
# id: twm
# descarga: https://www.x.org/pub/individual/app/twm-1.0.13.1.tar.xz
# md5: 2a337b776c904eab5b874eddc0124d4f
# obligatorias: Xorg-Server-21.1.24
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
sed -i -e '/^rcdir =/s,^\(rcdir = \).*,\1/etc/X11/app-defaults,' src/Makefile.in &&
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
