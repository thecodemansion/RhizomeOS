# lightdm-1.33.1
# id: lightdm
# descarga: https://github.com/ubuntu/lightdm/archive/1.33.1/lightdm-1.33.1.tar.gz
# md5: 1e228e940a9e97a59a4e67b07836ad17
# obligatorias: Exo-4.20.0, libgcrypt-1.12.2, Intltool-0.51.0, itstool-2.0.7, Linux-PAM-1.7.2, Xorg-Server-21.1.24
# recomendadas: GLib-2.88.3, libxklavier-5.4, Vala-0.56.19
# opcionales: AccountsService-26.27.3, at-spi2-core-2.60.6, GTK-Doc-1.36.1

# --- bloque 1 (como root) ---
groupadd -g 65 lightdm       &&
useradd  -c "Lightdm Daemon" \
         -d /var/lib/lightdm \
         -u 65 -g lightdm    \
         -s /bin/false lightdm

# --- bloque 2 ---
sed -i '/YELP_HELP/d' configure.ac help/Makefile.am    &&

autoreconf -fiv                                        &&

./configure --prefix=/usr                 \
            --libexecdir=/usr/lib/lightdm \
            --localstatedir=/var          \
            --sbindir=/usr/bin            \
            --sysconfdir=/etc             \
            --disable-static              \
            --disable-tests               \
            --with-greeter-user=lightdm   \
            --with-greeter-session=lightdm-gtk-greeter &&
make

# --- bloque 3 (como root) ---
make install                                                  &&

cp tests/src/lightdm-session /usr/bin                         &&
sed -i '1 s/sh/bash --login/' /usr/bin/lightdm-session        &&
rm -rf /etc/init                                              &&
install -v -dm755 -o lightdm -g lightdm /var/lib/lightdm      &&
install -v -dm755 -o lightdm -g lightdm /var/lib/lightdm-data &&
install -v -dm755 -o lightdm -g lightdm /var/cache/lightdm    &&
install -v -dm770 -o lightdm -g lightdm /var/log/lightdm

# --- bloque 4 ---
tar -xf ../lightdm-gtk-greeter-2.0.9.tar.gz &&
cd lightdm-gtk-greeter-2.0.9                &&

./configure --prefix=/usr                 \
            --libexecdir=/usr/lib/lightdm \
            --sbindir=/usr/bin            \
            --sysconfdir=/etc             \
            --with-libxklavier            \
            --enable-kill-on-sigterm      \
            --disable-libido              \
            --disable-libindicator        \
            --disable-static              \
            --disable-maintainer-mode     &&
make

# --- bloque 5 (como root) ---
make install &&
mv -v /usr/share/doc/lightdm-gtk-greeter{,-2.0.9}

# --- bloque 6 ---
ln -sf /opt/xorg/bin/Xorg /usr/bin/X

# --- bloque 7 (como root) ---
make install-lightdm
