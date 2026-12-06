# libvorbis-1.3.7
# id: libvorbis
# descarga: https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.xz
# md5: 50902641d358135f06a8392e61c9ac77
# obligatorias: libogg-1.3.6
# recomendadas: -
# opcionales: Doxygen-1.18.0, texlive-20260301-source, install-tl-unx

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install &&
install -v -m644 doc/Vorbis* /usr/share/doc/libvorbis-1.3.7
