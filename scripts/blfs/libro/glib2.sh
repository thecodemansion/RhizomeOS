# GLib-2.88.3
# id: glib2
# descarga: https://download.gnome.org/sources/glib/2.88/glib-2.88.3.tar.xz
# md5: b61c04cfbf55b0d24fbe64e4ac9e9d56
# obligatorias: -
# recomendadas: docutils-0.23, libxslt-1.1.45, shared-mime-info-2.5.1, desktop-file-utils-0.28
# opcionales: Cairo-1.18.4, dbus-1.16.2, Fuse-3.18.2, GDB-17.2, Gjs-1.88.1, GTK-Doc-1.36.1, docbook-xml-4.5, docbook-xsl-nons-1.79.2, Gi-DocGen-2026.1, glib-networking-2.80.1, Mako-1.4.1, Markdown-3.10.2
# extra: https://download.gnome.org/sources/gobject-introspection/1.86/gobject-introspection-1.86.0.tar.xz fa0f2ae76868bf35ff725f940d75ec16
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/glib-skip_warnings-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../glib-skip_warnings-1.patch

# --- bloque 2 (como root) ---
if [ -e /usr/include/glib-2.0 ]; then
    rm -rf /usr/include/glib-2.0.old &&
    mv -vf /usr/include/glib-2.0{,.old}
fi

# --- bloque 3 ---
mkdir build &&
cd    build &&

meson setup ..                  \
      --prefix=/usr             \
      --buildtype=release       \
      -D introspection=disabled \
      -D glib_debug=disabled    \
      -D man-pages=enabled      \
      -D sysprof=disabled       &&
ninja

# --- bloque 4 (como root) ---
ninja install

# --- bloque 5 ---
tar xf ../../gobject-introspection-1.86.0.tar.xz &&

meson setup gobject-introspection-1.86.0 gi-build \
            --prefix=/usr --buildtype=release     &&
ninja -C gi-build

# --- bloque 6 (como root) ---
ninja -C gi-build install

# --- bloque 7 ---
meson configure -D introspection=enabled &&
ninja

# --- bloque 8 ---
sed "/docs_dir =/s|$| / 'glib-' + meson.project_version()|" \
    -i ../docs/reference/meson.build                        &&
meson configure -D documentation=true                       &&
ninja

# --- bloque 9 (como root) ---
ninja install
