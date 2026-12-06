# libepoxy-1.5.10
# id: libepoxy
# descarga: https://download.gnome.org/sources/libepoxy/1.5/libepoxy-1.5.10.tar.xz
# md5: 10c635557904aed5239a4885a7c4efb7
# obligatorias: Mesa-26.1.7
# recomendadas: -
# opcionales: Doxygen-1.18.0

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
