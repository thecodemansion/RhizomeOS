# gtksourceview4-4.8.4
# id: gtksourceview4
# descarga: https://download.gnome.org/sources/gtksourceview/4.8/gtksourceview-4.8.4.tar.xz
# md5: 2bf056caaae27654ec3a5930dd5597d3
# obligatorias: GTK-3.24.52
# recomendadas: GLib-2.88.3, libxml2-2.15.3
# opcionales: Vala-0.56.19, Valgrind-3.27.1, GTK-Doc-1.36.1, itstool-2.0.7, fop-2.11

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
