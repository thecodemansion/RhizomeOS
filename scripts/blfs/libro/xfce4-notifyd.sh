# xfce4-notifyd-0.9.7
# id: xfce4-notifyd
# descarga: https://archive.xfce.org/src/apps/xfce4-notifyd/0.9/xfce4-notifyd-0.9.7.tar.bz2
# md5: d5bfe1fd8e8da9d64367a1f520d88633
# obligatorias: libnotify-0.8.8, libxfce4ui-4.20.2, libcanberra-0.30, xfce4-dev-tools-4.20.0, xfce4-panel-4.20.8
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 ---
/usr/lib/xfce4/notifyd/xfce4-notifyd &
notify-send -i info Information "Hi ${USER}, This is a Test"
