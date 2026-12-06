# Fontconfig-2.18.3
# id: fontconfig
# descarga: https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/2.18.3/fontconfig-2.18.3.tar.xz
# md5: ce819e229ca6fb7d1be47a192d6681a3
# obligatorias: FreeType-2.14.3
# recomendadas: -
# opcionales: Bubblewrap-0.11.2, cURL-8.21.0, libarchive-3.8.9, json-c-0.19, DocBook-utils-0.6.14, libxml2-2.15.3, texlive-20260301-source, install-tl-unx

# --- bloque 1 ---
./configure --prefix=/usr        \
            --sysconfdir=/etc    \
            --localstatedir=/var \
            --disable-docs       \
            --docdir=/usr/share/doc/fontconfig-2.18.3 &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
install -v -dm755 \
        /usr/share/{man/man{1,3,5},doc/fontconfig-2.18.3} &&
install -v -m644 fc-*/*.1         /usr/share/man/man1 &&
install -v -m644 doc/*.3          /usr/share/man/man3 &&
install -v -m644 doc/fonts-conf.5 /usr/share/man/man5 &&
install -v -m644 doc/*.{pdf,sgml,txt,html} \
                                  /usr/share/doc/fontconfig-2.18.3
