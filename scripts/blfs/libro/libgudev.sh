# libgudev-238
# id: libgudev
# descarga: https://download.gnome.org/sources/libgudev/238/libgudev-238.tar.xz
# md5: 46da30a1c69101c3a13fa660d9ab7b73
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: GTK-Doc-1.36.1, Umockdev-0.19.8

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
