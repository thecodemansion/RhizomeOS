# Wayland-1.26.0
# id: wayland
# descarga: https://gitlab.freedesktop.org/wayland/wayland/-/releases/1.26.0/downloads/wayland-1.26.0.tar.xz
# md5: 64c593ccf6820635765a952ec5f34fbb
# obligatorias: libxml2-2.15.3
# recomendadas: -
# opcionales: Doxygen-1.18.0, Graphviz-15.1.1, xmlto-0.0.29

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D documentation=false &&
ninja

# --- bloque 2 (como root) ---
ninja install
