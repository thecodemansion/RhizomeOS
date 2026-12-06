# 8.30. Shadow-4.20.2
# id: ch-system-shadow
# paquete: shadow-4.20.2.tar.xz
# avisos: INTERACTIVO

# --- bloque 1 ---
find man -name Makefile.in -exec sed -i 's/getspnam\.3 / /' {} \;
find man -name Makefile.in -exec sed -i 's/passwd\.5 / /'   {} \;

# --- bloque 2 ---
sed -e 's:#ENCRYPT_METHOD SHA512:ENCRYPT_METHOD YESCRYPT:' \
    -e 's:/var/spool/mail:/var/mail:'                      \
    -e '/PATH=/{s@/sbin:@@;s@/bin:@@}'                     \
    -i etc/login.defs

# --- bloque 3 ---
touch /usr/bin/passwd
./configure --sysconfdir=/etc   \
            --disable-static    \
            --with-{b,yes}crypt \
            --without-libbsd    \
            --disable-logind    \
            --with-group-name-max-length=32

# --- bloque 4 ---
make

# --- bloque 5 ---
make exec_prefix=/usr install
make -C man install-man

# --- bloque 6 ---
pwconv

# --- bloque 7 ---
grpconv

# --- bloque 8 ---
mkdir -p /etc/default
useradd -D --gid 999

# --- bloque 9 ---
sed -i '/MAIL/s/yes/no/' /etc/default/useradd

# --- bloque 10 ---
touch /etc/sub{u,g}id

# --- bloque 11 ---
passwd root
