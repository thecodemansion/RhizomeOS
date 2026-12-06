# 8.61. Coreutils-9.11
# id: ch-system-coreutils
# paquete: coreutils-9.11.tar.xz
# avisos: TESTS

# --- bloque 1 ---
patch -Np1 -i ../coreutils-9.11-i18n-1.patch

# --- bloque 2 ---
autoreconf -fv
automake -af
FORCE_UNSAFE_CONFIGURE=1 ./configure \
            --prefix=/usr

# --- bloque 3 ---
make

# --- bloque 4 --- tests
make NON_ROOT_USERNAME=tester check-root

# --- bloque 5 ---
groupadd -g 102 dummy -U tester

# --- bloque 6 ---
chown -R tester .

# --- bloque 7 --- tests
su tester -c "PATH=$PATH make -k RUN_EXPENSIVE_TESTS=yes check" \
   < /dev/null

# --- bloque 8 ---
groupdel dummy

# --- bloque 9 ---
make install

# --- bloque 10 ---
mv -v /usr/bin/chroot /usr/sbin
mv -v /usr/share/man/man1/chroot.1 /usr/share/man/man8/chroot.8
sed -i 's/"1"/"8"/' /usr/share/man/man8/chroot.8
