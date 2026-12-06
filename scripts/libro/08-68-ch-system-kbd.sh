# 8.68. Kbd-2.10.0
# id: ch-system-kbd
# paquete: kbd-2.10.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
patch -Np1 -i ../kbd-2.10.0-backspace-1.patch

# --- bloque 2 ---
sed -i '/RESIZECONS_PROGS=/s/yes/no/' configure
sed -i 's/resizecons.8 //' docs/man/man8/Makefile.in

# --- bloque 3 ---
./configure --prefix=/usr --disable-vlock

# --- bloque 4 ---
make

# --- bloque 5 --- tests
make check

# --- bloque 6 ---
make install

# --- bloque 7 ---
cp -R -v docs/doc -T /usr/share/doc/kbd-2.10.0
