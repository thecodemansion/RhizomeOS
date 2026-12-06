# CrackLib-2.10.3
# id: cracklib
# descarga: https://github.com/cracklib/cracklib/releases/download/v2.10.3/cracklib-2.10.3.tar.xz
# md5: e8ea2b86de774fc09fdd0f2829680b19
# obligatorias: -
# recomendadas: -
# opcionales: -
# extra: https://github.com/cracklib/cracklib/releases/download/v2.10.3/cracklib-words-2.10.3.xz f27804022dbf2682a7f7c353317f9a53
# extra: https://www.skullsecurity.org/wiki/Passwords -

# --- bloque 1 ---
./configure --prefix=/usr    \
            --disable-static \
            --with-default-dict=/usr/lib/cracklib/pw_dict &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
xzcat ../cracklib-words-2.10.3.xz \
                       > /usr/share/dict/cracklib-words       &&
ln -v -sf cracklib-words /usr/share/dict/words                &&
echo $(hostname) >>      /usr/share/dict/cracklib-extra-words &&
install -v -m755 -d      /usr/lib/cracklib                    &&

create-cracklib-dict     /usr/share/dict/cracklib-words \
                         /usr/share/dict/cracklib-extra-words

# --- bloque 4 ---
make test

# --- bloque 5 ---
python3 -c 'import cracklib; cracklib.test()'
