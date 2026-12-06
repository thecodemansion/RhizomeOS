# Rhizome OS — estado

Sistema operativo abierto, pensado para agentes de IA: los agentes trabajan y las personas supervisan.
Repositorio: https://github.com/thecodemansion/RhizomeOS · contacto: contacto@myaconsulting.tech

**Base: Debian 13 «trixie»** (decidido el 06-12-2026), como Kali: Debian debajo y lo de Rhizome encima, en un
repositorio apt propio. Así es compatible con todo lo que existe para Debian. El Linux From Scratch empezado
el mismo día sigue como **variante experimental «from scratch»** y para aprender cómo está hecho un Linux por dentro.

## Plan

| Fase | Qué | Notas |
|---|---|---|
| 1 ✅ | Imagen base Debian 13 | `mmdebstrap trixie` en un disco nuevo `disco/rhizome.vhdx`: GPT con partición EFI + **btrfs** (subvolúmenes `@`, `@home`, `@snapshots`) para poder deshacer desde el primer día. Arranque UEFI en Hyper-V de 2.ª generación (shim firmado de Debian, o arranque seguro desactivado). Lleva ya las decisiones de abajo: nombre, red, root, idioma |
| 2 | Repositorio apt propio | En el servidor del usuario: nginx + reprepro o aptly, **firmado con GPG**. Solo paquetes de Rhizome; lo de Debian viene de sus espejos. Recetas con `dpkg-buildpackage` |
| 3 | Escritorio | X11 + Xfce de Debian, con aspecto de Windows 11: tema Fluent, iconos, panel abajo centrado, Whisker Menu como «Inicio», fuente Selawik y LightDM. Solo temas libres, ningún archivo de Microsoft. xrdp instalado y **desactivado** |
| 4 | `agentd`, la capa de agentes | Herramientas MCP tipadas, sandbox por agente (cgroup + nftables + Landlock), snapshots btrfs antes de cada tarea, auditoría, aprobaciones y la pasarela de modelos. Primer hito: unas 10 herramientas |
| 5 | Cerebro local | Ollama + `gemma4:12b` afinado como `rhizome:12b` (ver abajo) |
| 6 | Lo que viene de serie | Herramientas de seguridad, navegadores, Hermes, Lightpanda, pdfcraft (tabla de abajo) |
| 7 | Programas de Windows y .NET | Wine de Debian (WoW64); .NET 10 del repositorio de Microsoft para Debian |
| 8 | Motor gráfico propio | Programa X11 (Xlib/XCB); pinta por software (XShm) u OpenGL (Mesa). Lenguaje por decidir |
| 9 | Instalador / ISO | live-build o debian-installer con preseed. Instalación normal (pregunta contraseña de root, idioma y teclado) y desatendida (root `toor` caducada) |

Kernel: el de Debian (6.12) ya trae lo necesario. Comprobado en D5: Landlock activo de serie y el primero de
`CONFIG_LSM`, eBPF para cgroups, `hv_sock` y los drivers de Hyper-V. No hace falta un kernel propio.

### Fase 1, en capítulos (como el LFS): ✅ hecha el 06-12-2026, en 83 segundos

Un script por capítulo en `debian/`, con log en `logs/debian/` y su línea en `logs/progreso.tsv`. Se pueden relanzar:
cada uno mira si ya está hecho.

| Cap. | Qué | Script | En el LFS era | Resultado |
|---|---|---|---|---|
| D1 | Anfitrión: mmdebstrap, btrfs-progs, dosfstools y el llavero de Debian | `d1-anfitrion.sh` | cap. 2 | ✅ El llavero de Ubuntu (2023) vale: Debian 13 va firmado también con la llave de Debian 12 |
| D2 | Disco `disco/rhizome.vhdx` (64 GB, dinámico): GPT, EFI 512 MB, btrfs `@` `@home` `@snapshots` | `disco.ps1` (UAC) + `d2-disco.sh` | 2.4–2.7 | ✅ |
| D3 | Sistema base con `mmdebstrap --variant=minbase` | `d3-base.sh` | caps. 3–8 | ✅ 51 s: Debian 13.8, 168 paquetes, 436 MB, kernel 6.12.118 |
| D4 | Configuración: las decisiones de arriba, más hora de Madrid y `machine-id` vacío | `d4-configuracion.sh` | cap. 9 | ✅ |
| D5 | fstab, GRUB UEFI con arranque seguro (shim) en `EFI/debian` y `EFI/BOOT`, initramfs con los drivers de Hyper-V | `d5-arranque.sh` | cap. 10 | ✅ |
| D6 | Copia de fábrica: instantánea de solo lectura `@snapshots/fabrica-20261206` | `d6-copia.sh` | — | ✅ 0 bytes propios |
| D7 | Primer arranque: VM «Rhizome OS» de 2.ª generación, arranque seguro, 4 GB, 4 CPU, Default Switch | `hyperv.ps1` (UAC) | cap. 11 | ✅ Arrancó, IP por DHCP, Hyper-V ve «Debian GNU/Linux 6.12.118» |

**Pendiente al retomar Debian:**
- Hyper-V ve el nombre `rhizome`, sin los 8 dígitos. Hay que mirar si el systemd de Debian 13 entiende los `?` de `/etc/hostname`; el del LFS (261) sí. Si no, que lo ponga un servicio del primer arranque a partir del machine-id.
- La VM se dejó encendida. Para volver a trabajar en el disco desde WSL, hay que apagarla y pasar `debian\disco.ps1`.

### Decisiones de configuración (06-12-2026)

- **Nombre:** `rhizome-????????` en `/etc/hostname`. systemd sustituye cada `?` por un dígito hexadecimal sacado del
  machine-id (hostname(5)), así que cada máquina tiene el suyo, único y estable. Para eso el machine-id de la imagen
  tiene que ir **vacío** y generarse en el primer arranque.
- **Red:** DHCP por defecto con systemd-networkd y systemd-resolved.
- **root:** la contraseña la elige el usuario al instalar. En la instalación desatendida es `toor`, **caducada** (`chage -d 0`):
  obliga a cambiarla en el primer inicio. Root nunca entra por la red (SSH y xrdp).
- **Idioma:** `en_US.UTF-8` y `es_ES.UTF-8`. Esta imagen de pruebas va en español con teclado español; el instalador lo preguntará.

### Paquetes: apt

- La base y casi todo lo demás son **paquetes de Debian**, y se actualizan desde sus espejos con `apt upgrade`.
- Lo propio de Rhizome va en **el repositorio del usuario**: `agentd`, el modelo, el tema, Hermes, Lightpanda, las herramientas que Debian no trae y, si hace falta, el kernel. Son `.deb` normales, firmados con su clave GPG.
- Distribuir una actualización es subir el paquete que cambia. Nada obliga a recompilar el sistema.
- Un hook de apt hace un snapshot btrfs antes de cada `apt upgrade`. Si algo se rompe, se vuelve atrás.
- No hay que mezclar repositorios de otras distros (Kali, Ubuntu) en el mismo sistema, porque sale un «FrankenDebian». Lo que falte se empaqueta en el repositorio propio.

## La visión

**Un sistema operativo abierto, pensado para agentes y no para humanos.** Hoy los sistemas se hacen para que una
persona entre y teclee comandos. Este se diseña para que lo usen máquinas, y los humanos pasan a supervisar.
Será **código abierto** (licencia por decidir; propuesta: Apache-2.0). Hay que conservar las fuentes de las piezas GPL.

**Nombre: Rhizome OS.** Escritorio con aspecto de Windows 11. Mockup: https://claude.ai/artifact/YK6NeoNaWL57L4nbfyafvw

**Idiomas:** nada de textos escritos a mano en el código. Todo lo que ve una persona sale de tablas de traducción
(gettext). El primer idioma es el inglés y el segundo el español; añadir otro es añadir una tabla. Lo que leen las
máquinas (nombres de herramientas, campos JSON) va siempre en inglés.

**El cerebro local («la gracia del SO»):** un modelo que corre en la propia máquina, con Ollama (MIT), basado en
**Gemma 4 12B** (`gemma4:12b`, Apache-2.0: se puede redistribuir afinado) y **afinado para el SO** como `rhizome:12b`.
Es el perfil `local` por defecto: el sistema funciona sin internet y sin pagar. Los modelos de la nube son opcionales.
- Qué aprende: las herramientas MCP del sistema y sus esquemas exactos, las reglas (mínimo permiso, snapshot primero,
  pedir aprobación), convertir un encargo en un agente con sus permisos, y resumir la auditoría. En inglés y español.
- Plan:
  0. Medir sin entrenar, con prompt + herramientas + documentación del SO y una batería de tareas verificables.
  1. Trayectorias verificadas en un sandbox, generadas con modelos abiertos (Gemma 4 31B/26B), nunca con salidas de
     Claude u OpenAI, porque sus términos lo restringen.
  2. LoRA/QLoRA.
  3. GGUF y `ollama create rhizome`.
- Hardware: la RTX 4060 (8 GB) va justa para el 12B, y en Hyper-V no hay GPU. Mientras se desarrolla, Ollama corre en
  Windows con la 4060 y la VM lo usa por red. Para equipos sin GPU, `gemma4:e4b`. Para entrenar, una GPU alquilada por horas.

### Lo que viene de serie (pedido el 06-12-2026; nada instalado todavía)

| Pieza | Qué es | Cómo entra |
|---|---|---|
| Hermes Agent | Harness de agente de Nous Research (MIT) | Paquete propio. Opcionales: OpenCode, Aider, OpenHands, Codex CLI y Gemini CLI. Claude Code es propietario: solo un instalador |
| Lightpanda | Navegador sin pantalla para agentes (AGPL-3.0) | Paquete propio con el binario oficial + servicio MCP, con la telemetría desactivada |
| Firefox y Chromium | Navegadores completos | De Debian (`firefox-esr`, `chromium`). Google Chrome no se puede redistribuir: lo pone su propio `.deb` y su repositorio, si el usuario quiere |
| pdfcraft | Herramientas de PDF | Paquete propio. Por confirmar cuál: storytold/pdfcraft (Rust, CLI) o PDFCraftTool/pdfcraft (web, MIT). Revisar la licencia |
| Escritorio remoto (RDP, 3389) | `xrdp` + `xorgxrdp` de Debian | **Desactivado de serie.** Solo una persona lo activa en Configuración, nunca un agente. Solo red local o VPN, con fail2ban. Por `hv_sock` da la «sesión mejorada» de Hyper-V |
| Roost | Entorno de desarrollo PHP (PHP 8.1–8.5 con php-fpm, nginx o Apache, MariaDB/MySQL, Redis, Mailpit, sitios `https://*.test`) e inventario de versiones con su fin de soporte y sus CVE. C# .NET 10, MIT (github.com/get-roost/roost) | **Para más adelante** (pedido el 06-12-2026). Ideas para cuando toque: receta propia que lo compile desde las fuentes con el SDK de .NET 10 (va de la mano del objetivo de .NET) o que instale su binario autocontenido `linux-x64`. Su `roost-helper` hace lo de root con pkexec (polkit) o sudo, así que depende de la decisión de Linux-PAM y polkit. Falta revisar de dónde saca en Linux PHP, nginx y MariaDB |
| Herramientas de seguridad, «como Kali» | Unas 25, nativas y de serie; nada de un Kali dentro (descartado por el usuario: «una chapuza como una catedral»). Red: nmap, masscan, tcpdump, Wireshark, netcat, socat, arp-scan. Web: sqlmap, nikto, ffuf, gobuster, nuclei, ZAP. Wifi: aircrack-ng, hcxdumptool/hcxtools, reaver. Contraseñas: john, hashcat, hydra, SecLists. Explotación/AD: Metasploit, Exploit-DB, Impacket, NetExec, Responder | Las que tenga Debian, de Debian; el resto (Metasploit, por ejemplo), en el repositorio propio. La persona las usa como en Kali. Los agentes, con límites del kernel: su cgroup, una regla nftables que solo deja salir a los objetivos declarados, Landlock y CAP_NET_RAW solo en ese servicio. Burp es propietario: va ZAP. Wifi: en Hyper-V no hay wifi ni USB |

Sin GPU en la máquina virtual, el 3D va por CPU (llvmpipe). Por eso los juegos de Windows con DirectX no son viables ahí.

## Variante experimental: Linux From Scratch

Libro **LFS 13.1, variante systemd** (`libro/`): GCC 16.2.0 · glibc 2.44 · Linux 7.1.8 · systemd 261.2 · binutils 2.47.
Se termina para aprender y como variante «from scratch». El usuario quiere seguir con ella y con BLFS antes que con Debian
(06-12-2026): es lo didáctico, y el sistema se monta pieza a pieza.

| Qué | Dónde |
|---|---|
| El sistema LFS entero | `disco/lfs.vhdx` (VHDX dinámico, máx. 40 GB; MBR + una partición ext4 con etiqueta `LFS`) |
| Anfitrión que compila | WSL, distro `Ubuntu-24.04` (como root); el disco se monta en `/mnt/lfs` |
| Código fuente de los paquetes | dentro del disco, `/mnt/lfs/sources` |
| Libro (HTML, PDF, wget-list, md5sums) | `libro/` |
| Comandos sacados del libro, uno por sección | `scripts/libro/*.sh` + `scripts/libro/indice.tsv` |
| Lo mismo del libro BLFS, uno por paquete | `scripts/blfs/libro/*.sh` + `indice.tsv` (`scripts/extraer-blfs.py`) |
| Logs de cada paquete | `logs/capNN/` · resumen y tiempos en `logs/progreso.tsv` |

`disco/`, `logs/`, `libro/` y `copias/` están en `.gitignore`.

**Entrar en el sistema:** Administrador de Hyper-V → «Rhizome LFS» → Conectar. Usuario `root`; la contraseña inicial,
`toor`, ya la cambió el usuario, y la nueva no se apunta en ningún sitio. Teclado español. Por la red, con SSH y clave:
`ssh <usuario>@rhizome-49595f23.mshome.net` (ver BLFS 03); dentro, `sudo` sin contraseña (BLFS 05).

**Cómo retomarlo** (para compilar más cosas, la VM tiene que estar apagada: el disco no puede estar a la vez en WSL y en Hyper-V):
1. Enganchar el disco (tras reiniciar el PC; pide permiso de administrador):
   `powershell -ExecutionPolicy Bypass -File scripts\montar-disco.ps1`
2. Seguir compilando el capítulo que toque (salta lo ya hecho):
   `wsl -d Ubuntu-24.04 -u root -- bash scripts/construir.sh 8` (desde esta carpeta)
3. Si falla un paquete, el final del log sale en pantalla y el log entero está en `logs/capNN/`. Al relanzar, empieza por el que falló.

Si WSL apaga la distro, el montaje de `/mnt/lfs` se pierde, pero los scripts lo vuelven a montar solos.

| Capítulo | Qué es | Estado |
|---|---|---|
| 2 | Anfitrión y disco | ✅ Ubuntu-24.04 con bison, m4, texinfo y `/bin/sh`→bash; disco creado y formateado |
| 3 | Descargar paquetes | ✅ 94 archivos verificados por md5 (629 MB). El 404 de lfs-bootscripts es solo de SysV y no hace falta |
| 4 | Carpetas y usuario `lfs` | ✅ `scripts/cap04-preparacion.sh` |
| 5 | Compilador cruzado (binutils, GCC, glibc…) | ✅ 7 min; 1 SBU = 31 s; comprobaciones de cordura de glibc correctas |
| 6 | Herramientas temporales | ✅ 13 min |
| 7 | Entrar en chroot y herramientas extra | ✅ Copia del sistema temporal en `copias/lfs-temp-tools-13.1-systemd.tar.xz` |
| 8 | El sistema de verdad (82 secciones) | ✅ 132 min de compilación; GCC sola, 57 min (con sus tests). Tres paradas, ya resueltas: **8.23 GMP**, porque el extractor había cogido como comando una nota solo para 32 bits (`ABI=32 ./configure ...`); **8.74 Vim**, porque `vim -c ':options'` abre el editor y espera teclado (las dos, quitadas en `quitar_bloques`); y **8.81 Util-linux**, porque un test llama a `sync()` y se colgó 10 horas en WSLg (ver abajo). Tests: GMP, 199 críticos OK; Util-linux, 367 OK; E2fsprogs, 393 OK y 1 fallo, `m_assume_storage_prezeroed`, que el libro da como conocido |
| 9 | Configuración | ✅ `scripts/cap09-configuracion.sh`, con las decisiones de configuración de arriba. Comprobado: `/etc/hostname` = `rhizome-????????`, locales `es_ES.utf8` y `en_US.utf8`, root `toor` caducada. Ojo: `/etc/machine-id` ya existe (lo crea 8.77); en una imagen para clonar tendría que ir vacío |
| 10 | fstab, kernel y GRUB | ✅ `scripts/cap10-arranque.sh`. **Arranque por BIOS** (el disco es MBR), sin initramfs. fstab: solo `/` por UUID, sin swap. Kernel 7.1.8 desde `make defconfig` más tres grupos de opciones, comprobadas una a una antes de compilar (51 de 51 bien): **las del libro**; **Hyper-V dentro del kernel** (disco, red, teclado, ratón, pantalla, `hv_utils`, globo, `hv_sock`), porque sin initramfs el kernel tiene que leer el disco solo; y **Rhizome** (Landlock primero en `CONFIG_LSM`, eBPF en cgroups, nftables). Casi todo va dentro: los módulos ocupan 848 KB. El código del kernel se queda en `/sources/linux-7.1.8` para recompilar. GRUB en el MBR; `root=PARTUUID=…` en vez de `/dev/sda1` |
| 11 | Arrancarlo | ✅ **Arrancó el 06-12-2026 a las 16:23, en 16 segundos.** Nombre en clave de esta primera versión, elegido por el usuario: **«tessera»** (`PRETTY_NAME="Rhizome OS 0.1 «tessera» (LFS 13.1-systemd)"`). `scripts/cap11-fin.sh tessera` pone el os-release y compila el demonio KVP de Hyper-V desde `tools/hv` del kernel; `scripts/lfs-hyperv.ps1` crea la VM «Rhizome LFS» (1.ª generación, BIOS, 4 GB, 4 CPU, Default Switch) y la arranca (pide UAC). Hyper-V recibió: nombre **`rhizome-49595f23`** (los `?` funcionan con el systemd 261), sistema «Rhizome OS 7.1.8» e IP por DHCP |

### Después del libro: BLFS

Libro **BLFS 13.1-systemd** (`libro/blfs/`). Igual que con el LFS, los comandos no se copian a mano:
`scripts/extraer-blfs.py` saca cada paquete a `scripts/blfs/libro/<id>.sh` (con URL, MD5 y dependencias en la cabecera) y
a `indice.tsv`. Todo se aplica con la VM encendida o apagada, de una vez y con un solo UAC:
`powershell -ExecutionPolicy Bypass -File scripts\lfs-aplicar.ps1 <lo que sea, en orden>`. Apaga la VM de forma ordenada,
engancha el disco a WSL, lo aplica con `scripts/lfs-aplicar.sh` (logs en `logs/blfs/`), suelta el disco y la vuelve a
arrancar. Si algo falla, la VM se queda apagada. Cada argumento es:
- **un paquete** (`curl`): `scripts/blfs-paquete.sh` lo descarga desde el anfitrión (el LFS aún no tenía curl ni wget),
  comprueba el MD5 del libro y lo compila en el chroot, con lo que dejan los paquetes en `/etc/profile.d` cargado (ahí
  pone Xorg `XORG_PREFIX` y `XORG_CONFIG`). También baja las «Additional Downloads» de la receta (parches y paquetes
  que van dentro, como gobject-introspection en GLib). Lo que no sale tal cual del libro está en `quitar_bloques()`,
  `reemplazos()`, `quitar_extras()` y `despues_de()`, con su porqué. Los tests no se pasan (en BLFS van en el texto y
  son opcionales); en su lugar, `despues_de()` prueba que lo instalado funciona. Una receta propia
  (`scripts/blfs/propios/`) con el mismo id que una del libro la sustituye;
- **un script** (`scripts/blfs/NN-algo.sh`), que se ejecuta dentro como root;
- **`NOMBRE=valor`**, una variable para los scripts que vienen detrás (con `@ruta`, el contenido de ese archivo de Windows).
  Así lo personal (el nombre del usuario, su clave pública) se da al ejecutar y no queda en el repositorio.

Dentro del chroot, `/etc/resolv.conf` apunta a `/run/systemd/resolve/stub-resolv.conf`, y `/run` está vacío: `lfs-aplicar.sh`
pone ahí el del anfitrión para que haya DNS (lo necesita `make-ca -g`). Desaparece al desmontar.

| # | Qué | Estado |
|---|---|---|
| 01 | «The Bash Shell Startup Files»: `/etc/bashrc` con **`alias ll='ls -l'`** (lo pidió el usuario), `~/.bash_profile` → `~/.bashrc` → `/etc/bashrc` en `/etc/skel` y en `/root`. **Ampliado** (el usuario echó en falta saber dónde estaba): prompt `usuario@máquina:carpeta$`, con root en rojo y `#`, y colores en `ls` y `grep`. Antes salía `-bash-5.3$`, el prompt por defecto de bash (`\s-\v\$`), porque nadie ponía `PS1` | ✅ 06-12-2026. En Debian va en `/etc/bash.bashrc` (`debian/d4-configuracion.sh`) |
| Paso 1 | **Certificados, curl y wget**: libtasn1 4.21.0, p11-kit 0.26.5, make-ca 1.16.1, libunistring 1.4.2, libidn2 2.3.8, libpsl 0.23.3, curl 8.21.0 y wget 1.25.0 | ✅ 06-12-2026, 2,5 min. `make-ca -g` bajó el `certdata.txt` de Mozilla (lo descarga con `openssl s_client`, sin curl): 167 certificados en `/etc/ssl/certs`, 113 raíces en `ca-bundle.crt`, y `update-pki.timer` (semanal) activado. curl y wget, comprobados por HTTPS verificando el certificado. De make-ca no se ejecutan los bloques 5 y 6 (ejemplos con CAcert y con una CA inventada) ni el 7 (un `export` de una sola sesión) |
| 02 | `/etc/profile` carga `/etc/profile.d/*.sh`, como el de BLFS | ✅ Hace falta para `pythoncerts.sh` de make-ca (pip usa el almacén del sistema). Efecto secundario: ahora también se cargan los dos que ya traía systemd 261, `70-systemd-shell-extra.sh` y `80-systemd-osc-context.sh` (este último manda al terminal secuencias OSC con el contexto: usuario, máquina, directorio) |
| Paso 2 | **OpenSSH 10.5p1** con el `sshd.service` de blfs-systemd-units. Decisión: **solo con clave y root nunca** (`PermitRootLogin no`, `PasswordAuthentication no`, `KbdInteractiveAuthentication no`, bloques 4 y 6 del libro) | ✅ 06-12-2026. Sin PAM (bloque 7), porque el LFS no tiene Linux-PAM. Las claves de máquina las creó `make install` dentro del chroot: en una imagen para clonar habría que crearlas en el primer arranque |
| 03 | El primer usuario normal, el que entra por SSH: `USUARIO=<nombre> CLAVE_SSH=@<su .pub> scripts/blfs/03-usuario.sh` | ✅ Con el nombre de Windows del usuario (el cliente SSH de Windows lo usa por defecto) y su clave ed25519 de Windows; el nombre no está en el repositorio. Sin contraseña: `*` en `/etc/shadow` (con `!`, sshd sin PAM lo toma por bloqueado y rechaza también la clave). Para ser root, `su -`. Comprobado desde Windows: entra con `ssh <usuario>@rhizome-49595f23.mshome.net` (el Default Switch de Hyper-V da el nombre por DNS); root, rechazado aunque tenga la clave; el servidor solo ofrece `publickey` |
| Paso 3 | **El cortafuegos**: libmnl 1.0.5 y Jansson 2.15.1, del libro; **libnftnl 1.3.2 y nftables 1.1.7, fuera del libro**, porque BLFS 13.1 solo trae iptables, y nftables es lo que lo sustituye y lo que limitará la red de cada agente | ✅ 06-12-2026. Recetas propias en `scripts/blfs/propios/` (con su `LEEME.md`), con el mismo formato que las del libro. Sin MD5 del libro, se verificó la **firma GPG** del Netfilter Core Team (`8C5F…2B21`) y se apuntó el MD5 de lo verificado. `nft -V`: JSON sí (`nft -j`, para los agentes), consola con readline. La unidad `nftables.service` es la del propio nftables (`--with-unitdir`): carga `/etc/nftables/rules/main.nft` antes de que haya red |
| 04 | El kernel, recompilado con lo que le faltaba al cortafuegos y a los agentes: `NFT_LOG` + `NF_LOG_SYSLOG`, `NFT_LIMIT`, `NFT_QUOTA`, `NFT_NAT` + `NFT_MASQ` y `NFT_FIB_INET` | ✅ **23 s**: el código y lo compilado se guardaron en `/sources/linux-7.1.8`, así que `make` solo rehízo lo que depende de esas opciones. El kernel del capítulo 10 queda como `vmlinuz-….anterior`, con su entrada en GRUB por si el nuevo no arranca. Las opciones también están ya en `cap10-arranque.sh` |
| sudo | Sudo 1.9.17p2 | ✅ Sin PAM (bloque 5 fuera): mira `/etc/shadow`. Paró la primera vez: el bloque 4 del libro crea `00-sudo` con `cat >` (644) y `visudo -c` exige 440; ahora `despues_de()` lo pone en 440 |
| 05 | Quién usa sudo: el usuario de SSH, en `wheel`. Decisión: **sin contraseña** (`/etc/sudoers.d/10-rhizome`, `NOPASSWD`), como en las imágenes de nube: entra con su clave y no tiene contraseña. Lo del libro (con contraseña) sigue en `00-sudo`; gana la última línea que casa | ✅ `sudo -n whoami` → `root`. Los agentes no estarán en `wheel`. Para volver a lo del libro: borrar `10-rhizome` y darle contraseña al usuario |
| 06 | Cortafuegos (`scripts/blfs/06-cortafuegos.sh`): tabla `inet filtro` (IPv4 e IPv6 a la vez). Entra: respuestas, `lo`, ICMP, DHCP y SSH; lo demás se tira sin contestar y se apunta con límite (5 por minuto). No reenvía. Sale todo | ✅ Comprobado desde Windows: al puerto 80, antes «rechazado» en 2 s (se sabe que hay alguien); ahora sin respuesta hasta agotar el tiempo, y apuntado en `journalctl -k` (`rhizome: descartado:`). SSH sigue entrando |
| 07 | El kernel otra vez, con lo que piden las páginas de Mesa y de libinput: `DRM_VGEM` (sin él, el dibujo por CPU, llvmpipe, falla con «couldn't get an RGB, Double-buffered visual»), `INPUT_EVDEV` e `INPUT_UINPUT` | ✅ 22 s. El kernel de 04 pasa a ser el `.anterior`. Comprobado al arrancar: aparece `/dev/dri/renderD128` (el de VGEM) y cinco `/dev/input/event*`. También en `cap10-arranque.sh` |
| Fase A | **X11, lo mínimo del libro hasta `startx`**: 54 paquetes, en el orden que calcula `scripts/dependencias-blfs.py` a partir de `xinit` (obligatorias y recomendadas). Entre ellos: GLib 2.88.3 con gobject-introspection, ICU, libxml2, CMake 4.4.2, HarfBuzz, Fontconfig, las Xorg Libraries (32), **LLVM 22.1.8 con clang**, **Mesa 26.1.7**, las Xorg Applications (33) y Fonts, **Xorg-Server 21.1.24**, libinput, twm, xterm y xinit | ✅ 06-12-2026, **43 min** en total (LLVM, 26). Cambios sobre el libro, cada uno con su porqué en `blfs-paquete.sh`: fuera la documentación que pide herramientas que no hay y los tests; **Mesa solo para x11, con llvmpipe, softpipe, virgl y svga, sin Vulkan y sin `video-codecs=all`** (el libro avisa de que H.264, H.265 y VC-1 tienen patentes, y Rhizome se distribuye); las fuentes **DejaVu** con receta propia, porque la página del libro no trae descarga. Las Xorg Libraries, Applications y Fonts se bajan dentro del LFS con su wget. Comprobado por SSH: OpenGL 4.6 por CPU (`llvmpipe (LLVM 22.1.8, 256 bits)`, renderizado directo, `glxgears` a 3700 FPS) y `startx` como en el libro (twm, xclock y tres xterm) |
| 08 | Ajustes de Xorg (`scripts/blfs/08-x11-ajustes.sh`): **teclado español** en X, como en la consola, con Ctrl+Alt+Retroceso para cerrar X; SysRq solo para devolver el teclado; y **la pantalla de Hyper-V** | ✅ La pantalla fue la única parada: X arrancaba y se cerraba con «no screens found». Para X la tarjeta principal es la VGA PCI que Hyper-V emula para la BIOS, que no maneja ningún driver; la de verdad, `hyperv_drm`, cuelga del bus de Hyper-V y X la toma por una segunda GPU. Una sección `OutputClass` con `MatchDriver "hyperv_drm"` y `PrimaryGPU` lo arregla, y en otra máquina no hace nada. Pantalla `Virtual-1` a 1024×768 (Hyper-V admite hasta 1920×1200); `glamor` no se usa sobre llvmpipe (X lo rechaza: sería más lento) |

| 09 | El kernel otra vez, con **`USER_NS`** («user namespaces»): un usuario normal puede abrir una caja en la que es root solo dentro (sus montajes, sin red, sus PID). Lo pide bubblewrap, y con él glycin (abajo); servirá también para los agentes. El `make defconfig` del capítulo 10 traía los demás espacios de nombres, pero no ese. Además, `02-perfil-d.sh` deja ahora `/etc/profile.d/00-rutas.sh`, con las funciones `pathprepend`, `pathappend` y `pathremove` del `/etc/profile` de BLFS, porque el `rustc.sh` de Rust las usa | ✅ 3 min (`USER_NS` toca medio kernel). Comprobado como usuario normal: `unshare -Ur id -u` da `0`, y dentro de `bwrap --unshare-all` solo existe la interfaz `lo`, sin red. También en `cap10-arranque.sh` |
| Fase B | **La pila de GTK 3**: 22 paquetes, los primeros del plan de Xfce. Entre ellos, **Rust 1.97.1** (en `/opt/rustc`) y cargo-c; cairo, pango, at-spi2-core, gdk-pixbuf, librsvg, **glycin**, Wayland y libxkbcommon (GTK 3 también los pide), **GTK 3.24.52** y los iconos Adwaita y hicolor | ✅ 06-12-2026, **35 min** (Rust, 22). **glycin** es lo nuevo: GTK abre las imágenes con decodificadores escritos en Rust, cada uno en una caja de bubblewrap sin red y sin los archivos del usuario. Leer imágenes es una vía clásica de ataque, así que encaja con un sistema para agentes. gdk-pixbuf se construye dos veces, como manda el libro: antes y después de glycin (`gdk-pixbuf@2`), y la segunda ya enlaza con `libglycin-2`. Cambios sobre el libro, con su porqué en `blfs-paquete.sh`: glycin solo con los decodificadores **image-rs** (PNG, JPEG, GIF, WebP, TIFF…) y **svg**; fuera **HEIF**, porque HEIC es H.265 y tiene patentes, como los códecs de Mesa, y JPEG XL por ahora. **El libro se equivoca con el nombre de la opción:** dice `-D glycin-loaders=`, pero en glycin 2.1.5 la lista va en `-D loaders=`. **Vala sin valadoc**, porque pide Graphviz y se ha dejado fuera. Sin el parche de glycin para Xorg en `/opt` (aquí Xorg va en `/usr`), sin documentación ni tests, y sin los ajustes de GTK para cada usuario (un tema de iconos que no está). Comprobado por SSH, como usuario normal: gdk-pixbuf (compilado sin su lector de PNG) abre un PNG y un SVG a través de glycin, y `gtk3-widget-factory` se dibuja en un Xvfb con el tema Adwaita y sin avisos |

| Fase C, 1.ª parte | **Linux-PAM** (decisión del usuario, 06-12-2026: «fase c con linux pam»). PAM decide quién entra y qué pasa al entrar: cada programa (`login`, `su`, `sshd`, `sudo`, y después polkit y LightDM) ya no mira `/etc/shadow` por su cuenta, sino que sigue sus reglas de `/etc/pam.d/`, hechas de módulos: `pam_unix` (la contraseña), `pam_pwquality` (rechaza las flojas, con el diccionario de cracklib), `pam_limits` y **`pam_systemd`, que registra la sesión en logind**. Paquetes: Linux-PAM 1.7.2, CrackLib y libpwquality; y se reconstruyen con PAM **shadow**, **systemd**, **sudo** y **OpenSSH** (`sudo@2`, `openssh@2`) | ✅ 06-12-2026, 2,5 min. Cambios sobre el libro, con su porqué en `blfs-paquete.sh`: **OpenSSH necesita `--with-pam`** (el libro lo explica aparte, no en el comando); al reconstruirlo no se repiten las líneas de `sshd_config` ni el usuario `sshd`. **shadow conserva lo del capítulo 8 del LFS** que la página de BLFS no trae: nombres de grupo de hasta 32 letras y `useradd -D --gid 999`. **cracklib** añadía al diccionario el nombre de la máquina con `hostname`, y en el chroot ese es el del PC que compila: va «rhizome». De systemd no se ejecutan `daemon-reexec` ni `systemctl --user` (en el chroot no hay systemd en marcha). Comprobado tras reiniciar: SSH entra con clave a través de PAM y **logind da una sesión** al usuario (`/run/user/1000`, `systemd --user` en marcha), que es lo que le faltaba para arrancar X sin ser root; `sudo` autentica por `pam`; root sigue sin entrar por SSH; el sistema, `running`, sin unidades fallidas. Un tropiezo: editar `blfs-paquete.sh` con la compilación en marcha la rompió (bash lee el script a trozos); systemd se volvió a lanzar |
| Fase C, 2.ª parte | **Xfce 4.20**: 58 paquetes, el resto del plan. El escritorio: **xfce4-session** 4.20.4, **Xfwm4** 4.20.0 (el gestor de ventanas), **xfce4-panel** 4.20.8, **Thunar** 4.20.9 (los archivos), **Xfdesktop** 4.20.2 (fondo e iconos del escritorio), xfce4-settings, xfce4-appfinder, xfce4-notifyd, xfce4-power-manager (con UPower), tumbler (miniaturas), **xfce4-terminal** 1.2.0 (con VTE 0.84) y **Mousepad** 0.7.0 (el editor, con corrector: aspell con el diccionario inglés, enchant y gspell). Por debajo: **polkit** 127 (quién puede hacer tareas de administrador desde el escritorio) con su agente polkit-gnome, AccountsService, libnotify, libcanberra con los sonidos de freedesktop, GnuTLS y los temas de iconos | ✅ 06-12-2026, **8 min** de compilación, sin ningún paso de más de un minuto; con la parte de PAM, la fase C entera son 11 min. Cambios sobre el libro, con su porqué en `blfs-paquete.sh`: **json-c añadido**, porque accountsservice lo necesita y su página no lo dice (`--anade accountsservice:json-c`). **accountsservice con `admin_group=wheel`** (el libro pone `adm`) y sin su regla de polkit: los administradores son los de `wheel`, como en la regla por defecto de polkit. **Sin GTK 4** (Xfce 4.20 es GTK 3): vte con `-D gtk4=false` y libnotify con `-D tests=false`; el libro los da como «recomendados», pero meson los exige. **polkit con `-D pam_prefix=/etc/pam.d`**: sin eso deja su fichero de PAM en `/usr/lib/pam.d`, donde el Linux-PAM del libro no mira (se compila sin `vendordir`), y pkexec caería en `other`, que lo deniega todo. Con systemd el libro sí lo hace (`-D pamconfdir=/etc/pam.d`); con polkit se le pasó. Además: GNU which (no la alternativa de dos líneas del libro), enchant sin el ejemplo en `en_GB`, y xfce4-session sin `~/.xinitrc` ni `startx`, porque cómo arranca el escritorio es de la fase D. **Un agujero en `blfs-paquete.sh`, arreglado:** vte y libnotify salieron «OK» sin haberse compilado. `bash -e` no para si falla un comando del medio de una cadena `a && b && c`, y en los dos meson se paró (pedían GTK 4) y el `ninja install && …` siguiente tampoco hizo nada. Ahora se comprueba cómo acaba cada bloque. Se revisaron los logs de todo lo compilado antes y no hubo más casos. Para volver a construir algo marcado como hecho en falso, `REHACER=id,id` en `lfs-aplicar`. Thunar y xfdesktop se rehicieron (`@2`) para que tengan libnotify: los avisos al conectar un USB. Comprobado por SSH, como usuario normal y en un Xvfb: xfce4-session arranca todo (xfwm4, panel, xfdesktop, xfsettingsd, notifyd, power-manager), y Thunar, Mousepad y xfce4-terminal abren sus ventanas. El sistema arranca `running`, sin unidades fallidas |
| Fase D | **El aspecto de Windows 11 y la entrada automática** (lo pidió el usuario el 06-12-2026: que entre solo y que se parezca a Windows 11). 22 paquetes y dos scripts. **LightDM** 1.32.0 con **lightdm-gtk-greeter** 2.0.9 (la pantalla de entrada): el sistema arranca en modo gráfico (`graphical.target`) y **entra solo** como el usuario (`11-entrada-automatica.sh`, con `USUARIO=` al ejecutar). El aspecto (`10-escritorio-w11.sh`), con recetas propias para lo que no está en el libro (`scripts/blfs/propios/`, con su `LEEME.md`): el tema **Fluent** para GTK y xfwm4 (esquinas redondeadas), sus **iconos y cursores**, la letra **Selawik** (la sustituta libre de Segoe UI que publica Microsoft), **Whisker Menu** (el menú Inicio, también con la tecla Windows) y **Docklike** (la barra de tareas: el programa anclado y sus ventanas, en el mismo icono). Arte propio en SVG: el fondo (olas y un rizoma) y el botón de Inicio. Todo va como **valores por defecto del sistema** (`/etc/xdg`): lo ve cualquier usuario, también los que se creen después, y cada uno lo puede cambiar a su gusto | ✅ 06-12-2026, 2 min de compilación (lxml, el que más: 79 s). Cambios sobre el libro, con su porqué en `blfs-paquete.sh`: **GTK-Doc es obligatorio para LightDM**, aunque el libro lo da como opcional: su `autoreconf` llama a `gtkdocize`, y con GTK-Doc vienen nueve paquetes de Python (pygments, hatchling…). **El greeter no está entre las «Additional Downloads»** de la página de LightDM, sino en una sección suya: el extractor lo sacó como un paquete aparte (duplicado, borrado) y su descarga va en `extra_descargas()`. `xfdesktop@3`, con el fondo de Rhizome por defecto. **La entrada automática solo ocurre al arrancar**: al cerrar la sesión sale la pantalla de entrada, y la cuenta, que no tiene contraseña, se quedaría fuera. El grupo **`nopasswdlogin`**, con `pam_succeed_if` en `/etc/pam.d/lightdm` (como en Arch y Ubuntu), la deja entrar sin contraseña solo ahí; `login`, `su`, `sudo` y SSH no cambian. **El panel de Xfce no sabe centrar**: reparte el hueco entre los dos separadores que se estiran, y el grupo del medio quedaba 58 px a la izquierda (la mitad de lo que mide el de la derecha). Lo compensan 15 separadores transparentes de 8 px a la izquierda. Dos paneles superpuestos, que es lo que se suele hacer, no sirven: xfwm4 sube por encima el panel en el que se pulsa. **`DISPLAY` para systemd**: el xinitrc de Xfce no se lo pasa, y `xfce4-notifyd.service` fallaba con «cannot open display». Ahora LightDM usa un envoltorio propio, `/etc/lightdm/Xsession`, que pasa por `/etc/X11/xinit/xinitrc.d/`, donde systemd deja `50-systemd-user.sh`, como en Arch y Fedora. Comprobado tras arrancar: entra solo (sesión en `seat0`), `running`, sin unidades fallidas ni del sistema ni del usuario, y notifyd va como servicio de systemd. En la pantalla: la barra casi blanca (#f3f3f3) con el Inicio y los anclados a 1 px del centro, iconos de 24 px, una rayita azul bajo el programa activo y gris bajo los demás, y Thunar, el menú y la pantalla de entrada con el tema Fluent. Probado también cerrar la sesión y volver a entrar: la pantalla de entrada no tiene casilla de contraseña, y al pulsar «Iniciar sesión» (con XTest, por SSH) se abre una sesión nueva; el registro de PAM lo dice: `requirement "user ingroup nopasswdlogin" was met`. Después, `running` y sin unidades fallidas |

También se arregló `scripts/extraer-blfs.py` (06-12-2026). El HTML del libro corta las líneas largas en cualquier espacio,
también dentro de un enlace (`<a class="ulink"⏎href=…>`), y en esos casos el extractor perdía la descarga o la
dependencia. A glycin le faltaba el parche entre sus «Additional Downloads» y cuatro obligatorias. Al volver a extraerlo
todo, ningún comando cambió: solo las listas de dependencias de la cabecera, en 84 recetas. El orden de construcción no
se vio afectado, porque `dependencias-blfs.py` lee el libro por su cuenta y ya contaba con esos cortes. Se comprobó: la
fase A sale con los mismos 54 paquetes y la B, en el mismo orden.

**Probarlo:** encender la VM. Desde la fase D entra sola en el escritorio, como el usuario. Al cerrar la sesión sale la
pantalla de entrada, y con «Iniciar sesión» se vuelve a entrar sin contraseña. Para ver la pantalla sin la consola de
Hyper-V: `xwd -root` por SSH, con `DISPLAY=:0` y `XAUTHORITY=$HOME/.Xauthority`; la pantalla de entrada es de root y su
autorización está en `/run/lightdm/root/:0`. **Ojo con lo que se lanza por SSH en la pantalla:** la conexión SSH no
tiene `LANG`, así que un programa abierto así sale en inglés. Thunar sale en español porque `thunar` solo le pide una
ventana al Thunar que ya corre en la sesión.

**Desde que hay PAM, al cerrar una sesión se matan sus procesos** (`KillUserProcesses=yes`, lo de serie en systemd):
lo que se deja corriendo desde una conexión SSH, aunque sea con `nohup` o `setsid`, muere al salir. En la fase B no
pasaba porque no había sesiones de logind. Para Rhizome está bien así: lo que tenga que seguir vivo (los agentes) irá
como servicio de systemd, no como resto de una sesión. Si hiciera falta para un usuario, `loginctl enable-linger`.

**La VM, con memoria fija de 4 GB** (06-12-2026). El primer `startxfce4` en la consola de verdad se cerró al segundo
(xfce4-session abortó) y el segundo se quedó en negro. La VM tenía la **memoria dinámica** de Hyper-V activada (mínimo
512 MB): arrancaba con 4 GB, pero Hyper-V le quitaba la que no usaba (`hv_balloon`) y la dejaba en unos 600 MB.
glycin limita la memoria de cada decodificador de imágenes al 80 % de la libre (más el swap libre) menos 200 MB, así que
con la VM encogida el límite se quedaba en 150 MB o en nada. Por eso libwnck no pudo cargar su icono por defecto y
abortó xfce4-session entero (`assertion failed: (base)`, sacado del volcado con `coredumpctl`), y xfwm4 se quedó
esperando a un decodificador atascado al 100 % de CPU. Con memoria fija (`Set-VMMemory -DynamicMemoryEnabled $false`,
ya en `lfs-hyperv.ps1` para las VM nuevas), el escritorio sale en la consola. Para probar glycin no valen
`gdk-pixbuf-csource` ni los generadores de miniaturas, porque gdk-pixbuf no usa la caja en ellos; vale un programa que
abra la imagen con `gdk_pixbuf_new_from_file`.

**Lo siguiente, hacia Xfce con aspecto de Windows 11** (el plan de `dependencias-blfs.py` para `xfce4-session` y compañía
son 129 paquetes; la fase A eran los primeros 54):
- ~~Fase B~~: la pila de GTK 3. Hecha (arriba).
- ~~Fase C~~: Linux-PAM y Xfce. Hecha (arriba; el comando, en el README). Al calcular el orden hacen falta
  `--ignora libnotify:xfce4-notifyd` (libnotify pide un demonio de notificaciones y xfce4-notifyd necesita libnotify
  para compilar, pero lo primero es solo en tiempo de ejecución; sin esa opción, el programa ve un ciclo de
  obligatorias) y `--anade accountsservice:json-c`.
- ~~Fase D~~: el aspecto de Windows 11 y la entrada automática. Hecha (arriba; el comando, en el README). La decisión
  que estaba pendiente la tomó el usuario: entrada automática, sin contraseña.
- **Lo que queda del escritorio:**
  - **swap**: glycin cuenta el swap libre, y un escritorio con 4 GB lo agradece;
  - el **diccionario de aspell en español** (Mousepad solo trae el inglés);
  - la **papelera**: el escritorio la muestra (`show-trash`) y Thunar la usa, pero hace falta **gvfs**, que es quien
    da `trash:///`;
  - **xdg-user-dirs**, para que las carpetas del usuario se llamen Escritorio, Documentos, Descargas… (ahora solo hay
    `Desktop`, en inglés, que crea xfdesktop);
  - el **menú Inicio sale pegado al botón**, a la derecha del centro. En Windows 11 sale centrado sobre la barra.
    Whisker Menu sabe abrirse en el centro de la pantalla (`xfce4-popup-whiskermenu -c`), pero en el centro también
    en vertical, y al pulsar el botón usa siempre la posición del botón (`plugin.cpp`);
  - la **resolución**: la pantalla va a 1024×768 y Hyper-V admite hasta 1920×1200. Está por decidir.

## Decisiones y cambios fuera de esta carpeta

- En el Ubuntu-24.04 de WSL: instalados `bison m4 texinfo qemu-utils`, y `/usr/bin/sh` apunta a bash (antes, dash).
- **WSLg desactivado** (`guiApplications=false` en el `.wslconfig` de Windows, 06-12-2026). Su memoria compartida (`/mnt/shared_memory`, de tipo virtiofs) dejó de contestar a `sync()` desde Windows. Como todas las distros de WSL comparten kernel, cualquier `sync` se colgaba para siempre: el proceso se queda en `request_wait_answer` → `fuse_sync_fs` y no se puede matar. Solo lo arregla `wsl --shutdown`. Sin WSLg, los programas gráficos de Linux no abren ventanas en Windows.
- No se ha apartado `/etc/bash.bashrc` del anfitrión, aunque el libro lo pide en 4.4: los scripts compilan con `env -i` y no lo leen.
- `D:\LFS` (tres carpetas vacías de un primer intento) se puede borrar.
- El intento anterior de LFS (abril de 2026) se quedó en esta carpeta vacía.
- Pendiente: esta carpeta tiene que llamarse RhizomeOS y salir del otro repositorio en el que está anidada. Se moverá cuando el disco del LFS no esté en uso.
