# sound-theme-freedesktop-0.8
# id: sound-theme-freedesktop
# descarga: https://people.freedesktop.org/~mccann/dist/sound-theme-freedesktop-0.8.tar.bz2
# md5: d7387912cfd275282d1ec94483cb2f62
# obligatorias: Intltool-0.51.0
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure --prefix=/usr &&
make

# --- bloque 2 (como root) ---
make install
