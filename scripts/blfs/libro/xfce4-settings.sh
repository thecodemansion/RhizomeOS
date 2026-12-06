# xfce4-settings-4.20.5
# id: xfce4-settings
# descarga: https://archive.xfce.org/src/xfce/xfce4-settings/4.20/xfce4-settings-4.20.5.tar.bz2
# md5: 681c73af0e2db6f0e13ff61db265556c
# obligatorias: Exo-4.20.0, Garcon-4.20.0, gnome-icon-theme-3.12.0, lxde-icon-theme-0.5.1
# recomendadas: libcanberra-0.30, libnotify-0.8.8, libxklavier-5.4
# opcionales: Colord-1.4.8, libinput-1.31.3, UPower-1.91.3

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
