# itstool-2.0.7
# id: itstool
# descarga: https://github.com/itstool/itstool/archive/2.0.7/itstool-2.0.7.tar.gz
# md5: e759b258617a912acce630de3fa43957
# obligatorias: docbook-xml-4.5, lxml-6.1.1
# recomendadas: -
# opcionales: -
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/itstool-2.0.7-lxml-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../itstool-2.0.7-lxml-1.patch

# --- bloque 2 ---
PYTHON=/usr/bin/python3 ./autogen.sh --prefix=/usr &&
make

# --- bloque 3 (como root) ---
make install
