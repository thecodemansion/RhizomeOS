# Libdrm-2.4.134
# id: libdrm
# descarga: https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz
# md5: 0e70607bb5c2f7ecbc411e6a2fab8b22
# obligatorias: -
# recomendadas: Xorg Libraries
# opcionales: Cairo-1.18.4, CMake-4.4.2, docbook-xml-4.5, docbook-xsl-nons-1.79.2, docutils-0.23, libxslt-1.1.45, libatomic_ops-7.10.0, Valgrind-3.27.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=$XORG_PREFIX \
            --buildtype=release   \
            -D udev=true          \
            -D valgrind=disabled  \
            ..                    &&
ninja

# --- bloque 2 (como root) ---
ninja install
