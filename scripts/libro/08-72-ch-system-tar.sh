# 8.72. Tar-1.35
# id: ch-system-tar
# paquete: tar-1.35.tar.xz
# avisos: TESTS

# --- bloque 1 ---
patch -Np1 -i ../tar-1.35-acl_fix-1.patch

# --- bloque 2 ---
FORCE_UNSAFE_CONFIGURE=1  \
./configure --prefix=/usr

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make check

# --- bloque 5 ---
make install
make -C doc install-html docdir=/usr/share/doc/tar-1.35
