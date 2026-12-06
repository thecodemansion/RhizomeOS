# OpenSSH-10.5p1
# id: openssh
# descarga: https://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.5p1.tar.gz
# md5: a95119f402dfa0166c9dd1237239085c
# obligatorias: -
# recomendadas: -
# opcionales: GDB-17.2, Linux-PAM-1.7.2, Shadow-4.20.2, Xorg Applications, Setting up the Xorg Build Environment, MIT Kerberos V5-1.22.2, Net-tools-2.10, Sysstat-12.7.9

# --- bloque 1 (como root) ---
install -v -g sys -m700 -d /var/lib/sshd &&

groupadd -g 50 sshd        &&
useradd  -c 'sshd PrivSep' \
         -d /var/lib/sshd  \
         -g sshd           \
         -s /bin/false     \
         -u 50 sshd

# --- bloque 2 ---
./configure --prefix=/usr                            \
            --sysconfdir=/etc/ssh                    \
            --with-privsep-path=/var/lib/sshd        \
            --with-default-path=/usr/bin             \
            --with-superuser-path=/usr/sbin:/usr/bin \
            --with-pid-dir=/run                      &&
make

# --- bloque 3 (como root) ---
make install &&
install -v -m755    contrib/ssh-copy-id /usr/bin     &&

install -v -m644    contrib/ssh-copy-id.1 \
                    /usr/share/man/man1              &&
install -v -m755 -d /usr/share/doc/openssh-10.5p1    &&
install -v -m644    INSTALL LICENCE OVERVIEW README* \
                    /usr/share/doc/openssh-10.5p1

# --- bloque 4 (como root) ---
echo "PermitRootLogin no" >> /etc/ssh/sshd_config

# --- bloque 5 ---
ssh-keygen &&
ssh-copy-id -i ~/.ssh/id_ed25519.pub REMOTE_USERNAME@REMOTE_HOSTNAME

# --- bloque 6 (como root) ---
echo "PasswordAuthentication no" >> /etc/ssh/sshd_config &&
echo "KbdInteractiveAuthentication no" >> /etc/ssh/sshd_config

# --- bloque 7 (como root) ---
sed 's@d/login@d/sshd@g' /etc/pam.d/login > /etc/pam.d/sshd &&
chmod 644 /etc/pam.d/sshd &&
echo "UsePAM yes" >> /etc/ssh/sshd_config

# --- bloque 8 (como root) ---
make install-sshd
