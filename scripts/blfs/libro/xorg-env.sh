# Setting up the Xorg Build Environment
# id: xorg-env
# descarga: -
# md5: -
# obligatorias: The Bash Shell Startup Files
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
export XORG_PREFIX="<PREFIX>"

# --- bloque 2 ---
export XORG_CONFIG="--prefix=$XORG_PREFIX --sysconfdir=/etc \
    --localstatedir=/var --disable-static"

# --- bloque 3 ---
set -o shwordsplit

# --- bloque 4 (como root) ---
cat > /etc/profile.d/xorg.sh << EOF
XORG_PREFIX="$XORG_PREFIX"
XORG_CONFIG="--prefix=\$XORG_PREFIX --sysconfdir=/etc --localstatedir=/var --disable-static"
export XORG_PREFIX XORG_CONFIG
EOF
chmod 644 /etc/profile.d/xorg.sh

# --- bloque 5 (como root) ---
cat > /etc/sudoers.d/xorg << EOF
Defaults env_keep += XORG_PREFIX
Defaults env_keep += XORG_CONFIG
EOF

# --- bloque 6 ---
cat >> /etc/profile.d/xorg.sh << "EOF"

pathappend $XORG_PREFIX/bin             PATH
pathappend $XORG_PREFIX/lib/pkgconfig   PKG_CONFIG_PATH
pathappend $XORG_PREFIX/share/pkgconfig PKG_CONFIG_PATH

pathappend $XORG_PREFIX/lib             LIBRARY_PATH
pathappend $XORG_PREFIX/include         C_INCLUDE_PATH
pathappend $XORG_PREFIX/include         CPLUS_INCLUDE_PATH

ACLOCAL="aclocal -I $XORG_PREFIX/share/aclocal"

export PATH PKG_CONFIG_PATH ACLOCAL LIBRARY_PATH C_INCLUDE_PATH CPLUS_INCLUDE_PATH
EOF

# --- bloque 7 ---
source /etc/profile.d/xorg.sh

# --- bloque 8 ---
echo "$XORG_PREFIX/lib" >> /etc/ld.so.conf

# --- bloque 9 ---
sed -e "s@X11R6/man@X11R6/share/man@g" \
    -e "s@/usr/X11R6@$XORG_PREFIX@g"   \
    -i /etc/man_db.conf

# --- bloque 10 ---
ln -svf $XORG_PREFIX/share/X11 /usr/share/X11

# --- bloque 11 ---
ln -svf $XORG_PREFIX /usr/X11R6
