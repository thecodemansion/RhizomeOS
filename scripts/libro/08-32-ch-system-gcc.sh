# 8.32. GCC-16.2.0
# id: ch-system-gcc
# paquete: gcc-16.2.0.tar.xz
# avisos: TESTS

# --- bloque 1 ---
case $(uname -m) in
  x86_64)
    sed -e '/m64=/s/lib64/lib/' \
        -i.orig gcc/config/i386/t-linux64
  ;;
esac

# --- bloque 2 ---
mkdir -v build
cd       build

# --- bloque 3 ---
../configure --prefix=/usr            \
             LD=ld                    \
             --enable-languages=c,c++ \
             --enable-default-pie     \
             --enable-default-ssp     \
             --enable-host-pie        \
             --enable-targets=all     \
             --disable-multilib       \
             --disable-bootstrap      \
             --disable-fixincludes    \
             --with-system-zlib

# --- bloque 4 ---
make

# --- bloque 5 ---
ulimit -s -H unlimited

# --- bloque 6 --- tests
chown -R tester .
su tester -c "PATH=$PATH make -k check"

# --- bloque 7 --- tests
../contrib/test_summary -t

# --- bloque 8 ---
make install

# --- bloque 9 ---
chown -v -R root:root $(gcc -print-file-name=include){,-fixed}

# --- bloque 10 ---
ln -svr /usr/bin/cpp /usr/lib

# --- bloque 11 ---
ln -sv gcc.1 /usr/share/man/man1/cc.1

# --- bloque 12 ---
ln -sfvr $(gcc -print-prog-name=liblto_plugin.so) /usr/lib/bfd-plugins/

# --- bloque 13 ---
echo 'int main(){}' | cc -x c - -v -Wl,--verbose &> dummy.log
readelf -l a.out | grep ': /lib'

# --- bloque 14 ---
grep -E -o '/usr/lib.*/S?crt[1in].*succeeded' dummy.log

# --- bloque 15 ---
grep -B4 '^ /usr/include' dummy.log

# --- bloque 16 ---
grep 'SEARCH.*/usr/lib' dummy.log |sed 's|; |\n|g'

# --- bloque 17 ---
grep "/lib.*/libc.so.6 " dummy.log

# --- bloque 18 ---
grep found dummy.log

# --- bloque 19 ---
rm -v a.out dummy.log

# --- bloque 20 ---
mkdir -pv /usr/share/gdb/auto-load/usr/lib
mv -v /usr/lib/*gdb.py /usr/share/gdb/auto-load/usr/lib
