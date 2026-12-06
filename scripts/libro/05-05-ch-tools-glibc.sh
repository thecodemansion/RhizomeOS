# 5.5. Glibc-2.44
# id: ch-tools-glibc
# paquete: glibc-2.44.tar.xz

# --- bloque 1 ---
case $(uname -m) in
    i?86)   ln -sfv ld-linux.so.2 $LFS/lib/ld-lsb.so.3
    ;;
    x86_64) ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64
            ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64/ld-lsb-x86-64.so.3
    ;;
esac

# --- bloque 2 ---
patch -Np1 -i ../glibc-fhs-1.patch

# --- bloque 3 ---
patch -Np1 -i ../glibc-2.44-upstream_fixes-1.patch

# --- bloque 4 ---
mkdir -v build
cd       build

# --- bloque 5 ---
echo "rootsbindir=/usr/sbin" > configparms

# --- bloque 6 ---
../configure                             \
      --prefix=/usr                      \
      --host=$LFS_TGT                    \
      --build=$(../scripts/config.guess) \
      --disable-nscd                     \
      libc_cv_slibdir=/usr/lib           \
      --enable-kernel=5.10

# --- bloque 7 ---
make

# --- bloque 8 ---
make DESTDIR=$LFS install

# --- bloque 9 ---
sed '/RTLDLIST=/s@/usr@@g' -i $LFS/usr/bin/ldd

# --- bloque 10 ---
echo 'int main(){}' | $LFS_TGT-gcc -x c - -v -Wl,--verbose &> dummy.log
$LFS_TGT-readelf -l a.out | grep ': /lib'

# --- bloque 11 ---
grep -E -o "$LFS/lib.*/S?crt[1in].*succeeded" dummy.log

# --- bloque 12 ---
grep -B3 "^ $LFS/usr/include" dummy.log

# --- bloque 13 ---
grep 'SEARCH.*/usr/lib' dummy.log |sed 's|; |\n|g'

# --- bloque 14 ---
grep "/lib.*/libc.so.6 " dummy.log

# --- bloque 15 ---
grep found dummy.log

# --- bloque 16 ---
rm -v a.out dummy.log
