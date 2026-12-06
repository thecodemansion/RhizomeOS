# at-spi2-core-2.60.6
# id: at-spi2-core
# descarga: https://download.gnome.org/sources/at-spi2-core/2.60/at-spi2-core-2.60.6.tar.xz
# md5: 1082626c9a82694b7900f8283b20dfac
# obligatorias: dbus-1.16.2, GLib-2.88.3, gsettings-desktop-schemas-50.1, Xorg Libraries
# recomendadas: -
# opcionales: Gi-DocGen-2026.1, Sphinx-9.1.0

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..                  \
      --prefix=/usr             \
      --buildtype=release       \
      -D gtk2_atk_adaptor=false &&
ninja

# --- bloque 2 (como root) ---
ninja install
