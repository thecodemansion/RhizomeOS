# Mesa-26.1.7
# id: mesa
# descarga: https://mesa.freedesktop.org/archive/mesa-26.1.7.tar.xz
# md5: 1a3ea044abc823e2db8c6041e5adcc4f
# obligatorias: Xorg Libraries, Libdrm-2.4.134, Mako-1.4.1, PyYAML-6.0.3
# recomendadas: -
# opcionales: libdisplay-info-0.4.0, libunwind-1.8.3, lm-sensors-3-6-2, Valgrind-3.27.1
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/mesa-add_xdemos-5.patch -

# --- bloque 1 ---
lspci | grep VGA

# --- bloque 2 ---
patch -Np1 -i ../mesa-add_xdemos-5.patch

# --- bloque 3 ---
mkdir build &&
cd    build &&

meson setup ..                 \
      --prefix=$XORG_PREFIX    \
      --buildtype=release      \
      -D platforms=x11,wayland \
      -D gallium-drivers=auto  \
      -D vulkan-drivers=auto   \
      -D valgrind=disabled     \
      -D video-codecs=all      \
      -D libunwind=disabled    &&

ninja

# --- bloque 4 ---
meson configure -D build-tests=true &&
ninja test

# --- bloque 5 (como root) ---
ninja install

# --- bloque 6 (como root) ---
cp -rv ../docs -T /usr/share/doc/mesa-26.1.7
