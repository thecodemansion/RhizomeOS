# Pango-1.58.2
# id: pango
# descarga: https://download.gnome.org/sources/pango/1.58/pango-1.58.2.tar.xz
# md5: 7b5640fd9adfa24554a88b2b9a6cd3f3
# obligatorias: Fontconfig-2.18.3, FreeType-2.14.3, harfBuzz-14.3.1, FriBidi-1.0.16, GLib-2.88.3
# recomendadas: Cairo-1.18.4, harfBuzz-14.3.1, Xorg Libraries
# opcionales: docutils-0.23, Gi-DocGen-2026.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr            \
            --buildtype=release      \
            --wrap-mode=nofallback   \
            -D introspection=enabled \
            ..                       &&
ninja

# --- bloque 2 ---
meson configure -D man-pages=true &&
ninja

# --- bloque 3 ---
sed "/docs_dir =/s@\$@ / 'pango-1.58.2'@" -i ../docs/meson.build &&
meson configure -D documentation=true                            &&
ninja

# --- bloque 4 (como root) ---
ninja install
