# 8.54. Python-3.14.7
# id: ch-system-Python
# paquete: Python-3.14.7.tar.xz
# avisos: TESTS

# --- bloque 1 ---
patch -Np1 -i ../Python-3.14.7-openssl_4-1.patch

# --- bloque 2 ---
./configure --prefix=/usr          \
            --enable-shared        \
            --with-system-expat    \
            --enable-optimizations \
            --without-static-libpython

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make test TESTOPTS="--timeout 120"

# --- bloque 5 ---
make install

# --- bloque 6 ---
cat > /etc/pip.conf << EOF
[global]
root-user-action = ignore
disable-pip-version-check = true
EOF

# --- bloque 7 ---
install -v -dm755 /usr/share/doc/python-3.14.7/html

tar --strip-components=1  \
    --no-same-owner       \
    --no-same-permissions \
    -C /usr/share/doc/python-3.14.7/html \
    -xvf ../python-3.14.7-docs-html.tar.bz2
