# 8.13. Pcre2-10.47
# id: ch-system-pcre2
# paquete: pcre2-10.47.tar.bz2
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr                       \
            --docdir=/usr/share/doc/pcre2-10.47 \
            --enable-unicode                    \
            --enable-jit                        \
            --enable-pcre2-16                   \
            --enable-pcre2-32                   \
            --enable-pcre2grep-libz             \
            --enable-pcre2grep-libbz2           \
            --enable-pcre2test-libreadline      \
            --disable-static

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install
