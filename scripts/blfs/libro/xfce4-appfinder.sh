# xfce4-appfinder-4.20.0
# id: xfce4-appfinder
# descarga: https://archive.xfce.org/src/xfce/xfce4-appfinder/4.20/xfce4-appfinder-4.20.0.tar.bz2
# md5: e60f6c2521a985c6cfe09057d4fb2d69
# obligatorias: Garcon-4.20.0
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
