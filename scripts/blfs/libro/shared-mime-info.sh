# shared-mime-info-2.5.1
# id: shared-mime-info
# descarga: https://gitlab.freedesktop.org/xdg/shared-mime-info/-/archive/2.5.1/shared-mime-info-2.5.1.tar.gz
# md5: 5f8baa7bac254ea9e65782f754a2880b
# obligatorias: GLib-2.88.3, libxml2-2.15.3
# recomendadas: -
# opcionales: Git-2.55.0, xmlto-0.0.29

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr         \
            --buildtype=release   \
            -D update-mimedb=true \
            -D build-tests=false  \
            -D build-spec=false   \
            .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
