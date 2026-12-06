# libnotify-0.8.8
# id: libnotify
# descarga: https://download.gnome.org/sources/libnotify/0.8/libnotify-0.8.8.tar.xz
# md5: 35bef24dc1e9a336394556d09345e078
# obligatorias: gdk-pixbuf-2.44.7, notification-daemon-3.20.0, xfce4-notifyd-0.9.7, lxqt-notificationd-2.4.0
# recomendadas: GTK-4.22.4
# opcionales: GLib-2.88.3, Gi-DocGen-2026.1, xmlto-0.0.29, dbusmock-0.38.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr       \
            --buildtype=release \
            -D gtk_doc=false    \
            -D man=false        \
            ..                  &&
ninja

# --- bloque 2 ---
sed "/docs_dir =/s@\$@ / 'libnotify'@" \
    -i ../docs/reference/meson.build   &&
meson configure -D gtk_doc=true        &&
ninja

# --- bloque 3 (como root) ---
ninja install &&
if [ -e /usr/share/doc/libnotify ]; then
  rm -rf /usr/share/doc/libnotify-0.8.8
  mv -v  /usr/share/doc/libnotify{,-0.8.8}
fi
