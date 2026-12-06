# Pixman-0.46.4
# id: pixman
# descarga: https://www.cairographics.org/releases/pixman-0.46.4.tar.gz
# md5: c08173c8e1d2cc79428d931c13ffda59
# obligatorias: -
# recomendadas: -
# opcionales: libpng-1.6.58, GTK-3.24.52

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
