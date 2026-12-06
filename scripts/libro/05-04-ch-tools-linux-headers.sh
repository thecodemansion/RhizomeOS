# 5.4. Linux-7.1.8 API Headers
# id: ch-tools-linux-headers
# paquete: linux-7.1.8.tar.xz

# --- bloque 1 ---
make mrproper

# --- bloque 2 ---
make headers
find usr/include -type f ! -name '*.h' -delete
cp -rv usr/include $LFS/usr
