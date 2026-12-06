# 7.14. Util-linux-2.42.2
# id: ch-tools-util-linux
# paquete: util-linux-2.42.2.tar.xz

# --- bloque 1 ---
mkdir -pv /var/lib/hwclock

# --- bloque 2 ---
./configure --libdir=/usr/lib     \
            --runstatedir=/run    \
            --disable-chfn-chsh   \
            --disable-login       \
            --disable-nologin     \
            --disable-su          \
            --disable-setpriv     \
            --disable-runuser     \
            --disable-pylibmount  \
            --disable-static      \
            --disable-liblastlog2 \
            --without-python      \
            ADJTIME_PATH=/var/lib/hwclock/adjtime \
            --docdir=/usr/share/doc/util-linux-2.42.2

# --- bloque 3 ---
make

# --- bloque 4 ---
make install
