# docbook-xsl-nons-1.79.2
# id: docbook-xsl
# descarga: https://github.com/docbook/xslt10-stylesheets/releases/download/release/1.79.2/docbook-xsl-nons-1.79.2.tar.bz2
# md5: 2666d1488d6ced1551d15f31d7ed8c38
# obligatorias: -
# recomendadas: libxml2-2.15.3
# opcionales: apache-ant-1.10.17, libxslt-1.1.45, Ruby-4.0.6, Zip-3.0, apache-ant-1.10.17
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/docbook-xsl-nons-1.79.2-stack_fix-1.patch -
# extra: https://github.com/docbook/xslt10-stylesheets/releases/download/release/1.79.2/docbook-xsl-doc-1.79.2.tar.bz2 62375ca864fc198cb2b17d98209d0b8c

# --- bloque 1 ---
patch -Np1 -i ../docbook-xsl-nons-1.79.2-stack_fix-1.patch

# --- bloque 2 ---
tar -xf ../docbook-xsl-doc-1.79.2.tar.bz2 --strip-components=1

# --- bloque 3 (como root) ---
install -v -m755 -d /usr/share/xml/docbook/xsl-stylesheets-nons-1.79.2 &&

cp -v -R VERSION assembly common eclipse epub epub3 extensions fo        \
         highlighting html htmlhelp images javahelp lib manpages params  \
         profiling roundtrip slides template tests tools webhelp website \
         xhtml xhtml-1_1 xhtml5                                          \
    /usr/share/xml/docbook/xsl-stylesheets-nons-1.79.2 &&

ln -svf VERSION /usr/share/xml/docbook/xsl-stylesheets-nons-1.79.2/VERSION.xsl &&

install -v -m644 -D README \
                    /usr/share/doc/docbook-xsl-nons-1.79.2/README.txt &&

install -v -m644    RELEASE-NOTES* NEWS* \
                    /usr/share/doc/docbook-xsl-nons-1.79.2

# --- bloque 4 (como root) ---
cp -v -R doc/* /usr/share/doc/docbook-xsl-nons-1.79.2

# --- bloque 5 (como root) ---
(set -e

 install -v -d -m755 /etc/xml
 [ -e /etc/xml/catalog ] || xmlcatalog --noout --create /etc/xml/catalog

 for uri in http{,s}://cdn.docbook.org/release/xsl-nons/{1.79.2,current} \
            http://docbook.sourceforge.net/release/xsl/current; do
   for rewrite in System URI; do
     xmlcatalog --noout --add "rewrite$rewrite"             \
       "$uri"                                               \
       "/usr/share/xml/docbook/xsl-stylesheets-nons-1.79.2" \
       /etc/xml/catalog
   done
 done)

# --- bloque 6 ---
xmlcatalog --noout --add "rewriteSystem"                          \
           "http://docbook.sourceforge.net/release/xsl/<version>" \
           "/usr/share/xml/docbook/xsl-stylesheets-<version>"     \
           /etc/xml/catalog &&

xmlcatalog --noout --add "rewriteURI"                             \
           "http://docbook.sourceforge.net/release/xsl/<version>" \
           "/usr/share/xml/docbook/xsl-stylesheets-<version>"     \
           /etc/xml/catalog
