# 8.7. Bzip2-1.0.8
# id: ch-system-bzip2
# paquete: bzip2-1.0.8.tar.gz

# --- bloque 1 ---
patch -Np1 -i ../bzip2-1.0.8-install_docs-1.patch

# --- bloque 2 ---
sed -i 's@\(ln -s -f \)$(PREFIX)/bin/@\1@' Makefile

# --- bloque 3 ---
sed -i "s@(PREFIX)/man@(PREFIX)/share/man@g" Makefile

# --- bloque 4 ---
make -f Makefile-libbz2_so
make clean

# --- bloque 5 ---
make

# --- bloque 6 ---
make PREFIX=/usr install

# --- bloque 7 ---
cp -av libbz2.so.* /usr/lib
ln -sfv libbz2.so.1.0.8 /usr/lib/libbz2.so

# --- bloque 8 ---
ln -sfv libbz2.so.1.0.8 /usr/lib/libbz2.so.1

# --- bloque 9 ---
cp -v bzip2-shared /usr/bin/bzip2
for i in /usr/bin/{bzcat,bunzip2}; do
  ln -sfv bzip2 $i
done

# --- bloque 10 ---
rm -fv /usr/lib/libbz2.a
