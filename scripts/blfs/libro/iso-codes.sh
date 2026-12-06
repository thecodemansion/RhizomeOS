# ISO Codes-4.20.1
# id: iso-codes
# descarga: https://salsa.debian.org/iso-codes-team/iso-codes/-/archive/v4.20.1/iso-codes-v4.20.1.tar.gz
# md5: a8f16a62662ec13e55ca255a7c036ee3
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
