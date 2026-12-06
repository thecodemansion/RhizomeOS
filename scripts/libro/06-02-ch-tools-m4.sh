# 6.2. M4-1.4.21
# id: ch-tools-m4
# paquete: m4-1.4.21.tar.xz

# --- bloque 1 ---
cat > $LFS/usr/share/config.site << EOF
ac_cv_func_posix_spawn_file_actions_addchdir=yes
ac_cv_func_posix_spawn_file_actions_addfchdir=yes
EOF

# --- bloque 2 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

# --- bloque 3 ---
make

# --- bloque 4 ---
make DESTDIR=$LFS install
