# 8.74. Vim-9.2.1025
# id: ch-system-vim
# paquete: vim-9.2.1025.tar.gz
# avisos: TESTS

# --- bloque 1 ---
echo '#define SYS_VIMRC_FILE "/etc/vimrc"' >> src/feature.h

# --- bloque 2 ---
./configure --prefix=/usr

# --- bloque 3 ---
make

# --- bloque 4 ---
chown -R tester .
sed '/test_plugin_glvs/d' -i src/testdir/Make_all.mak

# --- bloque 5 --- tests
su tester -c "TERM=xterm-256color LANG=en_US.UTF-8 make -j1 test" \
   &> vim-test.log

# --- bloque 6 ---
make install

# --- bloque 7 ---
ln -sv vim /usr/bin/vi
for L in  /usr/share/man/{,*/}man1/vim.1; do
    ln -sv vim.1 $(dirname $L)/vi.1
done

# --- bloque 8 ---
ln -sv ../vim/vim92/doc /usr/share/doc/vim-9.2.1025

# --- bloque 9 ---
cat > /etc/vimrc << "EOF"
" Begin /etc/vimrc

" Ensure defaults are set before customizing settings, not after
source $VIMRUNTIME/defaults.vim
let skip_defaults_vim=1

set nocompatible
set backspace=2
set mouse=
syntax on
if (&term == "xterm") || (&term == "putty")
  set background=dark
endif

" End /etc/vimrc
EOF

# --- bloque 10 ---
vim -c ':options'
