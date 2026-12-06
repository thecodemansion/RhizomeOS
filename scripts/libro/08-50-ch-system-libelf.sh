# 8.50. Libelf from Elfutils-0.195
# id: ch-system-libelf
# paquete: elfutils-0.195.tar.bz2
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr        \
            --disable-debuginfod \
            --enable-libdebuginfod=dummy

# --- bloque 2 ---
make -C lib
make -C libelf

# --- bloque 3 --- tests
make -k check

# --- bloque 4 ---
make -C libelf install
install -vm644 config/libelf.pc /usr/lib/pkgconfig
rm /usr/lib/libelf.a
