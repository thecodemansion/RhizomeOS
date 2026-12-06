# librsvg-2.62.3
# id: librsvg
# descarga: https://download.gnome.org/sources/librsvg/2.62/librsvg-2.62.3.tar.xz
# md5: bf6d56ffe4cfa5426cf1a67bcabdf5ce
# obligatorias: Cairo-1.18.4, cargo-c-0.10.24, Pango-1.58.2
# recomendadas: gdk-pixbuf-2.44.7, GLib-2.88.3, Vala-0.56.19
# opcionales: dav1d-1.5.4, docutils-0.23, Gi-DocGen-2026.1

# --- bloque 1 ---
sed -e "/OUTDIR/s|,| / 'librsvg-2.62.3', '--no-namespace-dir',|" \
    -e '/output/s|Rsvg-2.0|librsvg-2.62.3|'                      \
    -i doc/meson.build

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 3 ---
meson test -v

# --- bloque 4 (como root) ---
ninja install
