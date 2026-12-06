# Xorg Libinput Driver-1.5.0
# id: xorg-libinput-driver
# descarga: https://www.x.org/pub/individual/driver/xf86-input-libinput-1.5.0.tar.xz
# md5: f8d0fb6987d843e688d597c2b66ec824
# obligatorias: libinput-1.31.3, Xorg-Server-21.1.24
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
