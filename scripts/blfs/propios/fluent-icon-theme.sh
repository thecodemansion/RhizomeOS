# Fluent-icon-theme-2026-07-27
# id: fluent-icon-theme
# descarga: https://github.com/vinceliuice/Fluent-icon-theme/archive/2026-07-27/Fluent-icon-theme-2026-07-27.tar.gz
# md5: 517d77aac6df4305278219f2af5e27ed
# obligatorias: GTK-3.24.52
# recomendadas: -
# opcionales: -
# Receta propia: los iconos y los cursores que acompañan al tema Fluent (GPL-3.0, mismo autor). Iconos de estilo
# Windows 11 dibujados desde cero; no son los de Microsoft.
# Los dos instaladores se han leído enteros antes de usarlos (06-12-2026). Como root:
#   install.sh           copia a /usr/share/icons tres temas: Fluent, Fluent-light (iconos de la barra en gris
#                        oscuro, para paneles claros: el de Rhizome) y Fluent-dark. Lo que comparten va una sola
#                        vez en carpetas ocultas (.Fluent-base...) y los temas apuntan ahí con enlaces simbólicos.
#                        Sin argumentos instala el color estándar (azul); va con «set -euo pipefail», así que si
#                        algo falla, falla
#   cursors/install.sh   copia los cursores ya hechos (dist y dist-dark) como Fluent-cursors (negros) y
#                        Fluent-dark-cursors (blancos). Hay que ejecutarlo desde su carpeta. Las fuentes SVG de los
#                        cursores van en el mismo paquete (cursors/src), como pide la GPL
# El autor no firma: el MD5 es el de la copia del 06-12-2026 (SHA-256 24a8aca2...b3631).

# --- bloque 1 (como root) ---
./install.sh

# --- bloque 2 (como root) ---
pushd cursors &&
./install.sh  &&
popd
