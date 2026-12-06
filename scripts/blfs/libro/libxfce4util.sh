# libxfce4util-4.20.1
# id: libxfce4util
# descarga: https://archive.xfce.org/src/xfce/libxfce4util/4.20/libxfce4util-4.20.1.tar.bz2
# md5: 8e30b7735333f74d80c379e15d9da145
# obligatorias: GLib-2.88.3
# recomendadas: Vala-0.56.19
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
