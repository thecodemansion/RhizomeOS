# enchant-2.8.19
# id: enchant
# descarga: https://github.com/rrthomas/enchant/releases/download/v2.8.19/enchant-2.8.19.tar.gz
# md5: b06fe4ea79687202ec58ce58bd4f5867
# obligatorias: Aspell-0.60.8.2, GLib-2.88.3, Vala-0.56.19
# recomendadas: -
# opcionales: dbus-glib-0.114, Doxygen-1.18.0

# --- bloque 1 ---
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --disable-static  \
            --docdir=/usr/share/doc/enchant-2.8.19 &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 ---
cat > /tmp/test-enchant.txt << "EOF"
Tel me more abot linux
Ther ar so many commads
EOF

enchant-2 -d en_GB -l /tmp/test-enchant.txt &&
enchant-2 -d en_GB -a /tmp/test-enchant.txt
