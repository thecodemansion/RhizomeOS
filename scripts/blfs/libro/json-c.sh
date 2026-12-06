# json-c-0.19
# id: json-c
# descarga: https://s3.amazonaws.com/json-c_releases/releases/json-c-0.19.tar.gz
# md5: 5678f1373ba51e0041b574c0411c696b
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: Doxygen-1.18.0, Graphviz-15.1.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

cmake -D CMAKE_INSTALL_PREFIX=/usr \
      -D CMAKE_BUILD_TYPE=Release  \
      -D BUILD_STATIC_LIBS=OFF     \
      .. &&
make

# --- bloque 2 ---
doxygen doc/Doxyfile

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
install -d -vm755 /usr/share/doc/json-c-0.19 &&
install -v -m644 doc/html/* /usr/share/doc/json-c-0.19
