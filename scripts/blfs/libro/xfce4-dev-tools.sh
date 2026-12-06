# xfce4-dev-tools-4.20.0
# id: xfce4-dev-tools
# descarga: http://archive.xfce.org/src/xfce/xfce4-dev-tools/4.20/xfce4-dev-tools-4.20.0.tar.bz2
# md5: bea58046e67b4274c022fcff893fa350
# obligatorias: GLib-2.88.3
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
