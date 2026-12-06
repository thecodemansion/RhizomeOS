# 6.6. Diffutils-3.12
# id: ch-tools-diffutils
# paquete: diffutils-3.12.tar.xz

# --- bloque 1 ---
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            gl_cv_func_strcasecmp_works=yes \
            --build=$(./build-aux/config.guess)

# --- bloque 2 ---
make

# --- bloque 3 ---
make DESTDIR=$LFS install
