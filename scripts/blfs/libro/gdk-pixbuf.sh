# gdk-pixbuf-2.44.7
# id: gdk-pixbuf
# descarga: https://download.gnome.org/sources/gdk-pixbuf/2.44/gdk-pixbuf-2.44.7.tar.xz
# md5: 2a12da2133476b7b36fbfcadd7133315
# obligatorias: GLib-2.88.3, shared-mime-info-2.5.1
# recomendadas: docutils-0.23, glycin-2.1.5
# opcionales: Gi-DocGen-2026.1, libavif-1.4.2, libjpeg-turbo-3.2.0, libjxl-0.12.0, libpng-1.6.58, librsvg-2.62.3, tiff-4.7.2

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..                \
      --prefix=/usr           \
      --buildtype=release     \
      -D png=disabled         \
      -D gif=disabled         \
      -D jpeg=disabled        \
      -D tiff=disabled        \
      -D thumbnailer=disabled \
      --wrap-mode=nofallback  \
      $(pkgconf glycin-2 || echo -D glycin=disabled) &&
ninja

# --- bloque 2 ---
sed "/docs_dir =/s@\$@ / 'gdk-pixbuf-2.44.7'@" -i ../docs/meson.build &&
meson configure -D gtk_doc=true                                        &&
ninja

# --- bloque 3 (como root) ---
ninja install

# --- bloque 4 (como root) ---
gdk-pixbuf-query-loaders --update-cache
