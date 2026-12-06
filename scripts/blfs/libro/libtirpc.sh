# libtirpc-1.3.7
# id: libtirpc
# descarga: https://downloads.sourceforge.net/libtirpc/libtirpc-1.3.7.tar.bz2
# md5: 74f97df306b8d6149d3d9898a1d44c6e
# obligatorias: -
# recomendadas: -
# opcionales: MIT Kerberos V5-1.22.2

# --- bloque 1 ---
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --disable-static  \
            --disable-gssapi  &&

make

# --- bloque 2 (como root) ---
make install
