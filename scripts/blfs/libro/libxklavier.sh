# libxklavier-5.4
# id: libxklavier
# descarga: https://people.freedesktop.org/~svu/libxklavier-5.4.tar.bz2
# md5: 13af74dcb6011ecedf1e3ed122bd31fa
# obligatorias: GLib-2.88.3, ISO Codes-4.20.1, libxml2-2.15.3, Xorg Libraries
# recomendadas: -
# opcionales: GTK-Doc-1.36.1, Vala-0.56.19

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
