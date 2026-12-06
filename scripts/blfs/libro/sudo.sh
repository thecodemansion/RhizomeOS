# Sudo-1.9.17p2
# id: sudo
# descarga: https://www.sudo.ws/dist/sudo-1.9.17p2.tar.gz
# md5: dcbf46f739ae06b076e1a11cbb271a10
# obligatorias: -
# recomendadas: -
# opcionales: Linux-PAM-1.7.2, MIT Kerberos V5-1.22.2, OpenLDAP-2.7.0, Chapter 21. Mail Server Software

# --- bloque 1 ---
sed -e 's/\([->.a-zA-Z_]*\)->length/ASN1_STRING_length(\1)/' \
    -i lib/iolog/hostcheck.c

# --- bloque 2 ---
./configure --prefix=/usr         \
            --libexecdir=/usr/lib \
            --with-secure-path    \
            --with-env-editor     \
            --docdir=/usr/share/doc/sudo-1.9.17p2 \
            --with-passprompt="[sudo] password for %p: " &&
make

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
cat > /etc/sudoers.d/00-sudo << "EOF"
Defaults secure_path="/usr/sbin:/usr/bin"
%wheel ALL=(ALL) ALL
EOF

# --- bloque 5 (como root) ---
cat > /etc/pam.d/sudo << "EOF"
# Begin /etc/pam.d/sudo

# include the default auth settings
auth      include     system-auth

# include the default account settings
account   include     system-account

# Set default environment variables for the service user
session   required    pam_env.so

# include system session defaults
session   include     system-session

# End /etc/pam.d/sudo
EOF
chmod 644 /etc/pam.d/sudo
