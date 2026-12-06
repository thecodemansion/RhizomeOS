# libxkbcommon-1.13.2
# id: libxkbcommon
# descarga: https://github.com/lfs-book/libxkbcommon/archive/v1.13.2/libxkbcommon-1.13.2.tar.gz
# md5: 07f838f575d62c267cfc53eaf5ee739b
# obligatorias: XKeyboardConfig-2.48
# recomendadas: libxcb-1.17.0, Wayland-1.26.0, Wayland-Protocols-1.49
# opcionales: Doxygen-1.18.0, Xorg-Server-21.1.24, Xwayland-24.1.13
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/libxkbcommon-1.13.2-upstream_fix-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../libxkbcommon-1.13.2-upstream_fix-1.patch

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..             \
      --prefix=/usr        \
      --buildtype=release  \
      -D enable-docs=false &&
ninja

# --- bloque 3 (como root) ---
ninja install
