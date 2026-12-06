# tumbler-4.20.2
# id: tumbler
# descarga: https://archive.xfce.org/src/xfce/tumbler/4.20/tumbler-4.20.2.tar.bz2
# md5: 544cd05cf6ec8d16c8c812529d09b34b
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: cURL-8.21.0, FreeType-2.14.3, gdk-pixbuf-2.44.7, gst-plugins-base-1.28.6, GTK-Doc-1.36.1, libjpeg-turbo-3.2.0, libgsf-1.14.58, libpng-1.6.58, Poppler-26.08.0

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
