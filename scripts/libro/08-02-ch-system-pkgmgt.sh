# 8.2. Package Management
# id: ch-system-pkgmgt

# --- bloque 1 ---
grep -l 'libfoo.*deleted' /proc/*/maps | tr -cd 0-9\\n | xargs -r ps u

# --- bloque 2 ---
./configure --prefix=/usr/pkg/libfoo/1.1
make
make install

# --- bloque 3 ---
./configure --prefix=/usr
make
make DESTDIR=/usr/pkg/libfoo/1.1 install
