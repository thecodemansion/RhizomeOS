# 8.80. Procps-ng-4.0.7
# id: ch-system-procps
# paquete: procps-ng-4.0.7.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr                           \
            --docdir=/usr/share/doc/procps-ng-4.0.7 \
            --disable-static                        \
            --disable-kill                          \
            --enable-watch8bit                      \
            --with-systemd

# --- bloque 2 ---
make

# --- bloque 3 --- tests
chown -R tester .
su tester -c "PATH=$PATH make check"

# --- bloque 4 ---
make install
