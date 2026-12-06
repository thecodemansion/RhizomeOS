# xfce4-session-4.20.4
# id: xfce4-session
# descarga: https://archive.xfce.org/src/xfce/xfce4-session/4.20/xfce4-session-4.20.4.tar.bz2
# md5: 048a3f838449dd75d358779b528b0a63
# obligatorias: libwnck-43.3, libxfce4windowing-4.20.7, libxfce4ui-4.20.2, Xfdesktop-4.20.2
# recomendadas: desktop-file-utils-0.28, XScreenSaver-6.15, shared-mime-info-2.5.1, polkit-gnome-0.105
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --disable-legacy-sm &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
update-desktop-database &&
update-mime-database /usr/share/mime

# --- bloque 4 ---
cat > ~/.xinitrc << "EOF"
dbus-launch --exit-with-x11 startxfce4
EOF

startx

# --- bloque 5 ---
startx &> ~/.x-session-errors
