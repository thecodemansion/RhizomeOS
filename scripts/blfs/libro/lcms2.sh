# Little CMS-2.19.1
# id: lcms2
# descarga: https://github.com/mm2/Little-CMS/releases/download/lcms2.19.1/lcms2-2.19.1.tar.gz
# md5: 541978f73749499e9e0277bfe5a3c868
# obligatorias: -
# recomendadas: -
# opcionales: libjpeg-turbo-3.2.0, tiff-4.7.2

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
