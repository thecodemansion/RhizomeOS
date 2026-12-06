# Wayland-Protocols-1.49
# id: wayland-protocols
# descarga: https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases/1.49/downloads/wayland-protocols-1.49.tar.xz
# md5: 5685f769a227f2d4143d983ad07edaba
# obligatorias: Wayland-1.26.0
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release &&
ninja

# --- bloque 2 (como root) ---
ninja install
