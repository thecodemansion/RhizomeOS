# 7.7. Gettext-1.0
# id: ch-tools-gettext
# paquete: gettext-1.0.tar.xz

# --- bloque 1 ---
./configure --disable-shared

# --- bloque 2 ---
make

# --- bloque 3 ---
cp -v gettext-tools/src/{msgfmt,msgmerge,xgettext} /usr/bin
