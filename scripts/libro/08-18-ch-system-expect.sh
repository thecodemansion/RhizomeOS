# 8.18. Expect-5.45.4
# id: ch-system-expect
# paquete: expect5.45.4.tar.gz
# avisos: TESTS

# --- bloque 1 ---
python3 -c 'from pty import spawn; spawn(["echo", "ok"])'

# --- bloque 2 ---
patch -Np1 -i ../expect-5.45.4-gcc15-1.patch

# --- bloque 3 ---
./configure --prefix=/usr           \
            --with-tcl=/usr/lib     \
            --enable-shared         \
            --disable-rpath         \
            --mandir=/usr/share/man \
            --with-tclinclude=/usr/include

# --- bloque 4 ---
make

# --- bloque 5 --- tests
make test

# --- bloque 6 ---
make install
ln -svf expect5.45.4/libexpect5.45.4.so /usr/lib
