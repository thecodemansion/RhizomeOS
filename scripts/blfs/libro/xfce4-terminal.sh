# xfce4-terminal-1.2.0
# id: xfce4-terminal
# descarga: https://archive.xfce.org/src/apps/xfce4-terminal/1.2/xfce4-terminal-1.2.0.tar.xz
# md5: 1662d52f7ffdcfde7c4ef76fd2358947
# obligatorias: libxfce4ui-4.20.2, VTE-0.84.1
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
sed -e '570i #ifdef HAVE_GTK_LAYER_SHELL' \
    -e '574a #endif'                      \
    -i  terminal/terminal-window-dropdown.c

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..      \
      --prefix=/usr \
      --buildtype=release &&
ninja

# --- bloque 3 (como root) ---
ninja install
