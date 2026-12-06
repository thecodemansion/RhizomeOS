# Systemd-261.2
# id: systemd
# descarga: https://github.com/systemd/systemd/archive/v261.2/systemd-261.2.tar.gz
# md5: e3f04ccc83a28ec5e80c5432bb8329f5
# obligatorias: -
# recomendadas: Linux-PAM-1.7.2, Polkit-127
# opcionales: btrfs-progs-7.1, cURL-8.21.0, cryptsetup-2.8.7, Git-2.55.0, iptables-1.8.13, libarchive-3.8.9, libidn2-2.3.8, libpwquality-1.4.5, libseccomp-2.6.1, libxkbcommon-1.13.2, make-ca-1.16.1, p11-kit-0.26.5, qemu-11.1.1, libqrencode-4.1.1, rsync-3.5.0, Sphinx-9.1.0, Valgrind-3.27.1, zsh-5.9.2, docbook-xml-4.5, docbook-xsl-nons-1.79.2, libxslt-1.1.45, lxml-6.1.1

# --- bloque 1 (como root) ---
rm -fv /usr/lib/systemd/system/systemd-update-utmp-runlevel.service

# --- bloque 2 ---
sed -i -e 's/GROUP="render"/GROUP="video"/' \
       -e 's/GROUP="sgx", //' rules.d/50-udev-default.rules.in

# --- bloque 3 ---
mkdir build &&
cd    build &&

meson setup ..                 \
      --prefix=/usr            \
      --buildtype=release      \
      -D default-dnssec=no     \
      -D firstboot=false       \
      -D install-tests=false   \
      -D ldconfig=false        \
      -D man=auto              \
      -D sysusers=false        \
      -D rpmmacrosdir=no       \
      -D homed=disabled        \
      -D mode=release          \
      -D pam=enabled           \
      -D pamconfdir=/etc/pam.d \
      -D dev-kvm-mode=0660     \
      -D nobody-group=nogroup  \
      -D sysupdate=disabled    \
      -D ukify=disabled        \
      -D docdir=/usr/share/doc/systemd-261.2 &&

ninja

# --- bloque 4 (como root) ---
ninja install

# --- bloque 5 (como root) ---
grep 'pam_systemd' /etc/pam.d/system-session ||
cat >> /etc/pam.d/system-session << "EOF"
# Begin Systemd addition

session  required    pam_loginuid.so
session  optional    pam_systemd.so

# End Systemd addition
EOF

cat > /etc/pam.d/systemd-user << "EOF"
# Begin /etc/pam.d/systemd-user

account  required    pam_access.so
account  include     system-account

session  required    pam_env.so
session  required    pam_limits.so
session  required    pam_loginuid.so
session  optional    pam_keyinit.so force revoke
session  optional    pam_systemd.so

auth     required    pam_deny.so
password required    pam_deny.so

# End /etc/pam.d/systemd-user
EOF

# --- bloque 6 (como root) ---
systemctl daemon-reexec

# --- bloque 7 (como root) ---
install -vdm755 /etc/systemd/user-environment-generators &&
cat > /etc/systemd/user-environment-generators/50-profile.sh << "EOF" &&
#!/usr/bin/env -S -i /usr/bin/bash
# SPDX-License-Identifier: MIT

. /etc/profile

# Systemd should have already set a better value for them.
unset XDG_RUNTIME_DIR
for i in $(locale); do
  unset ${i%=*}
done

# Some shell magic that we don't want to expose.
unset SHLVL

# Systemd does not want to pass functions to the environment
for i in $(declare -pF | awk '{print $3}'); do
  unset -f $i
done

python3 << _EOF
import os
for var in os.environ:
  # Simply unsetting them in shell does not work.
  if var in ['LC_CTYPE', '_']:
    continue

  print(var + '=' + os.environ[var])
_EOF
EOF

chmod -v 755 /etc/systemd/user-environment-generators/50-profile.sh

# --- bloque 8 ---
systemctl --user unset-environment \
  $(/etc/systemd/user-environment-generators/50-profile.sh | sed 's/=.*//')
systemctl --user daemon-reload
