# CMake-4.4.2
# id: cmake
# descarga: https://cmake.org/files/v4.4/cmake-4.4.2.tar.gz
# md5: 6911f0379d901db23619413f092b99ef
# obligatorias: -
# recomendadas: cURL-8.21.0, libarchive-3.8.9, libuv-1.52.1, nghttp2-1.70.0
# opcionales: GCC-16.2.0, Git-2.55.0, Mercurial-7.2.4, OpenJDK-21.0.12.1, Qt-6.11.2, Sphinx-9.1.0, Subversion-1.14.5

# --- bloque 1 ---
sed -i '/"lib64"/s/64//' Modules/GNUInstallDirs.cmake &&

./bootstrap --prefix=/usr        \
            --system-libs        \
            --mandir=/share/man  \
            --no-system-jsoncpp  \
            --no-system-cppdap   \
            --no-system-librhash \
            --docdir=/share/doc/cmake-4.4.2 &&
make

# --- bloque 2 (como root) ---
make install
