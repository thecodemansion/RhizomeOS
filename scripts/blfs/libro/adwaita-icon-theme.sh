# adwaita-icon-theme-50.0
# id: adwaita-icon-theme
# descarga: https://download.gnome.org/sources/adwaita-icon-theme/50/adwaita-icon-theme-50.0.tar.xz
# md5: a03d8d68377a88fcf06e090ba6a6ec2f
# obligatorias: GTK-3.24.52, GTK-4.22.4, librsvg-2.62.3
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr .. &&
ninja

# --- bloque 2 (como root) ---
rm -rf /usr/share/icons/Adwaita/ &&
ninja install
