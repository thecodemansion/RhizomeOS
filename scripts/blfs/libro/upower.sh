# UPower-1.91.3
# id: upower
# descarga: https://gitlab.freedesktop.org/upower/upower/-/archive/v1.91.3/upower-v1.91.3.tar.bz2
# md5: bf09da2eb695224e249e38077460414c
# obligatorias: libgudev-238, libusb-1.0.30
# recomendadas: Polkit-127
# opcionales: GLib-2.88.3, GTK-Doc-1.36.1, libxslt-1.1.45, docbook-xsl-nons-1.79.2, PyGObject-3.56.3, dbusmock-0.38.1, Umockdev-0.19.8

# --- bloque 1 ---
mkdir build               &&
cd    build               &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D gtk-doc=false    \
      -D man=false        &&
ninja

# --- bloque 2 (como root) ---
ninja install
