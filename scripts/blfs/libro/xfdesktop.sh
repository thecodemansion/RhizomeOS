# Xfdesktop-4.20.2
# id: xfdesktop
# descarga: https://archive.xfce.org/src/xfce/xfdesktop/4.20/xfdesktop-4.20.2.tar.bz2
# md5: 8789870145b82f5ba4f35c8a6522db2e
# obligatorias: Exo-4.20.0, libxfce4windowing-4.20.7, libwnck-43.3
# recomendadas: libnotify-0.8.8, startup-notification-0.12, thunar-4.20.9
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
