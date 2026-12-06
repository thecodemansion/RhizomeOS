# Exo-4.20.0
# id: exo
# descarga: https://archive.xfce.org/src/xfce/exo/4.20/exo-4.20.0.tar.bz2
# md5: f059ec3d8686d4b322c42d19ebec0366
# obligatorias: GTK-3.24.52
# recomendadas: -
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr --sysconfdir=/etc &&
make

# --- bloque 2 (como root) ---
make install
