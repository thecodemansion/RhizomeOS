# Cairo-1.18.4
# id: cairo
# descarga: https://www.cairographics.org/releases/cairo-1.18.4.tar.xz
# md5: db575fb41bbda127e0147e401f36f8ac
# obligatorias: libpng-1.6.58, Pixman-0.46.4
# recomendadas: Fontconfig-2.18.3, GLib-2.88.3, Xorg Libraries
# opcionales: ghostscript-10.07.1, GTK-Doc-1.36.1, Libdrm-2.4.134, librsvg-2.62.3, libxml2-2.15.3, LZO-2.10, Poppler-26.08.0, Valgrind-3.27.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
