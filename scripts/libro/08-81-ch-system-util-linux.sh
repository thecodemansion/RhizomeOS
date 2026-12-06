# 8.81. Util-linux-2.42.2
# id: ch-system-util-linux
# paquete: util-linux-2.42.2.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --bindir=/usr/bin     \
            --libdir=/usr/lib     \
            --runstatedir=/run    \
            --sbindir=/usr/sbin   \
            --disable-chfn-chsh   \
            --disable-login       \
            --disable-nologin     \
            --disable-su          \
            --disable-setpriv     \
            --disable-runuser     \
            --disable-pylibmount  \
            --disable-liblastlog2 \
            --disable-static      \
            --without-python      \
            ADJTIME_PATH=/var/lib/hwclock/adjtime \
            --docdir=/usr/share/doc/util-linux-2.42.2

# --- bloque 2 ---
make

# --- bloque 3 --- tests
bash tests/run.sh --srcdir=$PWD --builddir=$PWD

# --- bloque 4 --- tests
touch /etc/fstab
chown -R tester .
su tester -c "make -k check"

# --- bloque 5 ---
make install
