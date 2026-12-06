# File::ShareDir::Install-0.14
# id: perl-file-sharedir-install
# descarga: https://cpan.metacpan.org/authors/id/E/ET/ETHER/File-ShareDir-Install-0.14.tar.gz
# md5: bac4d924f3d863b00648ab56ec0dcbdc
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
perl Makefile.PL &&
make             &&
make test

# --- bloque 2 (como root) ---
make install
