# xfce4-power-manager-4.20.1
# id: xfce4-power-manager
# descarga: https://archive.xfce.org/src/xfce/xfce4-power-manager/4.20/xfce4-power-manager-4.20.1.tar.bz2
# md5: 021ff5a9f6111e3bedfad87dddf91420
# obligatorias: libnotify-0.8.8, UPower-1.91.3, xfce4-panel-4.20.8
# recomendadas: Polkit-127
# opcionales: NetworkManager-1.58.1

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
