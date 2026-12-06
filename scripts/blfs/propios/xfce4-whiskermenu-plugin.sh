# xfce4-whiskermenu-plugin-2.10.1
# id: xfce4-whiskermenu-plugin
# descarga: https://archive.xfce.org/src/panel-plugins/xfce4-whiskermenu-plugin/2.10/xfce4-whiskermenu-plugin-2.10.1.tar.xz
# md5: b5f947564006ee543177588bdf6563e6
# obligatorias: libxfce4ui-4.20.2, xfce4-panel-4.20.8, Garcon-4.20.0, Exo-4.20.0
# recomendadas: AccountsService-26.27.3
# opcionales: -
# Receta propia: BLFS no trae los plugins del panel de Xfce. Whisker Menu (GPL-2.0) es el menú de aplicaciones de Xfce
# con buscador, favoritos y botones de sesión: en Rhizome hace de menú Inicio. Se compila con meson (comandos sacados de
# su meson_options.txt):
#   -D accountsservice=enabled   el nombre y la foto del usuario en el menú (AccountsService está desde la fase C)
#   -D gtk-layer-shell=disabled  colocar el menú en Wayland; Rhizome usa X11
# Xfce no firma sus archivos ni publica sumas junto a este: el MD5 es el de la copia del 06-12-2026, y su SHA-256
# (8b5a777a...0530) coincide con el del original que usa Debian (xfce4-whiskermenu-plugin_2.10.1-1.dsc).

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release \
            -D accountsservice=enabled        \
            -D gtk-layer-shell=disabled       \
            .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
