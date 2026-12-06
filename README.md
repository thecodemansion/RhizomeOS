# Rhizome OS

*Leer en español: [README.es.md](README.es.md)*

An open-source operating system built for AI agents rather than for people typing commands.
Agents do the work and people supervise.

Rhizome OS is based on [Debian](https://www.debian.org/) 13 "trixie", as Kali is. Anything packaged for Debian runs on it,
and Rhizome adds its own packages from its own apt repository.

> **Status: very early.** The Debian base image is the next step. So far this repository holds an experimental build
> of the base system from source, with [Linux From Scratch](https://www.linuxfromscratch.org/) 13.1 (systemd).
> None of the agent layer described below exists yet: it is the plan.

## The idea

Operating systems are designed for a person who sits down and types. AI agents use them the same way:
- they type into a shell;
- they get either every permission or none;
- nothing they do can be undone;
- API keys sit in environment variables.

Rhizome OS starts from the other end:

- **You delegate, you don't type.** "Every Monday, file the supplier invoices from my mail into the CRM"
  becomes an agent that lives in the system.
- **Everything can be undone.** Every task runs on a filesystem snapshot. A bad run rolls back with one click, or on its own.
- **Permissions per agent**, like apps on a phone. Risky actions ask a person first.
- **A local brain.** A model running on the machine itself (Gemma 4 12B on Ollama, fine-tuned for the OS) lets the system work
  offline and at no cost. Cloud models are optional.
- **Budgets and audit.** Every agent has a spending limit, and every action is logged.

## Planned architecture

| Layer | What it does |
|---|---|
| 0. Base | Debian 13: the Linux kernel with cgroups v2, namespaces, seccomp, Landlock and eBPF, on btrfs |
| 1. Tools | Typed tools for agents (MCP, JSON Schema). The shell stays |
| 2. Agents | Identity, capabilities, sandbox and budget for each agent |
| 3. Undo | Snapshots before every task, and an audit log |
| 4. Models | Models as a system resource: the local model, plus a gateway to Anthropic, OpenAI, Gemini, Groq, Ollama and any OpenAI-compatible endpoint. API keys stay in the gateway; agents never see them |
| 5. People | A supervision desktop that looks like Windows 11 (Xfce with free Fluent-style themes): approvals, activity, undo history |

## Planned to ship with

- **Local model:** `rhizome:12b`, which is Gemma 4 12B (Apache-2.0) fine-tuned for the OS. Machines without a GPU get `gemma4:e4b`.
- **Coding agent:** [Hermes Agent](https://hermes-agent.nousresearch.com/) (MIT).
- **Browsers:**
  - [Lightpanda](https://lightpanda.io/), headless and built for agents;
  - Firefox ESR and Chromium, from Debian.
  - Google Chrome can't be redistributed, so it gets an optional installer.
- **PDF tools:** pdfcraft.
- **Security tools:** about 25 essentials, installed natively by default, as in Kali (no distro inside the distro).
  Most come from Debian's own archive; the rest, such as Metasploit, are packaged in Rhizome's repository.
  - network: nmap, masscan, tcpdump, Wireshark, netcat, socat, arp-scan;
  - web: sqlmap, nikto, ffuf, gobuster, nuclei, ZAP;
  - Wi-Fi: aircrack-ng, hcxdumptool, reaver;
  - passwords: John the Ripper, hashcat, hydra;
  - exploitation: Metasploit, Exploit-DB, Impacket, NetExec, Responder.

  People use them as they would on Kali. Agents get limits from the kernel itself: a firewall rule per agent lets traffic reach only the declared targets, and exploitation needs approval.
- **Packages:** apt.
  - Debian's packages come from Debian's mirrors, unchanged.
  - Rhizome's own packages (the agent layer, Hermes, Lightpanda, the themes, the local model) come from a signed Rhizome repository.
  - Updates go package by package, so nothing needs the whole OS rebuilt, and a btrfs snapshot is taken before every upgrade.
- **Remote desktop:** RDP on port 3389 via xrdp. It is **off by default**, and only a person can turn it on.
- **Windows and .NET programs:** Wine and .NET 10.
- **Graphics:** a graphics engine of its own, running on X11.
- **Languages:** English and Spanish from the first release. Translations use gettext. Machine-facing names (tools, JSON fields) stay in English.

## Progress

| Step | Status |
|---|---|
| Debian 13 base image: btrfs, UEFI with Secure Boot, factory snapshot, boots in Hyper-V (`debian/`, 83 seconds) | ✅ |
| Rhizome apt repository, signed | ⬜ |
| Desktop: X11 and Xfce with a Windows 11 look; xrdp, off | ⬜ |
| `agentd`, the agent layer. First milestone: about 10 MCP tools, sandbox, snapshot and rollback, audit | ⬜ |
| Local model and fine-tuning | ⬜ |
| What ships by default: browsers, Hermes, security tools | ⬜ |
| Wine and .NET 10 | ⬜ |
| Installer and ISO | ⬜ |

Experimental from-scratch variant (LFS):

| Step | Status |
|---|---|
| Chapters 2–4: host, virtual disk, sources (94 files verified) | ✅ |
| Chapters 5–6: cross toolchain and temporary tools | ✅ |
| Chapter 7: chroot and extra tools | ✅ |
| Chapter 8: the real system (82 sections, 132 minutes of building) | ✅ |
| Chapter 9: configuration (hostname `rhizome-????????`, DHCP, English and Spanish) | ✅ |
| Chapter 10: Linux 7.1.8 with the book's options, Hyper-V built in and Landlock first; GRUB (BIOS) | ✅ |
| Chapter 11: first boot in Hyper-V — **Rhizome OS 0.1 "tessera"** booted in 16 seconds, with its own `rhizome-xxxxxxxx` name and DHCP | ✅ |
| After the book (BLFS): bash startup files with `ll` and a prompt that shows where you are; certificates, curl and wget; OpenSSH, keys only and never as root; sudo; an nftables firewall (not in the book) and the kernel rebuilt for it | ✅ |
| BLFS phase A, X11: 54 packages up to `startx` (LLVM 22 with clang, Mesa 26 drawing on the CPU with llvmpipe, Xorg-Server 21.1), in 43 minutes; Spanish keyboard and the Hyper-V screen as the primary GPU | ✅ |
| BLFS phase B, GTK 3: 22 packages (Rust 1.97, cairo, pango, librsvg, GTK 3.24), in 35 minutes. Images open through glycin: decoders written in Rust, each in a bubblewrap sandbox with no network, which needed user namespaces in the kernel | ✅ |
| BLFS phase C, Linux-PAM and Xfce 4.20: PAM with password quality checks, and shadow, systemd, sudo and OpenSSH rebuilt on it; then 58 packages up to the full desktop (xfwm4, panel, Thunar, terminal, Mousepad, polkit), in 11 minutes of building | ✅ |
| BLFS phase D, a Windows 11 look: boots into graphics and logs in by itself (LightDM); the Fluent theme with its icons and cursors, the Selawik font, the Start menu and taskbar centred at the bottom, and original artwork (the wallpaper and the Start button), all as system-wide defaults; 22 packages in 2 minutes | ✅ |

Detailed log and decisions, in Spanish: [ESTADO.md](ESTADO.md).

## The experimental from-scratch variant (LFS)

Before Debian was chosen as the base, the system was being built from source with Linux From Scratch.
That build carries on as an experimental variant: it shows how small the system can get and how every piece fits.
Releases will be Debian-based.

### Building it

The build runs on Windows, inside WSL2. Script names and comments are in Spanish for now.

**Requirements:**
- Windows 10 or 11 with WSL2 and the `Ubuntu-24.04` distro;
- administrator rights, to attach the virtual disk;
- about 45 GB free.

In that Ubuntu, install `bison m4 texinfo qemu-utils` and point `/bin/sh` to bash.

**Steps:**

1. **The book.** Download three files from <https://www.linuxfromscratch.org/lfs/downloads/stable-systemd/> into `libro/`:
   `LFS-BOOK-13.1-NOCHUNKS.html`, `wget-list` and `md5sums`.
2. **The disk.** Run `powershell -ExecutionPolicy Bypass -File scripts\montar-disco.ps1`. It does three things:
   - creates `disco/lfs.vhdx`, a dynamic disk of up to 40 GB;
   - attaches it to WSL;
   - mounts the ext4 partition labelled `LFS` on `/mnt/lfs`.

   It only formats a 40 GB disk that is empty and has no partitions. Run it again after every reboot.
3. **Sources:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap03-fuentes.sh`
4. **Preparation:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap04-preparacion.sh`
5. **Build:** `wsl -d Ubuntu-24.04 -u root -- bash scripts/construir.sh 5`, then the same with `6`, `7` and `8`.
   Finished sections are skipped, so after a failure you fix it and run the same command again.
6. **Configuration (chapter 9):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap09-configuracion.sh`
7. **Kernel and GRUB (chapter 10):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap10-arranque.sh`
8. **The end (chapter 11):** `wsl -d Ubuntu-24.04 -u root -- bash scripts/cap11-fin.sh [codename]`, then
   `powershell -ExecutionPolicy Bypass -File scripts\lfs-hyperv.ps1` to boot it in Hyper-V.
9. **After the book (BLFS):** `powershell -ExecutionPolicy Bypass -File scripts\lfs-aplicar.ps1`, followed by what to
   apply, in order. It shuts the VM down, applies it and boots the VM again, with one UAC prompt. Done so far:
   ```
   scripts/blfs/01-bash-inicio.sh libtasn1 p11-kit make-ca scripts/blfs/02-perfil-d.sh libunistring libidn2 libpsl
   curl wget openssh USUARIO=<user> CLAVE_SSH=@/mnt/c/Users/<user>/.ssh/id_ed25519.pub scripts/blfs/03-usuario.sh
   libmnl libnftnl jansson nftables scripts/blfs/04-kernel-netfilter.sh sudo scripts/blfs/05-sudo.sh
   scripts/blfs/06-cortafuegos.sh
   ```
   and phase A (X11): `scripts/blfs/07-kernel-x11.sh`, the 54 packages this lists, in its order, and
   `scripts/blfs/08-x11-ajustes.sh`:
   ```
   py scripts/dependencias-blfs.py libro/blfs/BLFS-BOOK-13.1-systemd-nochunks.html \
      --hecho libtasn1,p11-kit,make-ca,libunistring,libidn2,libpsl,curl,wget,openssh,libmnl,jansson,sudo,systemd,shadow,dbus,postlfs-config-profile \
      --sin linux-pam --anade mesa:llvm xinit
   ```
   (`--hecho`: already built above, or already in LFS; `--sin linux-pam`: still a pending decision; `--anade mesa:llvm`:
   for Mesa, LLVM is optional, but without it there is no llvmpipe, the fast way to draw on the CPU.)
   To try it: log in as root on the Hyper-V console and type `startx`.

   Phase B (GTK 3): `scripts/blfs/02-perfil-d.sh` again (it now also installs the path functions Rust uses),
   `scripts/blfs/09-kernel-userns.sh` and the first 22 packages of the Xfce plan this lists, with `gdk-pixbuf@2` after
   `glycin` (the book has gdk-pixbuf rebuilt once glycin is there):
   ```
   L=libro/blfs/BLFS-BOOK-13.1-systemd-nochunks.html
   H=libtasn1,p11-kit,make-ca,libunistring,libidn2,libpsl,curl,wget,openssh,libmnl,jansson,sudo,systemd,shadow,dbus,postlfs-config-profile
   A=$(py scripts/dependencias-blfs.py $L --hecho $H --sin linux-pam --anade mesa:llvm xinit 2>/dev/null | cut -f1 | paste -sd,)
   py scripts/dependencias-blfs.py $L --hecho $H,$A \
      --sin linux-pam,gtk4,qt6,cups,pipewire,pulseaudio,gstreamer10,xdg-desktop-portal,xdg-desktop-portal-gtk,xdg-desktop-portal-gnome,xdg-desktop-portal-wlr,xdg-desktop-portal-lxqt,graphviz,xscreensaver,notification-daemon,lxqt-notificationd,libheif,libjxl \
      --anade glycin:librsvg \
      xfce4-session xfce4-terminal xfwm4 xfce4-settings xfce4-appfinder tumbler xfce4-notifyd xfce4-power-manager mousepad
   ```
   (`--sin`: GTK 4 and Qt 6, which Xfce does not use; printing, sound, portals and XScreenSaver, which come later;
   Graphviz, which only draws diagrams for documentation (hence Vala with `--disable-valadoc`); the other two
   notification daemons, since Xfce's is used; **libheif**, because it opens HEIC, which is H.265 and patented; and
   libjxl, optional for now. `--anade glycin:librsvg`: the book's order, librsvg before glycin, which uses it for SVG.)

   Phase C (Linux-PAM and Xfce), in two runs:
   - Linux-PAM and what gets rebuilt with it:
     `linux-pam cracklib libpwquality shadow systemd sudo@2 openssh@2`.
   - The rest, with phase B's command and four changes: `linux-pam` comes out of `--sin`; phase B's packages go into
     `--hecho`; add `--ignora libnotify:xfce4-notifyd`; and add `--anade accountsservice:json-c`. The `--ignora` is
     needed because libnotify asks for a notification daemon, but only at run time. The `--anade`, because
     AccountsService 26.27.3 needs json-c and its page in the book does not say so.

   Phase D (the Windows 11 look and automatic login):
   ```
   lxml itstool pathspec vcs_versioning setuptools_scm pluggy poetry-core tomlkit trove-classifiers hatchling pygments
   gtk-doc libgpg-error libgcrypt lightdm sassc selawik-fonts fluent-gtk-theme fluent-icon-theme
   xfce4-whiskermenu-plugin xfce4-docklike-plugin xfdesktop@3 scripts/blfs/10-escritorio-w11.sh
   USUARIO=<user> scripts/blfs/11-entrada-automatica.sh
   ```
   (GTK-Doc and the nine Python packages before it: the book lists it as optional, but LightDM's `autoreconf` needs
   it. The themes, the font, Whisker Menu and Docklike are not in the book: they are our own recipes, in
   `scripts/blfs/propios/`. `xfdesktop@3`: rebuilt with the Rhizome wallpaper as its default.)

Logs go to `logs/`, and a summary with timings to `logs/progreso.tsv`.
On a 12-thread machine, chapter 5 took 7 minutes and chapter 6 took 13.

### How the build works

The commands are not copied by hand: `scripts/extraer-libro.py` reads the book's HTML and writes one script per section
into `scripts/libro/`, plus an index, `indice.tsv`.

`construir.sh` runs those scripts in the right place:
- as the `lfs` user for chapters 5–6;
- inside the chroot for chapters 7–8.

Each exception has its reason next to it, in `modo_de()`, `quitar_bloques()` and `reemplazos()`. Exceptions are blocks that are not meant to run, interactive steps and placeholders such as the time zone.
Test suites run but don't stop the build; their exit code goes into the log.

BLFS works the same way: `scripts/extraer-blfs.py` writes one script per package into `scripts/blfs/libro/`, with the
book's "Additional Downloads" (patches, bundled packages) in its header, and `blfs-paquete.sh` downloads everything on
the host, checks the MD5 and builds it in the chroot. Its exceptions are in `quitar_bloques()`, `reemplazos()`,
`quitar_extras()` and `despues_de()`, each with its reason. BLFS test suites are not run, because the book leaves them
optional. Instead, each package is checked to work: curl and wget over HTTPS, `sshd -t`, `clang --version`…
Which packages to build, and in what order, comes from the book too: `scripts/dependencias-blfs.py` follows the required
and recommended dependencies backwards from a goal (for example `xinit`) and sorts them. Where recommended dependencies
form a cycle (FreeType and HarfBuzz recommend each other), it breaks the cycle at the recommendation and says so.
What BLFS doesn't have (nftables) gets its own recipe, in the same format, in `scripts/blfs/propios/`. With no MD5 from the
book, the project's GPG signature is verified and the MD5 of the verified file is recorded. A recipe there with the same
id as one from the book replaces it (DejaVu fonts: the book's page has no download).

## Repository layout

```
ESTADO.md                 log and decisions (Spanish)
debian/                   the Debian 13 base image, one script per chapter (D1 to D7)
scripts/                  the experimental LFS variant
  montar-disco.ps1        creates and attaches the virtual disk (Windows, elevated)
  lfs-disco.sh            mounts the LFS partition in WSL
  cap03-fuentes.sh        downloads and verifies the sources (chapter 3)
  cap04-preparacion.sh    directories and the lfs user (chapter 4)
  extraer-libro.py        turns the book's HTML into one script per section
  extraer-blfs.py         the same for the BLFS book: one script per package
  dependencias-blfs.py    what to build for a BLFS goal, and in what order, from the book's dependencies
  construir.sh            builds chapters 5 to 8
  cap09-configuracion.sh  chapter 9, filled in with Rhizome's choices (hostname, DHCP, languages, root)
  cap10-arranque.sh       chapter 10: fstab, kernel configuration and build, GRUB
  cap11-fin.sh            chapter 11: os-release and the Hyper-V KVP daemon
  lfs-hyperv.ps1          first boot in a Hyper-V generation 1 VM (Windows, elevated)
  lfs-aplicar.ps1/.sh     applies BLFS scripts to the finished system: VM off, run in chroot, VM on (one UAC)
  blfs-paquete.sh         downloads and builds one BLFS package inside the system
  blfs/                   after the book, one script per change (01 bash startup files, `ll` = `ls -l`;
                          02 /etc/profile.d; 03 the user who logs in over SSH; 04 kernel for the firewall;
                          05 sudo; 06 the firewall; 07 kernel for X11 and Mesa; 08 Xorg settings;
                          09 kernel with user namespaces, for bubblewrap)
  blfs/libro/             the commands extracted from BLFS, indice.tsv and their license
  blfs/propios/           our own recipes for what BLFS doesn't have (nftables, DejaVu fonts), in the same format
  libro/                  the extracted commands, indice.tsv and their license
```

Some folders are not in git:
- `disco/`, the virtual disks;
- `logs/`;
- `libro/`, the downloaded book;
- `copias/`, backups.

## Licenses

- **Rhizome OS's own code:** the license has not been chosen yet.
- **`scripts/libro/`:** these commands are extracted from *Linux From Scratch*, © 1999–2026 Gerard Beekmans, under the MIT License
  (see [scripts/libro/LICENSE-LFS.txt](scripts/libro/LICENSE-LFS.txt)). The book itself (CC BY-NC-SA 2.0) is not included.
- **`scripts/blfs/libro/`:** the same, from *Beyond Linux From Scratch*, © 1999–2026 The BLFS Development Team, under the MIT
  License (see [scripts/blfs/libro/LICENSE-BLFS.txt](scripts/blfs/libro/LICENSE-BLFS.txt)). The book is not included either.
- **Packages:** every package keeps its own license. Released images will come with the corresponding source code.
- **The desktop:** it imitates the look of Windows 11 with free themes and contains no Microsoft files or logos.
- Debian is a registered trademark of Software in the Public Interest, Inc. Rhizome OS is not affiliated with the Debian project.
- Linux® is a registered trademark of Linus Torvalds.

## Contact

contacto@myaconsulting.tech
