# 8.44. Inetutils-2.8
# id: ch-system-inetutils
# paquete: inetutils-2.8.tar.gz
# avisos: TESTS

# --- bloque 1 ---
sed -i 's/def HAVE_TERMCAP_TGETENT/ 1/' telnet/telnet.c

# --- bloque 2 ---
./configure --prefix=/usr        \
            --bindir=/usr/bin    \
            --localstatedir=/var \
            --disable-logger     \
            --disable-whois      \
            --disable-rcp        \
            --disable-rexec      \
            --disable-rlogin     \
            --disable-rsh        \
            --disable-servers

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make check

# --- bloque 5 ---
make install

# --- bloque 6 ---
mv -v /usr/{,s}bin/ifconfig
