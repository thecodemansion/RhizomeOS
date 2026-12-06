# Recetas propias (fuera del libro)

Paquetes que **BLFS 13.1-systemd no trae** y que Rhizome OS necesita. Tienen el mismo formato que los que
`scripts/extraer-blfs.py` saca del libro (`scripts/blfs/libro/`), así que `blfs-paquete.sh` y `lfs-aplicar.sh`
los tratan igual. La diferencia es de dónde salen los comandos: del `INSTALL` y del `configure --help` de cada paquete.

**Cómo se comprueba la descarga, sin un MD5 del libro.** Se baja el paquete con su firma (`.sig`) de la web oficial y
se verifica con la clave GPG del proyecto. El MD5 que va en la receta es el del archivo que pasó esa verificación, y
desde ahí `blfs-paquete.sh` lo comprueba como cualquier otro. Si el proyecto no firma, se baja de su sitio oficial por
HTTPS y, cuando se puede, se compara el SHA-256 con una fuente independiente (el `.dsc` de Debian, que lleva las sumas
del archivo original). Los paquetes que traen su propio instalador (los temas Fluent) se leen enteros antes de usarlos.

| Paquete | Por qué | Firma |
|---|---|---|
| libnftnl 1.3.2, nftables 1.1.7 | BLFS solo trae iptables. nftables es lo que lo sustituye desde hace años (Debian lo usa por defecto desde la 10) y lo que limitará la red de cada agente | Netfilter Core Team, `8C5F 7146 A175 7A65 E242 2A94 D70D 1A66 6ACF 2B21` ([clave](https://www.netfilter.org/files/coreteam-gpg-key-0xD70D1A666ACF2B21.txt)); verificada el 06-12-2026 |
| DejaVu Fonts 2.37 | El libro la recomienda en «TTF and OTF fonts», pero esa página no es un paquete y no da descarga. **Sustituye** a la receta del libro con el mismo id (`dejavu-fonts`): aquí se busca antes que en `libro/` | El proyecto no firma sus versiones. Descarga de su GitHub por HTTPS; el SHA-256 (`fa9ca4d1…e17d7`) coincide con el que publican las distribuciones |
| Selawik 1.01 | La letra del escritorio. Es la sustituta libre (OFL 1.1) que Microsoft publica para Segoe UI, la de Windows, con sus mismas medidas; Segoe UI no se puede redistribuir. La licencia se baja aparte (no viene en el zip) y se instala con las fuentes | Microsoft no firma la descarga. De su GitHub por HTTPS; MD5 de la copia del 06-12-2026 (SHA-256 `3f62c51e…8d423`) |
| Fluent GTK theme 2025-04-17 | El aspecto de Windows 11 (GPL-3.0, escrito desde cero, sin nada de Microsoft): ventanas con esquinas redondeadas, en claro y en oscuro, para GTK y para xfwm4. Lo instala su `install.sh`, leído entero antes de usarlo | El autor publica etiquetas de GitHub con la fecha, sin firmar. MD5 de la copia del 06-12-2026 (SHA-256 `bedc51e0…b03cd`) |
| Fluent icon theme 2026-07-27 | Los iconos y los cursores del mismo estilo (GPL-3.0). Los cursores vienen ya hechos; sus fuentes SVG van en el mismo paquete | Igual que el tema: sin firma. MD5 de la copia del 06-12-2026 (SHA-256 `24a8aca2…b3631`) |
| Whisker Menu 2.10.1 | El menú Inicio: el menú de aplicaciones de Xfce con buscador y favoritos. BLFS no trae los plugins del panel | Xfce no firma ni publica sumas junto al archivo. El SHA-256 (`8b5a777a…0530`) coincide con el del original de Debian (`.dsc` de la 2.10.1-1) |
| Docklike Taskbar 0.5.1 | La barra de tareas de Windows 11: programas anclados y ventanas abiertas en el mismo icono. Con la lista de tareas de Xfce, un programa anclado y su ventana salen como dos iconos | Como Whisker: el SHA-256 (`9d7b355c…095df`) coincide con el del original de Debian (`.dsc` de la 0.5.1-2) |
