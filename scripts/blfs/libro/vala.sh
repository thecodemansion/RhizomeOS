# Vala-0.56.19
# id: vala
# descarga: https://download.gnome.org/sources/vala/0.56/vala-0.56.19.tar.xz
# md5: a2dc825de503fad703584cfb0ed50302
# obligatorias: GLib-2.88.3
# recomendadas: Graphviz-15.1.1
# opcionales: dbus-1.16.2, libxslt-1.1.45

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
