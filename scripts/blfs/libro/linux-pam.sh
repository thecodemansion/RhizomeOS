# Linux-PAM-1.7.2
# id: linux-pam
# descarga: https://github.com/linux-pam/linux-pam/releases/download/v1.7.2/Linux-PAM-1.7.2.tar.xz
# md5: 934c26eca3fada956356a30489e86291
# obligatorias: Shadow-4.20.2, Systemd-261.2
# recomendadas: libpwquality-1.4.5
# opcionales: libnsl-2.0.1, libtirpc-1.3.7, rpcsvc-proto-1.4.4, docbook-xml-5.0, docbook-xsl-ns-1.79.2, fop-2.11, libxslt-1.1.45, Lynx-2.9.3
# extra: https://anduin.linuxfromscratch.org/BLFS/Linux-PAM/Linux-PAM-1.7.2-docs.tar.xz 8b0c69931e4805ee5c297192c46d0e28

# --- bloque 1 ---
sed -e "s/'elinks'/'lynx'/"                       \
    -e "s/'-no-numbering', '-no-references'/      \
          '-force-html', '-nonumbers', '-stdin'/" \
    -i meson.build

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..        \
  --prefix=/usr       \
  --buildtype=release \
  -D docdir=/usr/share/doc/Linux-PAM-1.7.2 &&

ninja

# --- bloque 3 (como root) ---
install -v -m755 -d /etc/pam.d &&

cat > /etc/pam.d/other << "EOF"
auth     required       pam_deny.so
account  required       pam_deny.so
password required       pam_deny.so
session  required       pam_deny.so
EOF

# --- bloque 4 (como root) ---
rm -fv /etc/pam.d/other

# --- bloque 5 (como root) ---
ninja install &&
chmod -v 4755 /usr/sbin/unix_chkpwd

# --- bloque 6 (como root) ---
tar -C / -xvf ../../Linux-PAM-1.7.2-docs.tar.xz

# --- bloque 7 (como root) ---
install -vdm755 /etc/pam.d &&
cat > /etc/pam.d/system-account << "EOF" &&
# Begin /etc/pam.d/system-account

account   required    pam_unix.so

# End /etc/pam.d/system-account
EOF

cat > /etc/pam.d/system-auth << "EOF" &&
# Begin /etc/pam.d/system-auth

auth      required    pam_unix.so

# End /etc/pam.d/system-auth
EOF

cat > /etc/pam.d/system-session << "EOF" &&
# Begin /etc/pam.d/system-session

session   required    pam_unix.so

# End /etc/pam.d/system-session
EOF

cat > /etc/pam.d/system-password << "EOF"
# Begin /etc/pam.d/system-password

# use yescrypt hash for encryption, use shadow, and try to use any
# previously defined authentication token (chosen password) set by any
# prior module.
password  required    pam_unix.so       yescrypt shadow try_first_pass

# End /etc/pam.d/system-password
EOF

# --- bloque 8 (como root) ---
cat > /etc/pam.d/other << "EOF"
# Begin /etc/pam.d/other

auth        required        pam_warn.so
auth        required        pam_deny.so
account     required        pam_warn.so
account     required        pam_deny.so
password    required        pam_warn.so
password    required        pam_deny.so
session     required        pam_warn.so
session     required        pam_deny.so

# End /etc/pam.d/other
EOF
