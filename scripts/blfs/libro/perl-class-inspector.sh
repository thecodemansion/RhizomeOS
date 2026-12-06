# Class::Inspector-1.36
# id: perl-class-inspector
# descarga: https://cpan.metacpan.org/authors/id/P/PL/PLICEASE/Class-Inspector-1.36.tar.gz
# md5: 084c3aeec023639d21ecbaf7d4460b21
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
perl Makefile.PL &&
make             &&
make test

# --- bloque 2 (como root) ---
make install
