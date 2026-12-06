# sassc-3.6.2
# id: sassc
# descarga: https://github.com/sass/sassc/archive/3.6.2/sassc-3.6.2.tar.gz
# md5: 4c3b06ce2979f2a9f0a35093e501d8bb
# obligatorias: -
# recomendadas: -
# opcionales: -
# extra: https://github.com/sass/libsass/archive/3.6.6/libsass-3.6.6.tar.gz afda97284d75a030cabadf5b9f998a3b

# --- bloque 1 ---
tar -xf ../libsass-3.6.6.tar.gz &&
pushd libsass-3.6.6 &&

autoreconf -fi &&

./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 ---
popd &&
autoreconf -fi &&

./configure --prefix=/usr &&
make

# --- bloque 4 (como root) ---
make install
