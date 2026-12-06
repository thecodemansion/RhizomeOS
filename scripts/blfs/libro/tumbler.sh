# tumbler-4.20.2
# id: tumbler
# descarga: https://archive.xfce.org/src/xfce/tumbler/4.20/tumbler-4.20.2.tar.bz2
# md5: 544cd05cf6ec8d16c8c812529d09b34b
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: cURL-8.21.0, gdk-pixbuf-2.44.7, GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
