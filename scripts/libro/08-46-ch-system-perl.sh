# 8.46. Perl-5.44.0
# id: ch-system-perl
# paquete: perl-5.44.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
export BUILD_ZLIB=False
export BUILD_BZIP2=0

# --- bloque 2 ---
sh Configure -des                                          \
             -D prefix=/usr                                \
             -D vendorprefix=/usr                          \
             -D privlib=/usr/lib/perl5/5.44/core_perl      \
             -D archlib=/usr/lib/perl5/5.44/core_perl      \
             -D sitelib=/usr/lib/perl5/5.44/site_perl      \
             -D sitearch=/usr/lib/perl5/5.44/site_perl     \
             -D vendorlib=/usr/lib/perl5/5.44/vendor_perl  \
             -D vendorarch=/usr/lib/perl5/5.44/vendor_perl \
             -D man1dir=/usr/share/man/man1                \
             -D man3dir=/usr/share/man/man3                \
             -D pager="/usr/bin/less -isR"                 \
             -D useshrplib                                 \
             -D usethreads

# --- bloque 3 ---
make

# --- bloque 4 --- tests
TEST_JOBS=$(nproc) make test_harness

# --- bloque 5 ---
make install
unset BUILD_ZLIB BUILD_BZIP2
