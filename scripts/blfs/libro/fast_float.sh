# fast_float-8.2.10
# id: fast_float
# descarga: https://github.com/fastfloat/fast_float/archive/v8.2.10/fast_float-8.2.10.tar.gz
# md5: ddcf64ffe15f1e1ed964a355db7a04f3
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: Git-2.55.0

# --- bloque 1 ---
mkdir build &&
cd    build &&

cmake -D CMAKE_INSTALL_PREFIX=/usr \
      -D CMAKE_BUILD_TYPE=Release  \
      -G Ninja ..

# --- bloque 2 (como root) ---
ninja install
