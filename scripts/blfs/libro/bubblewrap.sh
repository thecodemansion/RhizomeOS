# Bubblewrap-0.11.2
# id: bubblewrap
# descarga: https://github.com/containers/bubblewrap/releases/download/v0.11.2/bubblewrap-0.11.2.tar.xz
# md5: 6376255e2e505100e01b20c2dafa7faf
# obligatorias: -
# recomendadas: -
# opcionales: libxslt-1.1.45, libseccomp-2.6.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 ---
sed 's@symlink usr/lib64@ro-bind-try /lib64@' -i ../tests/libtest.sh

# --- bloque 3 (como root) ---
ninja install
