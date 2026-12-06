# glycin-2.1.5
# id: glycin
# descarga: https://download.gnome.org/sources/glycin/2.1/glycin-2.1.5.tar.xz
# md5: d9224a846ad1ed964d07e1ebb48d4458
# obligatorias: Bubblewrap-0.11.2, Fontconfig-2.18.3, GLib-2.88.3, Little CMS-2.19.1, libseccomp-2.6.1, Rustc-1.97.1
# recomendadas: libheif-1.23.1, libjxl-0.12.0, librsvg-2.62.3, Vala-0.56.19
# opcionales: Gi-DocGen-2026.1, GTK-4.22.4
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/glycin-2.1.5-xorg_prefix-1.patch -

# --- bloque 1 ---
cargo vendor &&
patch -Np1 -i ../glycin-2.1.5-xorg_prefix-1.patch

# --- bloque 2 ---
sed -e "s/get_option('libglycin-gtk4')/(& or get_option('glycin-thumbnailer'))/" \
    -i meson.build

# --- bloque 3 ---
mkdir build &&
cd    build &&

meson setup --prefix=/usr           \
            --buildtype=release     \
            -D libglycin-gtk4=false \
            -D tests=false ..       &&
ninja

# --- bloque 4 ---
sed "/install_dir:.*doc/s|,$| / 'glycin-' + meson.project_version()&|" \
    -i ../libglycin/meson.build &&

meson configure -D capi_docs=true &&
ninja

# --- bloque 5 (como root) ---
ninja install
