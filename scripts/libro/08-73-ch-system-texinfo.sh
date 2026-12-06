# 8.73. Texinfo-7.3
# id: ch-system-texinfo
# paquete: texinfo-7.3.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make check

# --- bloque 4 ---
make install

# --- bloque 5 ---
make TEXMF=/usr/share/texmf install-tex

# --- bloque 6 ---
pushd /usr/share/info
  rm -v dir
  for f in *
    do install-info $f dir 2>/dev/null
  done
popd
