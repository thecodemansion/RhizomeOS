# polkit-gnome-0.105
# id: polkit-gnome
# descarga: https://download.gnome.org/sources/polkit-gnome/0.105/polkit-gnome-0.105.tar.xz
# md5: 50ecad37c8342fb4a52f590db7530621
# obligatorias: AccountsService-26.27.3, GTK-3.24.52, Intltool-0.51.0, Polkit-127
# recomendadas: -
# opcionales: -
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/polkit-gnome-0.105-consolidated_fixes-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../polkit-gnome-0.105-consolidated_fixes-1.patch

# --- bloque 2 ---
./configure --prefix=/usr &&
make

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
mkdir -p /etc/xdg/autostart &&
cat > /etc/xdg/autostart/polkit-gnome-authentication-agent-1.desktop << "EOF"
[Desktop Entry]
Name=PolicyKit Authentication Agent
Comment=PolicyKit Authentication Agent
Exec=/usr/libexec/polkit-gnome-authentication-agent-1
Terminal=false
Type=Application
Categories=
NoDisplay=true
OnlyShowIn=GNOME;XFCE;Unity;
AutostartCondition=GNOME3 unless-session gnome
EOF
