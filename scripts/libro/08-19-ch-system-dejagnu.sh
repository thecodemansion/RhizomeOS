# 8.19. DejaGNU-1.6.3
# id: ch-system-dejagnu
# paquete: dejagnu-1.6.3.tar.gz
# avisos: TESTS

# --- bloque 1 ---
mkdir -v build
cd       build

# --- bloque 2 ---
../configure --prefix=/usr
makeinfo --html --no-split -o doc/dejagnu.html ../doc/dejagnu.texi
makeinfo --plaintext       -o doc/dejagnu.txt  ../doc/dejagnu.texi

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
install -v -dm755  /usr/share/doc/dejagnu-1.6.3
install -v -m644   doc/dejagnu.{html,txt} /usr/share/doc/dejagnu-1.6.3
