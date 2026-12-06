# GTK-Doc-1.36.1
# id: gtk-doc
# descarga: https://download.gnome.org/sources/gtk-doc/1.36/gtk-doc-1.36.1.tar.xz
# md5: 819b11aa730cf5108f1df3f0eec91cf9
# obligatorias: docbook-xml-4.5, docbook-xsl-nons-1.79.2, GLib-2.88.3, itstool-2.0.7, libxslt-1.1.45, Pygments-2.20.0
# recomendadas: -
# opcionales: fop-2.11, Which-2.25 and Alternatives, lxml-6.1.1

# --- bloque 1 ---
mkdir -p build &&
cd       build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D tests=false      &&
ninja

# --- bloque 2 (como root) ---
ninja install

# --- bloque 3 ---
meson configure -D tests=true &&
ninja test
