# Graphite2-1.3.14
# id: graphite2
# descarga: https://github.com/silnrsi/graphite/releases/download/1.3.14/graphite2-1.3.14.tgz
# md5: 1bccb985a7da01092bfb53bb5041e836
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: FreeType-2.14.3, harfBuzz-14.3.1, Asciidoc-10.2.1, Doxygen-1.18.0, texlive-20260301-source, install-tl-unx

# --- bloque 1 ---
sed -i '/cmptest/d' tests/CMakeLists.txt

# --- bloque 2 ---
sed -i '/cmake_policy(SET CMP0012 NEW)/d' CMakeLists.txt &&
sed -i 's/PythonInterp/Python3/' CMakeLists.txt          &&
find . -name CMakeLists.txt | xargs sed -i 's/VERSION 2.8.0 FATAL_ERROR/VERSION 4.0.0/'

# --- bloque 3 ---
sed -i '/Font.h/i #include <cstdint>' tests/featuremap/featuremaptest.cpp

# --- bloque 4 ---
mkdir build &&
cd    build &&

cmake -D CMAKE_INSTALL_PREFIX=/usr .. &&
make

# --- bloque 5 ---
make docs

# --- bloque 6 (como root) ---
make install

# --- bloque 7 (como root) ---
install -v -d -m755 /usr/share/doc/graphite2-1.3.14 &&

cp      -v -f    doc/{GTF,manual}.html \
                    /usr/share/doc/graphite2-1.3.14 &&
cp      -v -f    doc/{GTF,manual}.pdf \
                    /usr/share/doc/graphite2-1.3.14
