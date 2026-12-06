# libxml2-2.15.3
# id: libxml2
# descarga: https://download.gnome.org/sources/libxml2/2.15/libxml2-2.15.3.tar.xz
# md5: b7b0123654f86ebf630a5cbedaafdece
# obligatorias: -
# recomendadas: icu-78.3
# opcionales: Doxygen-1.18.0, libxslt-1.1.45
# extra: https://www.w3.org/XML/Test/xmlts20130923.tar.gz -

# --- bloque 1 ---
sed -i "/'git'/,+3d" meson.build

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D history=enabled  \
      -D icu=enabled      &&
ninja

# --- bloque 3 ---
sed -e "/^dir_doc/s/\$/ + '-' + meson.project_version()/" \
    -i ../meson.build                                     &&
meson configure -D docs=enabled                           &&
ninja

# --- bloque 4 ---
tar xf ../../xmlts20130923.tar.gz -C ..

# --- bloque 5 ---
systemctl stop httpd.service

# --- bloque 6 (como root) ---
ninja install

# --- bloque 7 (como root) ---
sed "s/--static/--shared/" -i /usr/bin/xml2-config
