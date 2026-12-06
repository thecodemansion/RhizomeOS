# fmt-12.2.0
# id: fmt
# descarga: https://github.com/fmtlib/fmt/archive/12.2.0/fmt-12.2.0.tar.gz
# md5: 7be257d8bfad55bc9eabb1288ad895be
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
mkdir build &&
cd    build &&

cmake -D CMAKE_INSTALL_PREFIX=/usr     \
      -D CMAKE_INSTALL_LIBDIR=/usr/lib \
      -D BUILD_SHARED_LIBS=ON          \
      -D FMT_TEST=OFF                  \
      -G Ninja ..                      &&
ninja

# --- bloque 2 ---
cmake -D FMT_TEST=ON .. &&
ninja                   &&
ninja test

# --- bloque 3 (como root) ---
ninja install
