# Rhizome OS

*Read in English: [README.md](README.md)*

Un sistema operativo de código abierto pensado para agentes de IA, no para personas que teclean comandos.
Los agentes hacen el trabajo y las personas supervisan.

Rhizome OS se basa en [Debian](https://www.debian.org/) 13 «trixie», como Kali. Todo lo que hay empaquetado para Debian
funciona en él, y Rhizome añade sus propios paquetes desde su propio repositorio apt.

> **Estado: muy temprano.** El siguiente paso es la imagen base de Debian. De momento, este repositorio tiene una
> construcción experimental del sistema base desde el código fuente, con [Linux From Scratch](https://www.linuxfromscratch.org/)
> 13.1 (systemd). La capa de agentes que se describe abajo todavía no existe: es el plan.

## La idea

Los sistemas operativos están hechos para que una persona se siente y teclee. Los agentes de IA los usan igual:
- escriben en una shell;
- tienen todos los permisos o ninguno;
- nada de lo que hacen se puede deshacer;
- las claves de las APIs están en variables de entorno.

Rhizome OS empieza por el otro lado:

- **Encargas, no tecleas.** «Cada lunes pasa al CRM las facturas de proveedores que lleguen al correo» se convierte en
  un agente que vive en el sistema.
- **Todo se puede deshacer.** Cada tarea va sobre una copia instantánea del sistema de archivos. Si sale mal, vuelve atrás con un clic, o solo.
- **Permisos por agente**, como las apps del móvil. Lo peligroso se lo pregunta antes a una persona.
- **Un cerebro local.** Un modelo que corre en la propia máquina (Gemma 4 12B en Ollama, afinado para el SO), para que el sistema
  funcione sin internet y sin pagar. Los modelos de la nube son opcionales.
- **Presupuesto y auditoría.** Cada agente tiene un límite de gasto, y cada acción queda registrada.

## Arquitectura prevista

| Capa | Qué hace |
|---|---|
| 0. Base | Debian 13: el kernel Linux con cgroups v2, namespaces, seccomp, Landlock y eBPF, sobre btrfs |
| 1. Herramientas | Herramientas tipadas para agentes (MCP, JSON Schema). La shell se queda |
| 2. Agentes | Identidad, capacidades, sandbox y presupuesto de cada agente |
| 3. Deshacer | Copias instantáneas antes de cada tarea y registro de auditoría |
| 4. Modelos | Los modelos como recurso del sistema: el modelo local y una pasarela hacia Anthropic, OpenAI, Gemini, Groq, Ollama y cualquier endpoint compatible con OpenAI. Las claves se quedan en la pasarela; los agentes nunca las ven |
| 5. Personas | Un escritorio de supervisión con aspecto de Windows 11 (Xfce con temas libres de estilo Fluent): aprobaciones, actividad, historial para deshacer |

## Lo que traerá de serie

- **Modelo local:** `rhizome:12b`, que es Gemma 4 12B (Apache-2.0) afinado para el SO. En equipos sin GPU, `gemma4:e4b`.
- **Agente programador:** [Hermes Agent](https://hermes-agent.nousresearch.com/) (MIT).
- **Navegadores:**
  - [Lightpanda](https://lightpanda.io/), sin pantalla y pensado para agentes;
  - Firefox ESR y Chromium, de Debian.
  - Google Chrome no se puede redistribuir, así que tendrá un instalador opcional.
- **Herramientas de PDF:** pdfcraft.
- **Herramientas de seguridad:** unas 25 básicas, nativas y de serie, como en Kali (nada de una distro dentro de otra).
  La mayoría vienen del propio archivo de Debian; el resto, como Metasploit, se empaquetan en el repositorio de Rhizome.
  - red: nmap, masscan, tcpdump, Wireshark, netcat, socat, arp-scan;
  - web: sqlmap, nikto, ffuf, gobuster, nuclei, ZAP;
  - wifi: aircrack-ng, hcxdumptool, reaver;
  - contraseñas: John the Ripper, hashcat, hydra;
  - explotación: Metasploit, Exploit-DB, Impacket, NetExec, Responder.

  Las personas las usan como en Kali. Los agentes tienen límites del propio kernel: una regla de cortafuegos por agente solo deja llegar a los objetivos declarados, y explotar un fallo necesita aprobación.
- **Paquetes:** apt.
  - Los paquetes de Debian vienen de los espejos de Debian, sin tocar.
  - Los propios de Rhizome (la capa de agentes, Hermes, Lightpanda, los temas, el modelo local) vienen de un repositorio firmado de Rhizome.
  - Se actualiza paquete a paquete, sin recompilar el sistema entero, y antes de cada actualización se hace una copia instantánea de btrfs.
- **Escritorio remoto:** RDP en el puerto 3389 con xrdp. Viene **desactivado de serie**, y solo una persona puede activarlo.
- **Programas de Windows y .NET:** Wine y .NET 10.
- **Gráficos:** un motor gráfico propio, sobre X11.
- **Idiomas:** inglés y español desde la primera versión. Las traducciones van con gettext. Lo que leen las máquinas (herramientas, campos JSON) sigue en inglés.

## Avance

| Paso | Estado |
|---|---|
| Imagen base Debian 13: btrfs, UEFI con arranque seguro, copia de fábrica, arranca en Hyper-V (`debian/`, 83 segundos) | ✅ |
| Repositorio apt de Rhizome, firmado | ⬜ |
| Escritorio: X11 y Xfce con aspecto de Windows 11; xrdp, desactivado | ⬜ |
| `agentd`, la capa de agentes. Primer hito: unas 10 herramientas MCP, sandbox, copia y vuelta atrás, auditoría | ⬜ |
| Modelo local y afinado | ⬜ |
| Lo que viene de serie: navegadores, Hermes, herramientas de seguridad | ⬜ |
| Wine y .NET 10 | ⬜ |
| Instalador e ISO | ⬜ |

Variante experimental desde cero (LFS):

| Paso | Estado |
|---|---|
| Capítulos 2–4: anfitrión, disco virtual, fuentes (94 archivos verificados) | ✅ |
| Capítulos 5–6: compilador cruzado y herramientas temporales | ✅ |
| Capítulo 7: chroot y herramientas extra | ✅ |
| Capítulo 8: el sistema de verdad (82 secciones, 132 minutos de compilación) | ✅ |
| Capítulo 9: configuración (nombre `rhizome-????????`, DHCP, inglés y español) | ✅ |
| Capítulo 10: Linux 7.1.8 con las opciones del libro, Hyper-V dentro y Landlock el primero; GRUB (BIOS) | ✅ |
| Capítulo 11: primer arranque en Hyper-V — **Rhizome OS 0.1 «tessera»** arrancó en 16 segundos, con su nombre `rhizome-xxxxxxxx` y DHCP | ✅ |
| Después del libro (BLFS): arranque de bash con `ll` y un prompt que dice dónde estás; certificados, curl y wget; OpenSSH, solo con clave y nunca como root; sudo; cortafuegos con nftables (fuera del libro) y el kernel recompilado para él | ✅ |
| BLFS, fase A, X11: 54 paquetes hasta `startx` (LLVM 22 con clang, Mesa 26 dibujando con la CPU por llvmpipe, Xorg-Server 21.1), en 43 minutos; teclado español y la pantalla de Hyper-V como GPU principal | ✅ |
| BLFS, fase B, GTK 3: 22 paquetes (Rust 1.97, cairo, pango, librsvg, GTK 3.24), en 35 minutos. Las imágenes se abren con glycin: decodificadores escritos en Rust, cada uno en una caja de bubblewrap sin red; por eso el kernel lleva ya «user namespaces» | ✅ |
| BLFS, fase C, Linux-PAM y Xfce 4.20: PAM con control de la calidad de las contraseñas, y shadow, systemd, sudo y OpenSSH reconstruidos sobre él; después, 58 paquetes hasta el escritorio completo (xfwm4, panel, Thunar, terminal, Mousepad, polkit), en 11 minutos de compilación | ✅ |
| BLFS, fase D, el aspecto de Windows 11: arranca en modo gráfico y entra solo (LightDM); tema Fluent con sus iconos y cursores, la letra Selawik, el menú Inicio y la barra de tareas centrados abajo, y arte propio (el fondo y el botón de Inicio), todo como valores por defecto del sistema; 22 paquetes en 2 minutos | ✅ |

El registro detallado y las decisiones están en [ESTADO.md](ESTADO.md).

## La variante experimental desde cero (LFS)

Antes de elegir Debian como base, el sistema se estaba construyendo desde el código fuente con Linux From Scratch.
Esa construcción sigue como variante experimental: sirve para ver lo pequeño que puede quedar el sistema y cómo encaja cada pieza.
Las versiones que se publiquen irán sobre Debian.

### Construirla

Se construye desde Windows, dentro de WSL2.

**Requisitos:**
- Windows 10 u 11 con WSL2 y la distro `Ubuntu-24.04`;
- permisos de administrador, para enganchar el disco virtual;
- unos 45 GB libres.

En esa Ubuntu, instala `bison m4 texinfo qemu-utils` y haz que `/bin/sh` apunte a bash.

**Pasos:**

1. **El libro.** Descarga tres archivos de <https://www.linuxfromscratch.org/lfs/downloads/stable-systemd/> en `libro/`:
   `LFS-BOOK-13.1-NOCHUNKS.html`, `wget-list` y `md5sums`.
2. **El disco.** Ejecuta `powershell -ExecutionPolicy Bypass -File scripts\montar-disco.ps1`. Hace tres cosas:
   - crea `disco/lfs.vhdx`, un disco dinámico de hasta 40 GB;
   - lo engancha a WSL;
   - monta en `/mnt/lfs` la partición ext4 con etiqueta `LFS`.

   Solo formatea un disco de 40 GB vacío y sin particiones. Hay que volver a ejecutarlo después de cada reinicio.
3. **Fuentes:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap03-fuentes.sh`
4. **Preparación:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap04-preparacion.sh`
5. **Compilar:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/construir.sh 5`, y luego lo mismo con `6`, `7` y `8`.
   Salta lo que ya está hecho, así que tras un fallo se arregla y se vuelve a lanzar el mismo comando.
6. **Configuración (capítulo 9):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap09-configuracion.sh`
7. **Kernel y GRUB (capítulo 10):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap10-arranque.sh`
8. **El final (capítulo 11):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap11-fin.sh [nombre-en-clave]`, y luego
   `powershell -ExecutionPolicy Bypass -File scripts\lfs-hyperv.ps1` para arrancarlo en Hyper-V.
9. **Después del libro (BLFS):** `powershell -ExecutionPolicy Bypass -File scripts\lfs-aplicar.ps1`, seguido de lo que
   se quiera aplicar, en orden. Apaga la VM, lo aplica y la vuelve a arrancar, con un solo UAC. Lo hecho hasta ahora:
   ```
   scripts/blfs/01-bash-inicio.sh libtasn1 p11-kit make-ca scripts/blfs/02-perfil-d.sh libunistring libidn2 libpsl
   curl wget openssh USUARIO=<usuario> CLAVE_SSH=@/mnt/c/Users/<usuario>/.ssh/id_ed25519.pub scripts/blfs/03-usuario.sh
   libmnl libnftnl jansson nftables scripts/blfs/04-kernel-netfilter.sh sudo scripts/blfs/05-sudo.sh
   scripts/blfs/06-cortafuegos.sh
   ```
   y la fase A (X11): `scripts/blfs/07-kernel-x11.sh`, los 54 paquetes que da esto, en su orden, y
   `scripts/blfs/08-x11-ajustes.sh`:
   ```
   py scripts/dependencias-blfs.py libro/blfs/BLFS-BOOK-13.1-systemd-nochunks.html \
      --hecho libtasn1,p11-kit,make-ca,libunistring,libidn2,libpsl,curl,wget,openssh,libmnl,jansson,sudo,systemd,shadow,dbus,postlfs-config-profile \
      --sin linux-pam --anade mesa:llvm xinit
   ```
   (`--hecho`: lo ya construido arriba o lo que ya trae el LFS; `--sin linux-pam`: una decisión todavía pendiente;
   `--anade mesa:llvm`: para Mesa, LLVM es opcional, pero sin él no hay llvmpipe, la forma rápida de dibujar con la CPU).
   Para probarlo: entra como root en la consola de Hyper-V y escribe `startx`.

   La fase B (GTK 3): `scripts/blfs/02-perfil-d.sh` otra vez (ahora deja también las funciones de rutas que usa Rust),
   `scripts/blfs/09-kernel-userns.sh` y los 22 primeros paquetes del plan de Xfce que da esto, con `gdk-pixbuf@2` detrás
   de `glycin` (el libro pide reconstruir gdk-pixbuf cuando glycin ya está):
   ```
   L=libro/blfs/BLFS-BOOK-13.1-systemd-nochunks.html
   H=libtasn1,p11-kit,make-ca,libunistring,libidn2,libpsl,curl,wget,openssh,libmnl,jansson,sudo,systemd,shadow,dbus,postlfs-config-profile
   A=$(py scripts/dependencias-blfs.py $L --hecho $H --sin linux-pam --anade mesa:llvm xinit 2>/dev/null | cut -f1 | paste -sd,)
   py scripts/dependencias-blfs.py $L --hecho $H,$A \
      --sin linux-pam,gtk4,qt6,cups,pipewire,pulseaudio,gstreamer10,xdg-desktop-portal,xdg-desktop-portal-gtk,xdg-desktop-portal-gnome,xdg-desktop-portal-wlr,xdg-desktop-portal-lxqt,graphviz,xscreensaver,notification-daemon,lxqt-notificationd,libheif,libjxl \
      --anade glycin:librsvg \
      xfce4-session xfce4-terminal xfwm4 xfce4-settings xfce4-appfinder tumbler xfce4-notifyd xfce4-power-manager mousepad
   ```
   (`--sin`: GTK 4 y Qt 6, que Xfce no usa; impresoras, sonido, portales y XScreenSaver, que vendrán después;
   Graphviz, que solo dibuja diagramas para documentación (por eso Vala va con `--disable-valadoc`); los otros dos
   demonios de notificaciones, porque va el de Xfce; **libheif**, porque abre HEIC, que es H.265 y tiene patentes;
   y libjxl, opcional por ahora. `--anade glycin:librsvg`: el orden del libro, con librsvg antes que glycin, que lo usa
   para abrir SVG).

   La fase C (Linux-PAM y Xfce), en dos tandas:
   - Linux-PAM y lo que se reconstruye con él:
     `linux-pam cracklib libpwquality shadow systemd sudo@2 openssh@2`.
   - Lo demás, con el mismo comando de la fase B, cambiando cuatro cosas: se quita `linux-pam` del `--sin`; se añade
     a `--hecho` lo de la fase B; se añade `--ignora libnotify:xfce4-notifyd`; y se añade `--anade accountsservice:json-c`.
     El `--ignora` hace falta porque libnotify pide un demonio de notificaciones, pero solo en tiempo de ejecución. El
     `--anade`, porque AccountsService 26.27.3 necesita json-c y su página del libro no lo dice.

   La fase D (el aspecto de Windows 11 y la entrada automática):
   ```
   lxml itstool pathspec vcs_versioning setuptools_scm pluggy poetry-core tomlkit trove-classifiers hatchling pygments
   gtk-doc libgpg-error libgcrypt lightdm sassc selawik-fonts fluent-gtk-theme fluent-icon-theme
   xfce4-whiskermenu-plugin xfce4-docklike-plugin xfdesktop@3 scripts/blfs/10-escritorio-w11.sh
   USUARIO=<usuario> scripts/blfs/11-entrada-automatica.sh
   ```
   (GTK-Doc y los nueve paquetes de Python que van delante: el libro lo da como opcional, pero el `autoreconf` de
   LightDM lo exige. Los temas, la letra, Whisker Menu y Docklike no están en el libro: son recetas propias, en
   `scripts/blfs/propios/`. `xfdesktop@3`: se reconstruye con el fondo de Rhizome por defecto).

Los logs van a `logs/`, y un resumen con los tiempos a `logs/progreso.tsv`.
En una máquina de 12 hilos, el capítulo 5 tardó 7 minutos y el 6, 13.

### Cómo funciona

Los comandos no se copian a mano: `scripts/extraer-libro.py` lee el HTML del libro y escribe un script por sección en
`scripts/libro/`, más un índice, `indice.tsv`.

`construir.sh` ejecuta cada script donde toca:
- como usuario `lfs` en los capítulos 5–6;
- dentro del chroot en los capítulos 7–8.

Cada excepción tiene su motivo al lado, en `modo_de()`, `quitar_bloques()` y `reemplazos()`. Son excepciones los bloques que no son pasos, lo interactivo y huecos como la zona horaria.
Los tests se ejecutan pero no paran la compilación: su código de salida queda en el log.

Con BLFS es igual: `scripts/extraer-blfs.py` saca un script por paquete a `scripts/blfs/libro/`, con las «Additional
Downloads» del libro (parches, paquetes que van dentro) en la cabecera, y `blfs-paquete.sh` lo descarga todo desde el
anfitrión, comprueba el MD5 y lo compila en el chroot. Sus excepciones están en `quitar_bloques()`, `reemplazos()`,
`quitar_extras()` y `despues_de()`, cada una con su porqué. Los tests de BLFS no se pasan, porque el libro los deja como
opcionales. En su lugar, se comprueba que lo instalado funciona: curl y wget por HTTPS, `sshd -t`, `clang --version`…
Qué paquetes construir, y en qué orden, también sale del libro: `scripts/dependencias-blfs.py` recorre hacia atrás las
dependencias obligatorias y recomendadas desde un objetivo (por ejemplo `xinit`) y las ordena. Donde las recomendadas
forman un ciclo (FreeType y HarfBuzz se recomiendan la una a la otra), lo rompe por la recomendada y lo avisa.
Lo que BLFS no trae (nftables) tiene receta propia, con el mismo formato, en `scripts/blfs/propios/`. Como no hay un MD5
del libro, se verifica la firma GPG del proyecto y se apunta el MD5 del archivo verificado. Una receta de ahí con el
mismo id que una del libro la sustituye (las fuentes DejaVu: la página del libro no tiene descarga).

## Estructura

```
ESTADO.md                 registro y decisiones
debian/                   la imagen base Debian 13, un script por capítulo (D1 a D7)
scripts/                  la variante experimental LFS
  montar-disco.ps1        crea y engancha el disco virtual (Windows, como administrador)
  lfs-disco.sh            monta la partición LFS en WSL
  cap03-fuentes.sh        descarga y verifica las fuentes (capítulo 3)
  cap04-preparacion.sh    carpetas y usuario lfs (capítulo 4)
  extraer-libro.py        convierte el HTML del libro en un script por sección
  extraer-blfs.py         lo mismo con el libro BLFS: un script por paquete
  dependencias-blfs.py    qué construir para un objetivo de BLFS, y en qué orden, con las dependencias del libro
  construir.sh            compila los capítulos 5 a 8
  cap09-configuracion.sh  capítulo 9, ya relleno con las decisiones de Rhizome (nombre, DHCP, idiomas, root)
  cap10-arranque.sh       capítulo 10: fstab, configuración y compilación del kernel, GRUB
  cap11-fin.sh            capítulo 11: os-release y el demonio KVP de Hyper-V
  lfs-hyperv.ps1          primer arranque en una VM de Hyper-V de 1.ª generación (Windows, como administrador)
  lfs-aplicar.ps1/.sh     aplica scripts de BLFS al sistema terminado: apaga la VM, chroot, la arranca (un UAC)
  blfs-paquete.sh         descarga y compila un paquete de BLFS dentro del sistema
  blfs/                   después del libro, un script por cambio (01 arranque de bash, `ll` = `ls -l`;
                          02 /etc/profile.d; 03 el usuario que entra por SSH; 04 kernel para el cortafuegos;
                          05 sudo; 06 el cortafuegos; 07 kernel para X11 y Mesa; 08 ajustes de Xorg;
                          09 kernel con «user namespaces», para bubblewrap)
  blfs/libro/             los comandos sacados de BLFS, indice.tsv y su licencia
  blfs/propios/           recetas propias de lo que BLFS no trae (nftables, fuentes DejaVu), con el mismo formato
  libro/                  los comandos extraídos, indice.tsv y su licencia
```

Algunas carpetas no van a git:
- `disco/`, los discos virtuales;
- `logs/`;
- `libro/`, el libro descargado;
- `copias/`, las copias de seguridad.

## Licencias

- **El código propio de Rhizome OS:** la licencia está por decidir.
- **`scripts/libro/`:** estos comandos están sacados de *Linux From Scratch*, © 1999–2026 Gerard Beekmans, con licencia MIT
  (ver [scripts/libro/LICENSE-LFS.txt](scripts/libro/LICENSE-LFS.txt)). El libro en sí (CC BY-NC-SA 2.0) no se incluye.
- **`scripts/blfs/libro/`:** lo mismo de *Beyond Linux From Scratch*, © 1999–2026 The BLFS Development Team, con licencia MIT
  (ver [scripts/blfs/libro/LICENSE-BLFS.txt](scripts/blfs/libro/LICENSE-BLFS.txt)). Tampoco se incluye el libro.
- **Los paquetes:** cada uno conserva su licencia. Las imágenes que se publiquen irán con su código fuente.
- **El escritorio:** imita el aspecto de Windows 11 con temas libres y no lleva archivos ni logotipos de Microsoft.
- Debian es una marca registrada de Software in the Public Interest, Inc. Rhizome OS no está afiliado al proyecto Debian.
- Linux® es una marca registrada de Linus Torvalds.

## Contacto

contacto@myaconsulting.tech
