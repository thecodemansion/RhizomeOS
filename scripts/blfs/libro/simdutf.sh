# simdutf-9.0.0
# id: simdutf
# descarga: https://github.com/simdutf/simdutf/archive/v9.0.0/simdutf-9.0.0.tar.gz
# md5: a20af35e2a7c9737d97b7beae96e7146
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

cmake -D CMAKE_INSTALL_PREFIX=/usr  \
      -D CMAKE_BUILD_TYPE=Release   \
      -D BUILD_SHARED_LIBS=ON       \
      -G Ninja ..                   &&
ninja

# --- bloque 2 (como root) ---
ninja install
