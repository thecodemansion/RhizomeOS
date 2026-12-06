# libdisplay-info-0.4.0
# id: libdisplay-info
# descarga: https://gitlab.freedesktop.org/emersion/libdisplay-info/-/releases/0.4.0/downloads/libdisplay-info-0.4.0.tar.xz
# md5: af9f07493bd5ff560a98b95ea4c5c129
# obligatorias: hwdata-0.410
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
