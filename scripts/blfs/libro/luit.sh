# luit-20250912
# id: luit
# descarga: https://invisible-mirror.net/archives/luit/luit-20250912.tgz
# md5: d03e636d2f919bb21e77aec16a53247d
# obligatorias: Xorg Applications
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
./configure $XORG_CONFIG &&
make

# --- bloque 2 (como root) ---
make install
