# XKeyboardConfig-2.48
# id: xkeyboard-config
# descarga: https://www.x.org/pub/individual/data/xkeyboard-config/xkeyboard-config-2.48.tar.xz
# md5: 575106aff79b589abe4aff6c4bff4782
# obligatorias: Xorg Libraries
# recomendadas: -
# opcionales: libxkbcommon-1.13.2, Pytest-9.1.1, Xorg Applications

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=$XORG_PREFIX --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
if [ -d $XORG_PREFIX/share/X11/xkb ]; then
  rm -rf $XORG_PREFIX/share/X11/xkb
  rm -f  $XORG_PREFIX/share/man/man7/xkeyboard-config.7
  rm -f  $XORG_PREFIX/share/pkgconfig/xkeyboard-config.pc
fi

# --- bloque 3 (como root) ---
ninja install
