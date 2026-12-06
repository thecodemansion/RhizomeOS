# 8.67. IPRoute2-7.1.0
# id: ch-system-iproute2
# paquete: iproute2-7.1.0.tar.xz

# --- bloque 1 ---
sed -i /ARPD/d Makefile
rm -fv man/man8/arpd.8

# --- bloque 2 ---
make NETNS_RUN_DIR=/run/netns

# --- bloque 3 ---
make SBINDIR=/usr/sbin install

# --- bloque 4 ---
install -vDm644 COPYING README* -t /usr/share/doc/iproute2-7.1.0
