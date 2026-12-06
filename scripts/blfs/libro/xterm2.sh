# xterm-411
# id: xterm2
# descarga: https://invisible-mirror.net/archives/xterm/xterm-411.tgz
# md5: 08193f9b11db32c37aad00be4e386933
# obligatorias: luit-20250912, DejaVu fonts
# recomendadas: -
# opcionales: Emacs-31.1, Valgrind-3.27.1

# --- bloque 1 ---
sed -i '/v0/{n;s/new:/new:kb=^?:/}' termcap &&
printf '\tkbs=\\177,\n' >> terminfo &&

TERMINFO=/usr/share/terminfo \
./configure $XORG_CONFIG     \
            --with-app-defaults=/etc/X11/app-defaults &&

make

# --- bloque 2 (como root) ---
make install &&

mkdir -pv /usr/share/applications &&
cp -v *.desktop /usr/share/applications/

# --- bloque 3 (como root) ---
cat >> /etc/X11/app-defaults/XTerm << "EOF"
*VT100*locale: true
*VT100*faceName: Monospace
*VT100*faceSize: 10
*backarrowKeyIsErase: true
*ptyInitialErase: true
EOF
