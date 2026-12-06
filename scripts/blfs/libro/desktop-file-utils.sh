# desktop-file-utils-0.28
# id: desktop-file-utils
# descarga: https://www.freedesktop.org/software/desktop-file-utils/releases/desktop-file-utils-0.28.tar.xz
# md5: dec5d7265c802db1fde3980356931b7b
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: Emacs-31.1

# --- bloque 1 (como root) ---
rm -fv /usr/bin/desktop-file-edit

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 3 (como root) ---
ninja install

# --- bloque 4 (como root) ---
install -vdm755 /usr/share/applications &&
update-desktop-database /usr/share/applications
