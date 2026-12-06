# gspell-1.14.4
# id: gspell
# descarga: https://download.gnome.org/sources/gspell/1.14/gspell-1.14.4.tar.xz
# md5: f2baf4a418c57e0dc044d50ffc0dcf62
# obligatorias: enchant-2.8.19, icu-78.3, GTK-3.24.52
# recomendadas: -
# opcionales: GLib-2.88.3, GTK-Doc-1.36.1, Vala-0.56.19, Valgrind-3.27.1

# --- bloque 1 ---
mkdir gspell-build &&
cd    gspell-build &&

meson setup --prefix=/usr --buildtype=release -D gtk_doc=false .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
