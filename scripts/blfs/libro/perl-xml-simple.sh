# XML::Simple-2.25
# id: perl-xml-simple
# descarga: https://www.cpan.org/authors/id/G/GR/GRANTM/XML-Simple-2.25.tar.gz
# md5: bb841dce889a26c89a1c2739970e9fbc
# obligatorias: -
# recomendadas: XML::Parser-2.59
# opcionales: XML::SAX-1.02

# --- bloque 1 ---
perl Makefile.PL &&
make             &&
make test

# --- bloque 2 (como root) ---
make install
