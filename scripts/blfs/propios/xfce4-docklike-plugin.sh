# xfce4-docklike-plugin-0.5.1
# id: xfce4-docklike-plugin
# descarga: https://archive.xfce.org/src/panel-plugins/xfce4-docklike-plugin/0.5/xfce4-docklike-plugin-0.5.1.tar.xz
# md5: bd2ee9482ea6aeb55f8f3a92576f99ff
# obligatorias: libxfce4ui-4.20.2, xfce4-panel-4.20.8, libxfce4windowing-4.20.7
# recomendadas: -
# opcionales: -
# Receta propia: BLFS no trae los plugins del panel de Xfce. Docklike Taskbar (GPL-3.0) es una barra de tareas como la
# de Windows 11: los programas anclados y las ventanas abiertas van en el mismo icono, con una rayita debajo cuando
# están abiertos. Con la lista de tareas normal de Xfce, un programa anclado (un lanzador) y su ventana abierta salen
# como dos iconos distintos. Se compila con meson (comandos sacados de su meson_options.txt):
#   -D x11=enabled        Rhizome usa X11
#   -D wayland=disabled   necesitaría gtk-layer-shell, que no está
# Xfce no firma sus archivos: el MD5 es el de la copia del 06-12-2026, y su SHA-256 (9d7b355c...095df) coincide con el
# del original que usa Debian (xfce4-docklike-plugin_0.5.1-2.dsc).

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release \
            -D x11=enabled                    \
            -D wayland=disabled               \
            .. &&
ninja

# --- bloque 2 (como root) ---
ninja install
