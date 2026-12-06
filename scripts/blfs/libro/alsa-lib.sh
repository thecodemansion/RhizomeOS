# alsa-lib-1.2.16.1
# id: alsa-lib
# descarga: https://www.alsa-project.org/files/pub/lib/alsa-lib-1.2.16.1.tar.bz2
# md5: c14c9f94f78f76924c13668954997a33
# obligatorias: -
# recomendadas: Systemd-261.2
# opcionales: Doxygen-1.18.0
# extra: https://www.alsa-project.org/files/pub/lib/alsa-ucm-conf-1.2.16.1.tar.bz2 -

# --- bloque 1 ---
./configure &&
make

# --- bloque 2 ---
make doc

# --- bloque 3 (como root) ---
make install &&
tar -C /usr/share/alsa --strip-components=1 -xf ../alsa-ucm-conf-1.2.16.1.tar.bz2

# --- bloque 4 (como root) ---
install -v -d -m755 /usr/share/doc/alsa-lib-1.2.16.1/html/search &&
install -v -m644 doc/doxygen/html/*.* \
                /usr/share/doc/alsa-lib-1.2.16.1/html &&
install -v -m644 doc/doxygen/html/search/* \
                /usr/share/doc/alsa-lib-1.2.16.1/html/search
