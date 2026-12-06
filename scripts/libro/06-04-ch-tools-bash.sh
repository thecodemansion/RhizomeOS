# 6.4. Bash-5.3
# id: ch-tools-bash
# paquete: bash-5.3.tar.gz

# --- bloque 1 ---
./configure --prefix=/usr                      \
            --build=$(sh support/config.guess) \
            --host=$LFS_TGT                    \
            --without-bash-malloc              \
            --docdir=/usr/share/doc/bash-5.3

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install

# --- bloque 4 ---
ln -sv bash $LFS/bin/sh
