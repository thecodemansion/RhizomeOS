# 8.31. Gawk-5.4.1
# id: ch-system-gawk
# paquete: gawk-5.4.1.tar.xz
# avisos: TESTS

# --- bloque 1 ---
sed -i 's/extras//' Makefile.in

# --- bloque 2 ---
./configure --prefix=/usr

# --- bloque 3 ---
make

# --- bloque 4 --- tests
chown -R tester .
su tester -c "PATH=$PATH make check"

# --- bloque 5 ---
rm -f /usr/bin/gawk-5.4.1
make install

# --- bloque 6 ---
ln -sv gawk.1 /usr/share/man/man1/awk.1

# --- bloque 7 ---
install -vDm644 doc/{awkforai.txt,*.{eps,pdf,jpg}} -t /usr/share/doc/gawk-5.4.1
