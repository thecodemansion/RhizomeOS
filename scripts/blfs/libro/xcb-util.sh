# xcb-util-0.4.1
# id: xcb-util
# descarga: https://xcb.freedesktop.org/dist/xcb-util-0.4.1.tar.xz
# md5: 34d749eab0fd0ffd519ac64798d79847
# obligatorias: libxcb-1.17.0
# recomendadas: -
# opcionales: Doxygen-1.18.0

# --- bloque 1 ---
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
