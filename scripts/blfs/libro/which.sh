# Which-2.25 and Alternatives
# id: which
# descarga: https://ftpmirror.gnu.org/which/which-2.25.tar.gz
# md5: 60140cb2637634e4f4e68c2e98c6a07b
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install

# --- bloque 3 (como root) ---
cat > /usr/bin/which << "EOF"
#!/bin/bash
type -pa "$@" | head -n 1 ; exit ${PIPESTATUS[0]}
EOF
chmod -v 755 /usr/bin/which
chown -v root:root /usr/bin/which
