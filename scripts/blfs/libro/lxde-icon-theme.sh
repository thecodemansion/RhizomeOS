# lxde-icon-theme-0.5.1
# id: lxde-icon-theme
# descarga: https://downloads.sourceforge.net/lxde/lxde-icon-theme-0.5.1.tar.xz
# md5: 7467133275edbbcc79349379235d4411
# obligatorias: -
# recomendadas: -
# opcionales: GTK-3.24.52

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 (como root) ---
make install

# --- bloque 3 ---
gtk-update-icon-cache -qf /usr/share/icons/nuoveXT2
