# gnome-icon-theme-3.12.0
# id: gnome-icon-theme
# descarga: https://download.gnome.org/sources/gnome-icon-theme/3.12/gnome-icon-theme-3.12.0.tar.xz
# md5: f14bed7f804e843189ffa7021141addd
# obligatorias: GTK-3.24.52, hicolor-icon-theme-0.18, icon-naming-utils-0.8.90, Intltool-0.51.0
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
