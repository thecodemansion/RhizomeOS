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
| Herramientas de seguridad, «como Kali» | Unas 25, nativas y de serie; nada de un Kali dentro (descartado por el usuario: «una chapuza como una catedral»). Red: nmap, masscan, tcpdump, Wireshark, netcat, socat, arp-scan. Web: sqlmap, nikto, ffuf, gobuster, nuclei, ZAP. Wifi: aircrack-ng, hcxdumptool/hcxtools, reaver. Contraseñas: john, hashcat, hydra, SecLists. Explotación/AD: Metasploit, Exploit-DB, Impacket, NetExec, Responder | Las que tenga Debian, de Debian; el resto (Metasploit, por ejemplo), en el repositorio propio. La persona las usa como en Kali. Los agentes, con límites del kernel: su cgroup, una regla nftables que solo deja salir a los objetivos declarados, Landlock y CAP_NET_RAW solo en ese servicio. Burp es propietario: va ZAP. Wifi: en Hyper-V no hay wifi ni USB |

Sin GPU en la máquina virtual, el 3D va por CPU (llvmpipe). Por eso los juegos de Windows con DirectX no son viables ahí.

## Variante experimental: Linux From Scratch

Libro **LFS 13.1, variante systemd** (`libro/`): GCC 16.2.0 · glibc 2.44 · Linux 7.1.8 · systemd 261.2 · binutils 2.47.
Se termina para aprender y como variante «from scratch». Su plan de BLFS queda aparcado.

| Qué | Dónde |
|---|---|
| El sistema LFS entero | `disco/lfs.vhdx` (VHDX dinámico, máx. 40 GB; MBR + una partición ext4 con etiqueta `LFS`) |
| Anfitrión que compila | WSL, distro `Ubuntu-24.04` (como root); el disco se monta en `/mnt/lfs` |
| Código fuente de los paquetes | dentro del disco, `/mnt/lfs/sources` |
| Libro (HTML, PDF, wget-list, md5sums) | `libro/` |
| Comandos sacados del libro, uno por sección | `scripts/libro/*.sh` + `scripts/libro/indice.tsv` |
| Logs de cada paquete | `logs/capNN/` · resumen y tiempos en `logs/progreso.tsv` |

`disco/`, `logs/`, `libro/` y `copias/` están en `.gitignore`.

**Entrar en el sistema:** Administrador de Hyper-V → «Rhizome LFS» → Conectar. Usuario `root`, contraseña `toor`:
pide cambiarla al entrar. Teclado español.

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

Cada cambio es un script en `scripts/blfs/` que se ejecuta **dentro** del LFS. Se aplica con la máquina encendida o
apagada, de una vez y con un solo UAC:
`powershell -ExecutionPolicy Bypass -File scripts\lfs-aplicar.ps1 scripts/blfs/NN-algo.sh`. El script apaga la VM de
forma ordenada, engancha el disco a WSL, ejecuta el cambio con `scripts/lfs-aplicar.sh` (logs en `logs/blfs/`), suelta
el disco y vuelve a arrancarla. Si algo falla, la VM se queda apagada.

| # | Qué | Estado |
|---|---|---|
| 01 | «The Bash Shell Startup Files»: `/etc/bashrc` con **`alias ll='ls -l'`** (lo pidió el usuario), `~/.bash_profile` → `~/.bashrc` → `/etc/bashrc` en `/etc/skel` y en `/root` | ✅ 06-12-2026. En Debian va en `/etc/bash.bashrc` (`debian/d4-configuracion.sh`) |

## Decisiones y cambios fuera de esta carpeta

- En el Ubuntu-24.04 de WSL: instalados `bison m4 texinfo qemu-utils`, y `/usr/bin/sh` apunta a bash (antes, dash).
- **WSLg desactivado** (`guiApplications=false` en el `.wslconfig` de Windows, 06-12-2026). Su memoria compartida (`/mnt/shared_memory`, de tipo virtiofs) dejó de contestar a `sync()` desde Windows. Como todas las distros de WSL comparten kernel, cualquier `sync` se colgaba para siempre: el proceso se queda en `request_wait_answer` → `fuse_sync_fs` y no se puede matar. Solo lo arregla `wsl --shutdown`. Sin WSLg, los programas gráficos de Linux no abren ventanas en Windows.
- No se ha apartado `/etc/bash.bashrc` del anfitrión, aunque el libro lo pide en 4.4: los scripts compilan con `env -i` y no lo leen.
- `D:\LFS` (tres carpetas vacías de un primer intento) se puede borrar.
- El intento anterior de LFS (abril de 2026) se quedó en esta carpeta vacía.
- Pendiente: esta carpeta tiene que llamarse RhizomeOS y salir del otro repositorio en el que está anidada. Se moverá cuando el disco del LFS no esté en uso.
