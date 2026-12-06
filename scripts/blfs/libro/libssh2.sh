# libssh2-1.11.1
# id: libssh2
# descarga: https://www.libssh2.org/download/libssh2-1.11.1.tar.gz
# md5: 38857d10b5c5deb198d6989dacace2e6
# obligatorias: -
# recomendadas: -
# opcionales: CMake-4.4.2, libgcrypt-1.12.2, OpenSSH-10.5p1
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/libssh2-1.11.1-security_fixes-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../libssh2-1.11.1-security_fixes-1.patch

# --- bloque 2 ---
./configure --prefix=/usr          \
            --disable-docker-tests \
            --disable-static       &&
make

# --- bloque 3 (como root) ---
make install
