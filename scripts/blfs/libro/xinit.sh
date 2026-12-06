# xinit-1.4.4
# id: xinit
# descarga: https://www.x.org/pub/individual/app/xinit-1.4.4.tar.xz
# md5: e7430a710261c9129b1280f26cb159a5
# obligatorias: Xorg Libraries
# recomendadas: twm-1.0.13.1, xclock-1.2.1, xterm-411
# opcionales: -

# --- bloque 1 ---
./configure $XORG_CONFIG --with-xinitdir=/etc/X11/app-defaults &&
make

# --- bloque 2 (como root) ---
make install &&
ldconfig
