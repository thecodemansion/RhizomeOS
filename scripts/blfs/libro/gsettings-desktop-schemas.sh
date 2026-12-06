# gsettings-desktop-schemas-50.1
# id: gsettings-desktop-schemas
# descarga: https://download.gnome.org/sources/gsettings-desktop-schemas/50/gsettings-desktop-schemas-50.1.tar.xz
# md5: b3851a1d2dd684f7ea1a1d032e2a7dfb
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
sed -i -r 's:"(/system):"/org/gnome\1:g' schemas/*.in &&

mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install

# --- bloque 3 (como root) ---
glib-compile-schemas /usr/share/glib-2.0/schemas
