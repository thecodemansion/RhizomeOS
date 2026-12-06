# libcanberra-0.30
# id: libcanberra
# descarga: https://0pointer.de/lennart/projects/libcanberra/libcanberra-0.30.tar.xz
# md5: 34cb7e4430afaf6f447c4ebdb9b42072
# obligatorias: libvorbis-1.3.7
# recomendadas: alsa-lib-1.2.16.1, gstreamer-1.28.6, GTK-3.24.52, sound-theme-freedesktop-0.8
# opcionales: PulseAudio-17.0
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/libcanberra-0.30-wayland-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../libcanberra-0.30-wayland-1.patch

# --- bloque 2 ---
./configure --prefix=/usr --disable-oss &&
make

# --- bloque 3 (como root) ---
make docdir=/usr/share/doc/libcanberra-0.30 install
