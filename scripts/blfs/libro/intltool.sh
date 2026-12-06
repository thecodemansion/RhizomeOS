# Intltool-0.51.0
# id: intltool
# descarga: http://launchpad.net/intltool/trunk/0.51.0/+download/intltool-0.51.0.tar.gz
# md5: 12e517cac2b57a0121cda351570f1e63
# obligatorias: XML::Parser-2.59
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
sed -i 's:\\\${:\\\$\\{:' intltool-update.in

# --- bloque 2 ---
./configure --prefix=/usr &&
make

# --- bloque 3 (como root) ---
make install &&
install -v -m644 -D doc/I18N-HOWTO -t /usr/share/doc/intltool-0.51.0
