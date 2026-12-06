# File::ShareDir-1.118
# id: perl-file-sharedir
# descarga: https://cpan.metacpan.org/authors/id/R/RE/REHSACK/File-ShareDir-1.118.tar.gz
# md5: 0084f730f4e3d4d89703d92b3ea82f54
# obligatorias: Class::Inspector-1.36, File::ShareDir::Install-0.14
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
perl Makefile.PL &&
make             &&
make test

# --- bloque 2 (como root) ---
make install
