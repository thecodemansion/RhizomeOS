# Xorg-Server-21.1.24
# id: xorg-server
# descarga: https://www.x.org/pub/individual/xserver/xorg-server-21.1.24.tar.xz
# md5: 19c2d104a6c9ba85b4896ef75b2d1084
# obligatorias: libxcvt-0.1.3, Pixman-0.46.4, Xorg Fonts, XKeyboardConfig-2.48
# recomendadas: libepoxy-1.5.10, libtirpc-1.3.7, Systemd-261.2, Xorg Libinput Driver-1.5.0
# opcionales: acpid-2.0.34, Doxygen-1.18.0, fop-2.11, libunwind-1.8.3, Nettle-4.0, libgcrypt-1.12.2, XCB Utilities, xmlto-0.0.29, XKeyboardConfig-2.48
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/xorg-server-21.1.24-tearfree_backport-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../xorg-server-21.1.24-tearfree_backport-1.patch

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..              \
      --prefix=$XORG_PREFIX \
      --localstatedir=/var  \
      -D glamor=true        \
      -D xkb_output_dir=/var/lib/xkb &&
ninja

# --- bloque 3 (como root) ---
ninja install &&
mkdir -pv /etc/X11/xorg.conf.d
