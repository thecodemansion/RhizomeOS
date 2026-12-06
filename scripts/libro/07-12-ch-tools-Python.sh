# 7.12. Python-3.14.7
# id: ch-tools-Python
# paquete: Python-3.14.7.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr       \
            --enable-shared     \
            --without-ensurepip \
            --without-static-libpython

# --- bloque 2 ---
make

# --- bloque 3 ---
make install
