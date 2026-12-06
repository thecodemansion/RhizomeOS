# 8.3. Man-pages-6.18
# id: ch-system-man-pages
# paquete: man-pages-6.18.tar.xz

# --- bloque 1 ---
rm -v man3/crypt*

# --- bloque 2 ---
make -R GIT=false prefix=/usr install
