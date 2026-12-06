# hicolor-icon-theme-0.18
# id: hicolor-icon-theme
# descarga: https://icon-theme.freedesktop.org/releases/hicolor-icon-theme-0.18.tar.xz
# md5: ef14f3af03bcde9ed134aad626bdbaad
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
