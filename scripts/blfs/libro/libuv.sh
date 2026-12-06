# libuv-1.52.1
# id: libuv
# descarga: https://dist.libuv.org/dist/v1.52.1/libuv-v1.52.1.tar.gz
# md5: db711bbe3822dd4fe51fad0cd78baa57
# obligatorias: -
# recomendadas: -
# opcionales: Sphinx-9.1.0

# --- bloque 1 ---
sh autogen.sh                              &&
./configure --prefix=/usr --disable-static &&
make 

# --- bloque 2 ---
make man -C docs

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
install -Dm644 docs/build/man/libuv.1 /usr/share/man/man1
