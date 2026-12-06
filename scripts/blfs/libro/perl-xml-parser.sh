# XML::Parser-2.59
# id: perl-xml-parser
# descarga: https://www.cpan.org/authors/id/T/TO/TODDR/XML-Parser-2.59.tar.gz
# md5: f483e6b8541d60a84e4bf50803e476bc
# obligatorias: File::ShareDir-1.118
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
perl Makefile.PL &&
make             &&
make test

# --- bloque 2 (como root) ---
make install
