# duktape-2.7.0
# id: duktape
# descarga: https://duktape.org/duktape-2.7.0.tar.xz
# md5: b3200b02ab80125b694bae887d7c1ca6
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
sed -i 's/-Os/-O2/' Makefile.sharedlibrary
make -f Makefile.sharedlibrary INSTALL_PREFIX=/usr

# --- bloque 2 (como root) ---
make -f Makefile.sharedlibrary INSTALL_PREFIX=/usr install
