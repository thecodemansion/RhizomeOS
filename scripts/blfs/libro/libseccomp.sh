# libseccomp-2.6.1
# id: libseccomp
# descarga: https://github.com/seccomp/libseccomp/releases/download/v2.6.1/libseccomp-2.6.1.tar.gz
# md5: 33a3a5d4c526a739515ff4dc53cdc192
# obligatorias: -
# recomendadas: -
# opcionales: Which-2.25 and Alternatives, Valgrind-3.27.1, Cython-3.2.9

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
