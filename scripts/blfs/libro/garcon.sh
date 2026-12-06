# Garcon-4.20.0
# id: garcon
# descarga: https://archive.xfce.org/src/xfce/garcon/4.20/garcon-4.20.0.tar.bz2
# md5: fe17e9cb15a62013e0086183a446e89e
# obligatorias: libxfce4ui-4.20.2, GTK-3.24.52
# recomendadas: -
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
