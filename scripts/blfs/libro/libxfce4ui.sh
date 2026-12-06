# libxfce4ui-4.20.2
# id: libxfce4ui
# descarga: https://archive.xfce.org/src/xfce/libxfce4ui/4.20/libxfce4ui-4.20.2.tar.bz2
# md5: ce54074a9ed7964b4a3274e8ac74d949
# obligatorias: GTK-3.24.52, Xfconf-4.20.0
# recomendadas: startup-notification-0.12
# opcionales: GTK-Doc-1.36.1, libgtop-2.41.3, libgudev-238

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
