# Fluent-gtk-theme-2025-04-17
# id: fluent-gtk-theme
# descarga: https://github.com/vinceliuice/Fluent-gtk-theme/archive/2025-04-17/Fluent-gtk-theme-2025-04-17.tar.gz
# md5: 5ef4dc7b8116566d3fb470982cb98376
# obligatorias: sassc-3.6.2, GTK-3.24.52
# recomendadas: -
# opcionales: -
# Receta propia: BLFS no trae temas. Fluent (GPL-3.0, de Vince Liu) imita el diseño «Fluent» de Windows 11 sin usar nada
# de Microsoft: es CSS de GTK escrito desde cero. Trae el tema de GTK 2, 3 y 4, el de xfwm4 (los bordes y botones de
# las ventanas en Xfce) y otros escritorios (GNOME Shell, Cinnamon, Metacity, Plank) que aquí no se usan.
# Lo instala su propio install.sh, que se ha leído entero antes de usarlo (06-12-2026): como root copia a
# /usr/share/themes y no toca nada más. Opciones:
#   --tweaks round           esquinas redondeadas en las ventanas, como Windows 11. Con un retoque, el CSS no viene
#                            hecho: lo genera sassc a partir del código Sass, y por eso sassc va antes
#   --color light dark       la variante clara (la de Rhizome) y la oscura, para quien la prefiera
#   --size standard          el tamaño normal (también hay «compact»)
# Salen Fluent-round-Light y Fluent-round-Dark. El instalador acaba siempre con «Done.» aunque algo falle por el
# camino: despues_de() de blfs-paquete.sh comprueba lo instalado.
# El autor publica sus versiones como etiquetas de GitHub con la fecha, sin firmar: el MD5 es el de la copia del
# 06-12-2026 (SHA-256 bedc51e0...b03cd).

# --- bloque 1 (como root) ---
./install.sh --tweaks round --color light dark --size standard
