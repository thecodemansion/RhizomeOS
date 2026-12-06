# libpsl-0.23.3
# id: libpsl
# descarga: https://github.com/rockdaboot/libpsl/releases/download/0.23.3/libpsl-0.23.3.tar.gz
# md5: 596df43f3c2a8f1d4a677b032ccbc820
# obligatorias: -
# recomendadas: libidn2-2.3.8, libunistring-1.4.2
# opcionales: GTK-Doc-1.36.1, icu-78.3, libidn-1.44, Valgrind-3.27.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release &&

ninja

# --- bloque 2 (como root) ---
ninja install
