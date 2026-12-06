# 8.39. Bash-5.3
# id: ch-system-bash
# paquete: bash-5.3.tar.gz
# avisos: INTERACTIVO TESTS

# --- bloque 1 ---
./configure --prefix=/usr             \
            --without-bash-malloc     \
            --with-installed-readline \
            --docdir=/usr/share/doc/bash-5.3

# --- bloque 2 ---
make

# --- bloque 3 ---
chown -R tester .

# --- bloque 4 --- tests
LC_ALL=C.UTF-8 su -s /usr/bin/expect tester << "EOF"
set timeout -1
spawn make tests
expect eof
lassign [wait] _ _ _ value
exit $value
EOF

# --- bloque 5 ---
make install

# --- bloque 6 ---
exec /usr/bin/bash --login
