# Linux From Scratch — estado

Empezado el 06-12-2026. Libro: **LFS 13.1, variante systemd** (`libro/`).
Versiones grandes: GCC 16.2.0 · glibc 2.44 · Linux 7.1.8 · systemd 261.2 · binutils 2.47.

## Dónde está cada cosa

| Qué | Dónde |
|---|---|
| El sistema LFS entero | `disco/lfs.vhdx` (VHDX dinámico, máx. 40 GB; dentro, MBR + una partición ext4 con etiqueta `LFS`) |
| Anfitrión que compila | WSL, distro `Ubuntu-24.04` (como root); el disco se monta en `/mnt/lfs` |
| Código fuente de los paquetes | dentro del disco, `/mnt/lfs/sources` |
| Libro (HTML, PDF, wget-list, md5sums) | `libro/` |
| Comandos sacados del libro, uno por sección | `scripts/libro/*.sh` + `scripts/libro/indice.tsv` |
| Logs de cada paquete | `logs/capNN/` · resumen y tiempos en `logs/progreso.tsv` |

`disco/`, `logs/` y `libro/` están en `.gitignore`: no se suben al repositorio.

## Cómo retomarlo

1. **Enganchar el disco** (tras reiniciar el PC; pide permiso de administrador):
   `powershell -ExecutionPolicy Bypass -File scripts\montar-disco.ps1`
2. **Seguir compilando** el capítulo que toque (salta solo lo ya hecho):
   `wsl -d Ubuntu-24.04 -u root -- bash scripts/construir.sh 5` (desde esta carpeta; WSL la ve en `/mnt/c/...`)
3. Si falla un paquete: el final del log sale en pantalla; el log entero está en `logs/capNN/`.
   Al relanzar, empieza por el que falló.

Si se apaga la distro (WSL lo hace cuando nadie la usa), el montaje de `/mnt/lfs` se pierde,
pero los scripts lo vuelven a montar solos.

## Avance

| Capítulo | Qué es | Estado |
|---|---|---|
| 2 | Anfitrión y disco | ✅ Ubuntu-24.04 con bison, m4, texinfo y `/bin/sh`→bash; disco creado y formateado |
| 3 | Descargar paquetes | ✅ 94 archivos verificados por md5 (629 MB). El 404 de lfs-bootscripts es solo de SysV y no hace falta |
| 4 | Carpetas y usuario `lfs` | ✅ `scripts/cap04-preparacion.sh` |
| 5 | Compilador cruzado (binutils, GCC, glibc…) | ✅ 7 min; 1 SBU = 31 s; comprobaciones de cordura de glibc correctas |
| 6 | Herramientas temporales | ✅ 13 min |
| 7 | Entrar en chroot y herramientas extra | ✅ Copia del sistema temporal en `copias/lfs-temp-tools-13.1-systemd.tar.xz` |
| 8 | El sistema de verdad (~80 paquetes) | ⏳ `construir.sh 8`, con tests que no paran la compilación (su código queda en el log). Se paró en 8.23 GMP: el extractor había cogido como comando una nota solo para 32 bits (`ABI=32 ./configure ...`); ya está quitada en `quitar_bloques` |
| 9 | Configuración (red, reloj, consola, locale) | ⬜ hay que decidir hostname, red, zona horaria |
| 10 | fstab, kernel y GRUB | ⬜ |
| 11 | Arrancarlo | ⬜ en Hyper-V (el VHDX tal cual) o VirtualBox (convertido) |

## Objetivos para después del LFS

Decidido el 06-12-2026: **el sistema gráfico será X11**. Con él funcionan Wine y el motor propio.

| Fase | Qué | Notas |
|---|---|---|
| A | Terminar el LFS (cap. 5–11) | El kernel del cap. 10 debe llevar DRM/KMS, evdev, HID y los drivers de vídeo de Hyper-V, VirtualBox y QEMU (hyperv_drm, vmwgfx, virtio-gpu, bochs) |
| B | Base de BLFS | Certificados (make-ca), wget/curl, ICU, OpenSSH para entrar desde Windows |
| C | X11 (BLFS) | Bibliotecas de Xorg, libdrm, Mesa con LLVM (llvmpipe: OpenGL por software en la máquina virtual), servidor Xorg, libinput, xinit, xterm y fuentes |
| C2 | Escritorio con aspecto de Windows 11 | **Xfce** (confirmado por el usuario; BLFS, sobre GTK3) + tema GTK y de ventanas Fluent + iconos estilo Win11 + panel abajo con iconos centrados + Whisker Menu como «Inicio» + fuente Selawik (la libre de Microsoft que imita a Segoe UI) + LightDM para la pantalla de entrada. Temas libres que imitan Win11, nunca archivos de Windows (Segoe UI, fondos, logotipo) |
| D | .NET 10 | Runtime o SDK oficial de Microsoft, más ICU. Ojo: LFS 13.1 trae OpenSSL 4.0, así que hay que comprobar que .NET lo reconoce (si no, OpenSSL 3 al lado) |
| E | Wine | 64 y 32 bits con el modo WoW64, sin multilib. Compilador de PE: el clang del LLVM de la fase C, o mingw-w64 |
| F | Motor gráfico propio | Programa X11 (Xlib/XCB): ventana + teclado/ratón de X11; pinta por software (XShm) u OpenGL (Mesa). Lenguaje por decidir |

## La visión (06-12-2026)

**Un sistema operativo abierto, pensado para agentes y no para humanos.** Hoy los sistemas
se hacen para que una persona entre y teclee comandos; este se diseña para que lo usen máquinas,
y los humanos pasan a supervisar.
Será **código abierto** (licencia por decidir). Se descarta la idea anterior de una capa L2 cerrada.
Hay que conservar tarballs, parches y scripts de construcción, porque son el código fuente correspondiente de las piezas GPL.

**Nombre: Rhizome OS** (elegido el 06-12-2026). Escritorio con aspecto de Windows 11.

**Idiomas:** nada de textos escritos a mano en el código. Todo lo que ve una persona sale de tablas de traducción
(gettext en el sistema). El primer idioma es el inglés y el segundo el español; añadir otro es añadir una tabla.
Lo que leen las máquinas (nombres de herramientas, campos JSON) va siempre en inglés y no se traduce.
Pendiente para el cap. 9: generar el locale `es_ES.UTF-8` (`localedef -i es_ES -f UTF-8 es_ES.UTF-8`) además de los del libro.
Mockup: https://claude.ai/artifact/YK6NeoNaWL57L4nbfyafvw

**El cerebro local (06-12-2026, «la gracia del SO»):** un modelo que corre en la propia máquina, con Ollama
(licencia MIT), basado en **Gemma 4 12B** (`gemma4:12b`, Apache-2.0: se puede redistribuir afinado) y **afinado
para el SO**. Se llamaría `rhizome:12b`. Es el perfil `local` por defecto: el sistema funciona sin internet y sin pagar,
y los modelos grandes de la nube son opcionales.
- Qué aprende: las herramientas MCP del sistema y sus esquemas exactos, las reglas (mínimo permiso, snapshot primero,
  pedir aprobación), convertir un encargo en un agente con sus permisos, y resumir la auditoría. En inglés y español.
- Plan: (0) medir sin entrenar, con prompt + herramientas + documentación del SO y una batería de tareas verificables;
  (1) trayectorias verificadas en un sandbox, generadas con modelos abiertos (Gemma 4 31B/26B), nunca con salidas de
  Claude u OpenAI, porque sus términos lo restringen; (2) LoRA/QLoRA; (3) GGUF → `ollama create rhizome`.
- Hardware: la RTX 4060 (8 GB) va justa para el 12B, y en Hyper-V no hay GPU. Mientras se desarrolla, Ollama corre en
  Windows con la 4060 y la VM lo usa por red. Para equipos sin GPU, `gemma4:e4b`. Para entrenar, una GPU alquilada por horas.

Lo que el usuario quiere que venga de serie para los agentes (pedido el 06-12-2026; nada de esto está instalado todavía):

| Pieza | Qué es | Cómo entra |
|---|---|---|
| Hermes Agent | Harness de agente de Nous Research, licencia MIT | Python, de serie. Opcionales: OpenCode, Aider, OpenHands, Codex CLI y Gemini CLI (abiertos). Claude Code es propietario: instalador, no se redistribuye |
| Lightpanda | Navegador sin pantalla para agentes (AGPL-3.0) | Binario + servicio MCP |
| Firefox | Navegador completo (MPL-2.0) | BLFS, y los agentes lo manejan con WebDriver BiDi |
| Chromium | Chrome abierto (BSD) | Google Chrome no se puede redistribuir: va Chromium, y Chrome con un instalador que lo baja de Google |
| pdfcraft | Herramientas de PDF | Por confirmar cuál: storytold/pdfcraft (Rust, CLI) o PDFCraftTool/pdfcraft (web, MIT). Revisar la licencia |
| Escritorio remoto (RDP, puerto 3389) | xrdp + xorgxrdp (abiertos), para conectarse desde el Escritorio remoto de Windows | **Desactivado de serie**: el servicio no arranca hasta que una persona lo activa en Configuración. Ningún agente puede activarlo. Solo red local o VPN, con fail2ban. Con el mismo xrdp por hv_sock sale la «sesión mejorada» de Hyper-V (portapapeles, resolución): hay que meter `CONFIG_HYPERV_VSOCKETS` en el kernel |
| Herramientas de Kali | nmap, metasploit, sqlmap, hydra, john, hashcat, wireshark, nuclei… | Un contenedor Kali (systemd-nspawn o podman) aislado, que solo ataca objetivos de un «scope» declarado, con aprobación y auditoría. Burp es propietario: no va |

Sin GPU en la máquina virtual, el 3D va por CPU (llvmpipe o el rasterizador del motor). Por eso los juegos de Windows con DirectX no son viables ahí.

## Decisiones y cambios fuera de esta carpeta

- En el Ubuntu-24.04 de WSL: instalados `bison m4 texinfo qemu-utils`, y `/usr/bin/sh` apunta a bash (antes, dash).
- No se ha apartado `/etc/bash.bashrc` del anfitrión, aunque el libro lo pide en 4.4: los scripts compilan con `env -i` y no lo leen.
- `D:\LFS` (tres carpetas vacías de un primer intento) se puede borrar.
- El intento anterior de LFS (abril de 2026) se quedó en esta carpeta vacía.
