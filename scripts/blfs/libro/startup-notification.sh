# startup-notification-0.12
# id: startup-notification
# descarga: https://www.freedesktop.org/software/startup-notification/releases/startup-notification-0.12.tar.gz
# md5: 2cd77326d4dcaed9a5a23a1232fb38e9
# obligatorias: Xorg Libraries, xcb-util-0.4.1
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install &&
install -v -m644 -D doc/startup-notification.txt \
    /usr/share/doc/startup-notification-0.12/startup-notification.txt
