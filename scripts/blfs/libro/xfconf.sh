# Xfconf-4.20.0
# id: xfconf
# descarga: https://archive.xfce.org/src/xfce/xfconf/4.20/xfconf-4.20.0.tar.bz2
# md5: ca596ff0a9be7fa655bb09cb05458644
# obligatorias: libxfce4util-4.20.1
# recomendadas: -
# opcionales: GTK-Doc-1.36.1, Vala-0.56.19

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
