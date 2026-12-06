# 8.12. Readline-8.3
# id: ch-system-readline
# paquete: readline-8.3.tar.gz

# --- bloque 1 ---
sed -i '/MV.*old/d' Makefile.in
sed -i '/{OLDSUFF}/c:' support/shlib-install

# --- bloque 2 ---
sed -i 's/-Wl,-rpath,[^ ]*//' support/shobj-conf

# --- bloque 3 ---
sed -e '270a\
     else\
       chars_avail = 1;'      \
    -e '288i\   result = -1;' \
    -i.orig input.c

# --- bloque 4 ---
./configure --prefix=/usr    \
            --disable-static \
            --with-curses    \
            --docdir=/usr/share/doc/readline-8.3

# --- bloque 5 ---
make SHLIB_LIBS="-lncursesw"

# --- bloque 6 ---
make install

# --- bloque 7 ---
install -v -m644 doc/*.{ps,pdf,html,dvi} /usr/share/doc/readline-8.3
