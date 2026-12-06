# DejaVu Fonts-2.37
# id: dejavu-fonts
# descarga: https://github.com/dejavu-fonts/dejavu-fonts/releases/download/version_2_37/dejavu-fonts-ttf-2.37.tar.bz2
# md5: d0efec10b9f110a32e9b8f796e21782c
# obligatorias: Fontconfig-2.18.3
# recomendadas: -
# opcionales: -
# Receta propia que sustituye a la del libro. La página «TTF and OTF fonts» de BLFS no es un paquete: explica
# cómo instalar cualquier fuente y recomienda DejaVu, pero no da descarga. Aquí va la descarga (el proyecto no
# firma sus versiones: el MD5 es el de la copia del 06-12-2026, y su SHA-256, fa9ca4d1...e17d7, coincide con
# el que publican las distribuciones) y el bloque del libro, tal cual.
# DejaVu cubre latín, griego, cirílico, árabe, hebreo y muchos símbolos: es la fuente «Monospace» que pide xterm
# y la que fontconfig usa cuando una fuente no tiene una letra.

# --- bloque 1 (como root) ---
install -v -d -m755 /usr/share/fonts/dejavu &&
install -v -m644 ttf/*.ttf /usr/share/fonts/dejavu &&
fc-cache -v /usr/share/fonts/dejavu
