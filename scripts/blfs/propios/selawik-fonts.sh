# Selawik-1.01
# id: selawik-fonts
# descarga: https://github.com/microsoft/Selawik/releases/download/1.01/Selawik_Release.zip
# md5: dc596dc54a46b7779991d7a6c19cc705
# obligatorias: Fontconfig-2.18.3
# recomendadas: -
# opcionales: -
# extra: https://raw.githubusercontent.com/microsoft/Selawik/1.01/LICENSE.txt 3d23e25323eae1216fb4280546c19386
# Receta propia: BLFS no trae esta fuente. Selawik es la letra libre (SIL Open Font License 1.1) que Microsoft
# publica como sustituta de Segoe UI, la de Windows: tiene sus mismas medidas, así que el texto ocupa lo mismo y la
# interfaz se parece. Segoe UI no se puede redistribuir; Selawik sí. El zip trae los cinco grosores (Light, Semilight,
# Regular, Semibold y Bold) en TTF, más copias para la web (eot, svg, woff) que aquí no hacen falta. La licencia no
# viene en el zip: se baja del repositorio, en la misma versión (1.01), y se guarda con las fuentes, como pide la OFL.
# Microsoft no firma la descarga: el MD5 es el de la copia del 06-12-2026, bajada por HTTPS de su GitHub
# (SHA-256 3f62c51e...8d423).

# --- bloque 1 (como root) ---
install -v -d -m755 /usr/share/fonts/selawik &&
install -v -m644 selawk*.ttf /usr/share/fonts/selawik &&
install -v -D -m644 ../LICENSE.txt /usr/share/doc/selawik-1.01/LICENSE.txt &&
fc-cache -v /usr/share/fonts/selawik
