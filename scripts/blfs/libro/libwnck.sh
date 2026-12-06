# libwnck-43.3
# id: libwnck
# descarga: https://download.gnome.org/sources/libwnck/43/libwnck-43.3.tar.xz
# md5: 61938ba1c41f38c9c12033aca5706598
# obligatorias: GTK-3.24.52
# recomendadas: GLib-2.88.3, startup-notification-0.12
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
