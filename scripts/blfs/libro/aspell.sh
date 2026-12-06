# Aspell-0.60.8.2
# id: aspell
# descarga: https://ftpmirror.gnu.org/aspell/aspell-0.60.8.2.tar.gz
# md5: bc3f30321db5d44f112ab66084421225
# obligatorias: Which-2.25 and Alternatives
# recomendadas: -
# opcionales: -
# extra: https://ftpmirror.gnu.org/aspell/dict -
# extra: https://ftpmirror.gnu.org/aspell/dict/en/aspell6-en-2020.12.07-0.tar.bz2 -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install &&
ln -svfn aspell-0.60 /usr/lib/aspell &&

install -v -m755 -d /usr/share/doc/aspell-0.60.8.2/aspell{,-dev}.html &&

install -v -m644 manual/aspell.html/* \
    /usr/share/doc/aspell-0.60.8.2/aspell.html &&

install -v -m644 manual/aspell-dev.html/* \
    /usr/share/doc/aspell-0.60.8.2/aspell-dev.html

# --- bloque 3 (como root) ---
install -v -m 755 scripts/ispell /usr/bin/

# --- bloque 4 (como root) ---
install -v -m 755 scripts/spell /usr/bin/

# --- bloque 5 ---
tar xf ../aspell6-en-2020.12.07-0.tar.bz2 &&
cd aspell6-en-2020.12.07-0                &&

./configure &&
make

# --- bloque 6 (como root) ---
make install
