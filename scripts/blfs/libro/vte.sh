# VTE-0.84.1
# id: vte
# descarga: https://gitlab.gnome.org/GNOME/vte/-/archive/0.84.1/vte-0.84.1.tar.gz
# md5: 9733f0218f72051999e42725fe5fbaa8
# obligatorias: libxml2-2.15.3
# recomendadas: fast_float-8.2.10, fmt-12.2.0, icu-78.3, GnuTLS-3.8.13, GLib-2.88.3, GTK-3.24.52, GTK-4.22.4, simdutf-9.0.0, Vala-0.56.19
# opcionales: Gi-DocGen-2026.1, Git-2.55.0, make-ca-1.16.1

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr --buildtype=release .. &&
ninja

# --- bloque 2 ---
sed -e "/docdir =/s@\$@/ 'vte-0.84.1'@" \
    -i ../doc/reference/meson.build     &&
meson configure -D docs=true            &&
ninja

# --- bloque 3 (como root) ---
ninja install &&
rm -v /etc/profile.d/vte.*
