# xfce4-panel-4.20.8
# id: xfce4-panel
# descarga: https://archive.xfce.org/src/xfce/xfce4-panel/4.20/xfce4-panel-4.20.8.tar.bz2
# md5: c4c7919a07c2c48cffea7a608ea86803
# obligatorias: Cairo-1.18.4, Exo-4.20.0, Garcon-4.20.0, libwnck-43.3, libxfce4windowing-4.20.7
# recomendadas: -
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
