# FriBidi-1.0.16
# id: fribidi
# descarga: https://github.com/fribidi/fribidi/releases/download/v1.0.16/fribidi-1.0.16.tar.xz
# md5: 333ad150991097a627755b752b87f9ff
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
