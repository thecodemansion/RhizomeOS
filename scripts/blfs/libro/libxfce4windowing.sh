# libxfce4windowing-4.20.7
# id: libxfce4windowing
# descarga: https://archive.xfce.org/src/xfce/libxfce4windowing/4.20/libxfce4windowing-4.20.7.tar.bz2
# md5: 7f409dec4961e9340a29b273029453d2
# obligatorias: GTK-3.24.52, libdisplay-info-0.4.0, libwnck-43.3, xfce4-dev-tools-4.20.0
# recomendadas: -
# opcionales: GTK-Doc-1.36.1

# --- bloque 1 ---
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --enable-x11      \
            --disable-debug   &&
make

# --- bloque 2 (como root) ---
make install
