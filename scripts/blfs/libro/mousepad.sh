# mousepad-0.7.0
# id: mousepad
# descarga: https://archive.xfce.org/src/apps/mousepad/0.7/mousepad-0.7.0.tar.xz
# md5: 96c09736fd02da599ffedf215313328f
# obligatorias: gtksourceview4-4.8.4, libxfce4ui-4.20.2
# recomendadas: gspell-1.14.4
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release &&

ninja

# --- bloque 2 (como root) ---
ninja install
