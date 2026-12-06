# thunar-4.20.9
# id: thunar
# descarga: https://archive.xfce.org/src/xfce/thunar/4.20/thunar-4.20.9.tar.bz2
# md5: 7d6daadb0c241ebfaed2684950a67f74
# obligatorias: Exo-4.20.0, hicolor-icon-theme-0.18
# recomendadas: libgudev-238, libnotify-0.8.8
# opcionales: GTK-Doc-1.36.1, Gvfs-1.60.2, libexif-0.6.26, tumbler-4.20.2

# --- bloque 1 ---
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --docdir=/usr/share/doc/thunar-4.20.9 &&
make

# --- bloque 2 (como root) ---
make install
