# GTK-3.24.52
# id: gtk3
# descarga: https://download.gnome.org/sources/gtk/3.24/gtk-3.24.52.tar.xz
# md5: 4dfad1e56bf8ad25dfab58add17e7146
# obligatorias: at-spi2-core-2.60.6, gdk-pixbuf-2.44.7, libepoxy-1.5.10, Pango-1.58.2
# recomendadas: adwaita-icon-theme-50.0, docbook-xsl-nons-1.79.2, hicolor-icon-theme-0.18, ISO Codes-4.20.1, libxkbcommon-1.13.2, libxslt-1.1.45, Wayland-1.26.0, Wayland-Protocols-1.49, GLib-2.88.3
# opcionales: Colord-1.4.8, Cups-2.4.19, Evince-48.4, GTK-Doc-1.36.1, libcloudproviders-0.3.6, PyAtSpi2-2.58.2, sassc-3.6.2, tinysparql-3.11.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D man=true         \
      -D broadway_backend=true &&
ninja

# --- bloque 2 (como root) ---
ninja install

# --- bloque 3 (como root) ---
gtk-query-immodules-3.0 --update-cache

# --- bloque 4 (como root) ---
glib-compile-schemas /usr/share/glib-2.0/schemas

# --- bloque 5 REEMPLAZAR ---
mkdir -vp ~/.config/gtk-3.0
cat > ~/.config/gtk-3.0/settings.ini << "EOF"
[Settings]
gtk-theme-name = Adwaita
gtk-icon-theme-name = oxygen
gtk-font-name = DejaVu Sans 12
gtk-cursor-theme-size = 18
gtk-toolbar-style = GTK_TOOLBAR_BOTH_HORIZ
gtk-xft-antialias = 1
gtk-xft-hinting = 1
gtk-xft-hintstyle = hintslight
gtk-xft-rgba = rgb
gtk-cursor-theme-name = Adwaita
EOF

# --- bloque 6 ---
cat > ~/.config/gtk-3.0/gtk.css << "EOF"
*  {
   -GtkScrollbar-has-backward-stepper: 1;
   -GtkScrollbar-has-forward-stepper: 1;
}
EOF
