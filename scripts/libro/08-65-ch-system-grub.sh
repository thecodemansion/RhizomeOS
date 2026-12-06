# 8.65. GRUB-2.14
# id: ch-system-grub
# paquete: grub-2.14.tar.xz

# --- bloque 1 ---
unset {C,CPP,CXX,LD}FLAGS

# --- bloque 2 ---
sed 's/--image-base/--nonexist-linker-option/' -i configure

# --- bloque 3 ---
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --disable-efiemu  \
            --disable-werror

# --- bloque 4 ---
make

# --- bloque 5 ---
make install

# --- bloque 6 ---
make clean

# --- bloque 7 ---
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --target=x86_64     \
            --with-platform=efi \
            --disable-efiemu    \
            --disable-werror

# --- bloque 8 ---
make

# --- bloque 9 ---
make install

# --- bloque 10 ---
make clean

# --- bloque 11 ---
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --target=i386       \
            --with-platform=efi \
            --disable-efiemu    \
            --disable-werror

# --- bloque 12 ---
make

# --- bloque 13 ---
make install
