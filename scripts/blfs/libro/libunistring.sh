# libunistring-1.4.2
# id: libunistring
# descarga: https://ftpmirror.gnu.org/libunistring/libunistring-1.4.2.tar.xz
# md5: e033195d90d0803063f3fecc77148124
# obligatorias: -
# recomendadas: -
# opcionales: texlive-20260301-source, install-tl-unx

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/libunistring-1.4.2 &&
make

# --- bloque 2 (como root) ---
make install
