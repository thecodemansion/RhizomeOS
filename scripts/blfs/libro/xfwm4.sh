# Xfwm4-4.20.0
# id: xfwm4
# descarga: https://archive.xfce.org/src/xfce/xfwm4/4.20/xfwm4-4.20.0.tar.bz2
# md5: e74cfb30b6e9ebf9cbaac0827dd534e3
# obligatorias: libwnck-43.3, libxfce4ui-4.20.2
# recomendadas: startup-notification-0.12
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
