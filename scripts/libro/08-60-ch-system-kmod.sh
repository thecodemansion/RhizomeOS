# 8.60. Kmod-34.2
# id: ch-system-kmod
# paquete: kmod-34.2.tar.xz

# --- bloque 1 ---
mkdir -p build
cd       build

meson setup --prefix=/usr ..    \
            --buildtype=release \
            -D manpages=false

# --- bloque 2 ---
ninja

# --- bloque 3 ---
ninja install
