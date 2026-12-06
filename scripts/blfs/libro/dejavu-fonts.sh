# TTF and OTF fonts
# id: dejavu-fonts
# descarga: -
# md5: -
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 (como root) ---
install -v -d -m755 /usr/share/fonts/dejavu &&
install -v -m644 ttf/*.ttf /usr/share/fonts/dejavu &&
fc-cache -v /usr/share/fonts/dejavu
