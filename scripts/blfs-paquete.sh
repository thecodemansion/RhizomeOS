#!/bin/bash
# Construye UN paquete de BLFS dentro del LFS ya terminado, con los comandos sacados del libro
# (scripts/blfs/libro/<id>.sh, que escribe scripts/extraer-blfs.py). Es el «construir.sh» de BLFS.
# Los paquetes que el libro no trae tienen receta propia, con el mismo formato, en scripts/blfs/propios/.
# Lo llama scripts/lfs-aplicar.sh con el disco ya montado en /mnt/lfs y los sistemas de archivos
# virtuales del kernel también (/dev, /proc, /sys, /run).
#
#   1. Descarga el paquete DESDE EL ANFITRIÓN (el LFS no tuvo curl ni wget hasta el paso 1 de BLFS)
#      a $LFS/sources/blfs/ y comprueba su MD5 con el que da el libro. También las «Additional Downloads»
#      de la receta (líneas «# extra:»: parches y paquetes que se construyen dentro de este), menos las
#      que dice quitar_extras(), y las de extra_descargas().
#   2. Escribe el script de construcción: cargar /etc/profile.d (como haría una sesión: ahí deja Xorg
#      XORG_PREFIX y XORG_CONFIG), descomprimir, entrar en la carpeta, los bloques del libro (menos los
#      que dice quitar_bloques(), con su porqué, y con los cambios de reemplazos()), lo de despues_de()
#      y borrar la carpeta. Si el paquete no es un archivo sino varios que se bajan dentro (las Xorg
#      Libraries: su «descarga» es una carpeta de la web) o nada, se trabaja en una carpeta vacía.
#   3. Lo ejecuta en el chroot. BLFS separa lo que se teclea como usuario normal de lo que se teclea
#      como root; dentro del chroot todo corre como root, igual que el capítulo 8 del LFS.
#
# Los tests: en BLFS no van en un bloque sino en el texto («To test the results, issue: make check»)
# y son opcionales; no se pasan. En su lugar, despues_de() prueba que lo instalado funciona.
#
# Hecho: $LFS/sources/.hecho/blfs-<id> ; al relanzar, el paquete se salta, salvo si está en REHACER=id,id
# (la marca puede mentir: vte y libnotify la tuvieron con meson parado, antes de comprobar cada bloque).
# Uso (como root en WSL, con todo montado): blfs-paquete.sh <id>
#      SECO=1 blfs-paquete.sh <id>   -> solo escribe el script de construcción en /tmp/blfs-seco/ para
#                                       revisarlo; no hace falta el disco y no descarga ni ejecuta nada
# Reconstruir: <id>@N (p. ej. gdk-pixbuf@2) usa la receta de <id> y tiene su propia marca de hecho y su log.
# El libro lo pide a veces: gdk-pixbuf se construye antes que glycin y, cuando glycin está, otra vez para usarlo.
set -uo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
CATALOGOS="$AQUI/scripts/blfs/propios $AQUI/scripts/blfs/libro"   # una receta propia manda sobre la del libro
FUENTES=$LFS/sources/blfs
NPROC=$(nproc)
ID=${1:?Uso: blfs-paquete.sh <id> (uno de scripts/blfs/libro/indice.tsv o scripts/blfs/propios/indice.tsv)}
BASE=${ID%@*}      # la receta: gdk-pixbuf@2 -> gdk-pixbuf
SECO=${SECO:-}

# ---------------------------------------------------------------------------------------
# ¿Está ya Linux-PAM? (fase C, 06-12-2026). Hasta entonces, sudo y OpenSSH se construyeron sin él; con él, se
# reconstruyen (sudo@2, openssh@2) con sus bloques de PAM. En SECO no hay disco: PAM=1 hace como si estuviera.
con_pam() { [ -n "${PAM:-}" ] || [ -e "$LFS/sources/.hecho/blfs-linux-pam" ]; }

# Bloques del libro que no se ejecutan
quitar_bloques() {
    case $1 in
        make-ca) echo 5 6 7 ;;    # 5 y 6 son ejemplos: añadir las raíces de CAcert y desconfiar de una CA
                                  #   inventada («Makebelieve»); 7 es el «export» para la sesión de quien
                                  #   teclea: el 8 lo deja para siempre en /etc/profile.d/
        openssh)                  # 5: ssh-keygen y ssh-copy-id se hacen en el ordenador CLIENTE, no aquí
                                  #   (la clave del usuario la pone scripts/blfs/03-usuario.sh);
                                  # 7: PAM, solo si ya está Linux-PAM;
                                  # 8: «make install-sshd» va en la carpeta de blfs-systemd-units: despues_de()
                                  # Al reconstruir (openssh@2), también el 1 (el usuario sshd ya existe) y el 4 y el 6:
                                  #   sus líneas ya están en sshd_config y se repetirían
            local q="5 8"; con_pam || q="$q 7"; [ "$ID" = openssh ] || q="$q 1 4 6"; echo $q ;;
        sudo)    con_pam || echo 5 ;;  # 5: /etc/pam.d/sudo, solo si hay Linux-PAM (sin él, sudo mira /etc/shadow)
        # --- X11 (fase A) ---
        # La documentación se queda fuera cuando pide herramientas que no hay (Doxygen, Sphinx, Gi-DocGen) o
        # una descarga más; los tests, como siempre. Lo que queda es lo que construye e instala.
        freetype2)   echo 1 4 ;;  # la documentación (otra descarga)
        icu)         echo 1 2 ;;  # ejemplos de texto: «ldd <programa>», «readelf <programa>»
        libxml2)     echo 3 4 5 ;;  # 3: documentación (Doxygen); 4 y 5: tests
        docbook-xsl) echo 2 4 6 ;;  # 2 y 4: documentación (otra descarga); 6: ejemplo con <version>
        glib2)       echo 8 ;;    # documentación (Gi-DocGen)
        libuv)       echo 2 4 ;;  # la página de manual (Sphinx)
        graphite2)   echo 5 7 ;;  # documentación (Doxygen, asciidoc)
        fontconfig)  echo 3 ;;    # copia la documentación que --disable-docs no ha generado
        xorg-env)    echo 3 6 7 8 9 10 11 ;;  # 3: solo para zsh; 6-11: solo si XORG_PREFIX no es /usr
        # Las tres colecciones de Xorg: 4 en las librerías, ver el resultado de los tests; «bash -e» y «exit»
        # abren y cierran un shell al teclear (aquí el script ya corre con -e); el 8 de las librerías,
        # enlaces que solo hacen falta si XORG_PREFIX no es /usr
        xorg7-lib)   echo 4 5 7 8 ;;
        xorg7-app)   echo 4 6 ;;
        xorg7-font)  echo 4 6 ;;
        llvm)        echo 6 ;;    # tests (necesitan una sesión de systemd --user)
        mesa)        echo 1 4 6 ;;  # 1: «lspci», para ver qué tarjeta hay; 4: tests; 6: documentación
        libinput)    echo 3 ;;    # documentación
        # --- GTK 3 (fase B) ---
        gdk-pixbuf)  echo 2 ;;    # documentación (Gi-DocGen)
        pango)       echo 3 ;;    # documentación (Gi-DocGen); el 2, las páginas de manual, sí: docutils ya está
        rust)        echo 4 5 6 ;;  # tests
        librsvg)     echo 3 ;;    # tests
        gtk3)        echo 5 6 ;;  # ~/.config/gtk-3.0 de quien teclea: el tema de iconos (oxygen, que no está), la
                                  #   letra y flechas en las barras de desplazamiento. Son gustos de cada usuario;
                                  #   el aspecto del sistema llega en la fase D
        glycin)      echo 1 4 ;;  # 1: solo si Xorg va en /opt (aquí va en /usr); 4: documentación (Gi-DocGen)
        # --- Linux-PAM y Xfce (fase C) ---
        linux-pam)   echo 3 4 6 ;;  # 3 y 4: el /etc/pam.d/other provisional para los tests, y quitarlo; 6: la
                                    #   documentación (otra descarga)
        cracklib)    echo 4 5 ;;  # tests
        systemd)     echo 6 8 ;;  # 6: «systemctl daemon-reexec», y en el chroot systemd no está en marcha (lo hace
                                  #   el reinicio); 8: «systemctl --user», para la sesión de quien teclea
        libnotify)   echo 2 ;;    # documentación (gtk-doc)
        vte)         echo 2 ;;    # documentación (Gi-DocGen)
        alsa-lib)    echo 2 4 ;;  # documentación (Doxygen)
        libusb)      echo 2 4 ;;  # documentación (Doxygen)
        fmt)         echo 2 ;;    # tests
        enchant)     echo 3 ;;    # un ejemplo con el diccionario en_GB, que no está
        which)       echo 3 ;;    # la alternativa del libro a GNU which (un script de dos líneas): se queda GNU which
        json-c)      echo 2 4 ;;  # documentación (Doxygen)
        accountsservice) echo 5 ;;  # una regla de polkit que hace administradores a los del grupo adm. Aquí lo son
                                    #   los de wheel, que es lo que ya dice la regla por defecto de polkit (reemplazos)
        xfce4-notifyd) echo 3 ;;  # arranca el demonio y manda una notificación: es para probarlo en una sesión
        xfce4-session) echo 4 5 ;;  # ~/.xinitrc y startx de quien teclea: cómo arranca el escritorio es de la fase D
        polkit)      [ "$ID" = polkit ] || echo 1 ;;  # al reconstruir (polkit@2), el usuario polkitd ya existe y useradd fallaría
        # --- LightDM y el aspecto (fase D) ---
        lightdm)     echo 6 7 ;;  # 6: el enlace a /opt/xorg/bin/Xorg, solo si Xorg va en /opt (aquí va en /usr, y /usr/bin/X
                                  #   ya apunta a Xorg); 7: «make install-lightdm» va en la carpeta de blfs-systemd-units:
                                  #   despues_de()
        # Tests: los de los módulos de Python bajan cosas de internet a un entorno virtual (pytest y sus extensiones)
        vcs_versioning|setuptools_scm|poetry-core|tomlkit|pygments) echo 3 ;;
        gtk-doc)     echo 3 ;;    # tests
    esac
}

# Cambios en los comandos del libro: expresiones de sed sobre el script de construcción
reemplazos() {
    case $1 in
        # XORG_PREFIX: dónde va Xorg. /usr, como el resto del sistema (el libro deja elegir /opt/xorg)
        xorg-env) echo 's|<PREFIX>|/usr|' ;;
        # Mesa. Lo que el libro deja elegir, para esta máquina:
        #   platforms=x11            el libro: «si no vas a usar GNOME o KDE, probablemente solo x11»
        #   gallium-drivers=...      Hyper-V no da 3D: el dibujo lo hace la CPU, con llvmpipe (rápido, usa
        #                            LLVM) o softpipe (de reserva); virgl y svga, las tarjetas virtuales de
        #                            QEMU y VMware. «auto» compilaría también las de AMD, Intel y NVIDIA, que aquí
        #                            no hay e iris pediría más paquetes: se añadirán cuando Rhizome vaya a hierro
        #   vulkan-drivers=""        sin Vulkan: el libro lo indica si no se instala Vulkan-Loader
        #   sin video-codecs=all     el libro avisa: los códecs con patentes (H.264, H.265, VC-1), «pregunta
        #                            a tu abogado si vas a distribuirlo». Rhizome se distribuye: fuera
        mesa) cat << 'EOF'
s|-D platforms=x11,wayland|-D platforms=x11|
s|-D gallium-drivers=auto|-D gallium-drivers=llvmpipe,softpipe,virgl,svga|
s|-D vulkan-drivers=auto|-D vulkan-drivers=""|
/-D video-codecs=all/d
EOF
        ;;
        # Rust: el bloque 8 mueve el autocompletado de cargo a la carpeta de bash-completion, y si esa carpeta no
        # existiera, «mv» lo dejaría con el nombre «completions». Se crea antes, por si acaso
        rust) echo '/^mv -v \/etc\/bash_completion.d\/cargo/i install -vdm755 /usr/share/bash-completion/completions' ;;
        # Vala sin valadoc (el que genera la documentación de las librerías hechas en Vala): pide Graphviz, que se deja
        # fuera (--sin graphviz: solo dibuja diagramas para documentación). El libro: «--disable-valadoc: This option
        # is required if Graphviz is not installed»
        vala) echo 's|^./configure --prefix=/usr &&$|./configure --prefix=/usr --disable-valadoc \&\&|' ;;
        # glycin: qué decodificadores. Por defecto, heif, image-rs, jxl y svg; el libro deja quitar los que no tengan su
        # dependencia. Van image-rs (PNG, JPEG, GIF, WebP, TIFF, BMP, ICO...) y svg (con librsvg). Fuera heif (HEIC es
        # H.265, con patentes: --sin libheif) y jxl (JPEG XL; libjxl, opcional por ahora).
        # Ojo: el libro llama a la opción «-D glycin-loaders=...», pero en glycin 2.1.5 esa es un sí/no (compilar
        # decodificadores o no) y la lista va en «loaders» (meson_options.txt)
        glycin) echo 's|-D libglycin-gtk4=false \\$|-D libglycin-gtk4=false -D loaders=glycin-image-rs,glycin-svg \\|' ;;
        # --- Linux-PAM y Xfce (fase C) ---
        # OpenSSH no usa PAM aunque esté instalado: hay que pedírselo con --with-pam (el libro lo explica en «Command
        # Explanations», no en el comando). Solo cuando ya está Linux-PAM
        openssh) con_pam && echo 's|--with-pid-dir=/run |--with-pid-dir=/run --with-pam |' ;;
        # shadow: lo que el capítulo 8 del LFS le puso y la página de BLFS no trae: nombres de grupo de hasta 32
        # letras (por defecto, 16). Los grupos de los agentes podrán tener nombres largos
        shadow) echo 's|--with-{b,yes}crypt &&$|--with-{b,yes}crypt --with-group-name-max-length=32 \&\&|' ;;
        # cracklib: el diccionario de palabras prohibidas como contraseña añade el nombre de la máquina. En el chroot,
        # «hostname» da el del PC que compila (WSL usa el de Windows), no el del LFS: se pone «rhizome», la parte fija
        # del nombre de Rhizome (rhizome-xxxxxxxx)
        cracklib) echo 's|echo $(hostname) >>|echo rhizome >>|' ;;
        # accountsservice: el grupo de los administradores. El libro pone adm; en Rhizome son los de wheel (los que
        # usan sudo), como en la regla por defecto de polkit. Los agentes no estarán en wheel
        accountsservice) echo 's|-D admin_group=adm|-D admin_group=wheel|' ;;
        # Sin GTK 4 (Rhizome se queda en GTK 3, el de Xfce 4.20). libnotify solo lo quiere para sus programas de
        # prueba (meson.build: required: get_option('tests')), y vte compila su widget para GTK 3 y para GTK 4 si no se
        # le dice otra cosa (meson_options.txt). El libro los da como «recomendados», pero meson los exige
        libnotify) echo 's|-D man=false        \\$|-D man=false -D tests=false \\|' ;;
        vte) echo 's|^meson setup --prefix=/usr --buildtype=release .. &&$|meson setup --prefix=/usr --buildtype=release -D gtk4=false .. \&\&|' ;;
        # polkit deja su fichero de PAM en /usr/lib/pam.d (la carpeta «del fabricante»), pero el Linux-PAM del libro se
        # compila sin vendordir y solo lee /etc/pam.d: pkexec caería en «other», que lo deniega todo. Como hace el libro
        # con systemd (-D pamconfdir=/etc/pam.d), se manda a /etc/pam.d
        polkit) con_pam && echo 's|-D session_tracking=logind \\$|-D session_tracking=logind -D pam_prefix=/etc/pam.d \\|' ;;
        # --- LightDM y el aspecto (fase D) ---
        # El fondo de escritorio por defecto: el de Rhizome (lo deja scripts/blfs/10-escritorio-w11.sh). xfdesktop guarda el
        # fondo de cada usuario por nombre de monitor (monitorVirtual-1, monitorHDMI-1...), que no se sabe de antemano; el
        # que se le da al compilar vale para todos los usuarios y todos los monitores mientras nadie elija otro. Es como lo
        # hacen las distribuciones. Se reconstruye para esto: xfdesktop@3
        xfdesktop) echo 's|^./configure --prefix=/usr &&$|./configure --prefix=/usr --with-default-backdrop-filename=/usr/share/backgrounds/rhizome/rhizome.svg \&\&|' ;;
    esac
}

# Additional Downloads de la receta que no hacen falta (por un trozo de su URL; con «$» al final, por cómo acaba):
# las de bloques que se quitan
quitar_extras() {
    case $1 in
        freetype2)   echo freetype-doc ;;
        libxml2)     echo xmlts ;;            # los tests de conformidad del W3C
        docbook-xsl) echo docbook-xsl-doc ;;
        glycin)      echo xorg_prefix ;;      # el parche del bloque 1
        linux-pam)   echo docs ;;             # la documentación del bloque 6
        cracklib)    echo skullsecurity ;;    # no es un archivo, sino una página web con más listas de contraseñas
        aspell)      echo 'aspell/dict$' ;;   # el enlace a la carpeta de diccionarios (no es un archivo); el
                                              #   diccionario en inglés, que está dentro, sí se baja
    esac
}

# Descargas que el paquete necesita además de la suya y de las de la receta: "URL MD5"
extra_descargas() {
    case $1 in
        # El libro no da el MD5 de este; es el de la copia descargada el 06-12-2026
        openssh) echo "https://www.linuxfromscratch.org/blfs/downloads/13.1-systemd/blfs-systemd-units-20251204.tar.xz 5e36b19bcc9a817051a88c4167b51030" ;;
        # El greeter (la pantalla de entrada) se construye dentro de LightDM (bloques 4 y 5), pero el libro lo da en su
        # sección, no en las «Additional Downloads», y el extractor no lo ve. Su MD5 sí es el del libro
        lightdm) echo "https://github.com/Xubuntu/lightdm-gtk-greeter/releases/download/lightdm-gtk-greeter-2.0.9/lightdm-gtk-greeter-2.0.9.tar.gz 35752d730f39293c2bbe884ef6963830"
                 echo "https://www.linuxfromscratch.org/blfs/downloads/13.1-systemd/blfs-systemd-units-20251204.tar.xz 5e36b19bcc9a817051a88c4167b51030" ;;
    esac
}

# Lo que se añade al final, todavía dentro de la carpeta del paquete: pasos aparte y comprobaciones
despues_de() {
    case $1 in
        make-ca) cat << 'EOF'
echo "== Comprobación: el almacén de certificados"
echo "  certificados en /etc/ssl/certs: $(ls /etc/ssl/certs/*.pem | wc -l)"
echo "  paquete para OpenSSL/curl: $(grep -c 'BEGIN CERTIFICATE' /etc/pki/tls/certs/ca-bundle.crt) raíces en ca-bundle.crt"
echo "  temporizador semanal: $(systemctl is-enabled update-pki.timer)"
EOF
        ;;
        # --- X11 (fase A) ---
        xorg-env) cat << 'EOF'
# Como con sudo: el bloque 5 crea /etc/sudoers.d/xorg con «cat >» (644) y visudo -c exige 440
chmod 440 /etc/sudoers.d/xorg
echo "== Comprobación"
cat /etc/profile.d/xorg.sh | sed 's/^/  /'
visudo -c
EOF
        ;;
        glib2) cat << 'EOF'
echo "== Comprobación"
echo "  glib $(pkg-config --modversion glib-2.0), gobject-introspection $(pkg-config --modversion gobject-introspection-1.0)"
EOF
        ;;
        cmake) echo 'cmake --version | head -1' ;;
        llvm) cat << 'EOF'
echo "== Comprobación"
clang --version | head -1
echo "  llvm-config $(llvm-config --version), destinos: $(llvm-config --targets-built)"
EOF
        ;;
        xorg7-lib) echo 'echo "  libX11 $(pkg-config --modversion x11), libXext $(pkg-config --modversion xext)"' ;;
        mesa) cat << 'EOF'
echo "== Comprobación"
echo "  gl $(pkg-config --modversion gl), egl $(pkg-config --modversion egl), gbm $(pkg-config --modversion gbm)"
ls /usr/lib/dri/ | sed 's/^/  dri: /'
EOF
        ;;
        xorg-server) echo 'Xorg -version 2>&1 | grep -E "X.Org X Server|Build" | sed "s/^/  /"' ;;
        dejavu-fonts) echo 'echo "  fuentes que ve fontconfig: $(fc-list | wc -l); Monospace es: $(fc-match Monospace)"' ;;
        xinit) echo 'ls -l /usr/bin/startx /usr/bin/xinit /etc/X11/app-defaults/xinitrc | sed "s/^/  /"' ;;
        # --- GTK 3 (fase B) ---
        bubblewrap) echo 'bwrap --version | sed "s/^/  /"' ;;
        rust) cat << 'EOF'
echo "== Comprobación (el bloque 11 ya ha puesto /opt/rustc/bin en el PATH)"
rustc --version | sed 's/^/  /'
cargo --version | sed 's/^/  /'
EOF
        ;;
        cargo-c) echo 'ls /usr/bin/cargo-c* | sed "s/^/  /"' ;;
        librsvg) echo 'rsvg-convert --version | sed "s/^/  /"' ;;
        glycin) cat << 'EOF'
echo "== Comprobación: glycin y sus decodificadores (cada uno se ejecuta dentro de una caja de bubblewrap)"
echo "  glycin-2 $(pkg-config --modversion glycin-2)"
find /usr/libexec/glycin-loaders -type f | sed 's/^/  /'
EOF
        ;;
        # La segunda vez de gdk-pixbuf (gdk-pixbuf@2): ahora tiene que abrir las imágenes con glycin
        gdk-pixbuf@2) cat << 'EOF'
echo "== Comprobación: gdk-pixbuf enlazado con glycin"
ldd /usr/lib/libgdk_pixbuf-2.0.so | grep glycin | sed 's/^/  /'
ldd /usr/lib/libgdk_pixbuf-2.0.so | grep -q glycin || { echo "  gdk-pixbuf NO usa glycin"; exit 1; }
EOF
        ;;
        gtk3) echo 'echo "  gtk+-3.0 $(pkg-config --modversion gtk+-3.0), para: $(pkg-config --variable=targets gtk+-3.0)"' ;;
        curl) cat << 'EOF'
echo "== Comprobación: curl por HTTPS, verificando el certificado con el almacén nuevo"
curl -sS -o /dev/null -w '  %{http_code} %{url_effective} (TLS verificado)\n' https://www.linuxfromscratch.org/
curl --version | head -1
EOF
        ;;
        wget) cat << 'EOF'
echo "== Comprobación: wget por HTTPS"
wget -q -O /dev/null https://www.kernel.org/ && echo "  https://www.kernel.org/: descargado y verificado"
wget --version | head -1
EOF
        ;;
        nftables) cat << 'EOF'
echo "== Comprobación"
nft -V | sed 's/^/  /'
echo "  unidad: $(ls /usr/lib/systemd/system/nftables.service)"
EOF
        ;;
        sudo|sudo@*) cat << 'EOF'
# El bloque 4 del libro crea 00-sudo con «cat >», que lo deja en 644. sudo lo acepta (solo rechaza lo que otros
# pueden escribir), pero lo correcto para sudoers es 440, solo lectura, y «visudo -c» lo exige.
chmod 440 /etc/sudoers.d/00-sudo
echo "== Comprobación"
sudo -V | head -1
sudo -V | grep -i 'authentication methods' | sed 's/^/  /'
visudo -c
EOF
        ;;
        openssh|openssh@*) cat << 'EOF'
echo "== La unidad de systemd del libro (blfs-systemd-units): sshd.service, activada"
cd /sources/blfs
U=blfs-systemd-units-20251204
rm -rf $U; tar -xf $U.tar.xz; cd $U
make install-sshd
cd /sources/blfs && rm -rf $U
echo "== Comprobación"
sshd -t && echo "  sshd -t: la configuración es correcta"
echo "  sshd.service: $(systemctl is-enabled sshd.service)"
grep -E '^(PermitRootLogin|PasswordAuthentication|KbdInteractiveAuthentication|UsePAM)' /etc/ssh/sshd_config | sed 's/^/  /'
ssh -V
EOF
        ;;
        # --- Linux-PAM y Xfce (fase C) ---
        linux-pam) cat << 'EOF'
echo "== Comprobación"
echo "  módulos de PAM en /usr/lib/security: $(ls /usr/lib/security/pam_*.so | wc -l)"
ls /etc/pam.d | sed 's|^|  /etc/pam.d/|'
EOF
        ;;
        shadow) cat << 'EOF'
# Lo que hizo el capítulo 8 del LFS (8.30) tras instalar shadow, por si «make install» lo ha pisado: los usuarios
# nuevos van al grupo «users» (999) y sin buzón de correo
useradd -D --gid 999
sed -i '/MAIL/s/yes/no/' /etc/default/useradd
echo "== Comprobación: login, su y passwd usan PAM"
for p in /usr/bin/login /usr/bin/su /usr/bin/passwd; do
    if ldd $p | grep -q libpam; then echo "  $p: con PAM"; else echo "  $p: SIN PAM"; exit 1; fi
done
grep -E '^(GROUP|CREATE_MAIL_SPOOL)=' /etc/default/useradd | sed 's/^/  /'
EOF
        ;;
        polkit|polkit@*) cat << 'EOF'
echo "== Comprobación: quién es administrador para polkit, y su PAM"
pkaction --version | sed 's/^/  /'
grep -h 'unix-group' /usr/share/polkit-1/rules.d/*.rules /etc/polkit-1/rules.d/*.rules 2>/dev/null | sed 's/^/  /'
if [ -e /usr/lib/libpam.so ]; then
    # el de la primera vez (en /usr/lib/pam.d, donde PAM no mira) sobra
    rm -fv /usr/lib/pam.d/polkit-1; rmdir -v /usr/lib/pam.d 2>/dev/null || true
    [ -e /etc/pam.d/polkit-1 ] || { echo "  FALTA /etc/pam.d/polkit-1: pkexec no podría autenticar"; exit 1; }
    sed 's/^/  /' /etc/pam.d/polkit-1
fi
EOF
        ;;
        libnotify) echo 'echo "== Comprobación"; notify-send --version | sed "s/^/  /"; test -e /usr/lib/libnotify.so' ;;
        vte) echo 'echo "== Comprobación"; echo "  vte-2.91 $(pkg-config --modversion vte-2.91)"; test -e /usr/lib/libvte-2.91.so' ;;
        xfce4-session) echo 'xfce4-session --version | head -1 | sed "s/^/  /"; ls -l /usr/bin/startxfce4 | sed "s/^/  /"' ;;
        systemd) cat << 'EOF'
echo "== Comprobación: las sesiones de logind por PAM"
ls /usr/lib/security/pam_systemd.so | sed 's/^/  /'
grep pam_systemd /etc/pam.d/system-session | sed 's/^/  /'
EOF
        ;;
        # --- LightDM y el aspecto (fase D) ---
        lxml) echo 'python3 -c "import lxml.etree as e; print(\"  lxml\", e.__version__)"' ;;
        itstool) echo 'itstool --version | sed "s/^/  /"' ;;
        hatchling) echo 'python3 -c "import hatchling, pathspec, pluggy, tomlkit, trove_classifiers; print(\"  hatchling y sus dependencias: importan bien\")"' ;;
        pygments) echo 'pygmentize -V | sed "s/^/  /"' ;;
        gtk-doc) echo 'gtkdocize --version | sed "s/^/  gtkdocize /"; ls /usr/share/aclocal/gtk-doc.m4 | sed "s/^/  /"' ;;
        libgcrypt) echo 'echo "  libgpg-error $(pkg-config --modversion gpg-error), libgcrypt $(pkg-config --modversion libgcrypt)"' ;;
        lightdm) cat << 'EOF'
echo "== La unidad de systemd del libro (blfs-systemd-units): lightdm.service, activada"
cd /sources/blfs
U=blfs-systemd-units-20251204
rm -rf $U; tar -xf $U.tar.xz; cd $U
make install-lightdm
cd /sources/blfs && rm -rf $U
echo "== Comprobación"
lightdm --version 2>&1 | sed 's/^/  /'
ls /usr/bin/lightdm-gtk-greeter /usr/share/xgreeters/lightdm-gtk-greeter.desktop /usr/bin/lightdm-session | sed 's/^/  /'
# Los tres ficheros de PAM de LightDM usan pam_unix directamente (sin los «@include common-*» de Debian): valen tal cual
ls /etc/pam.d/lightdm /etc/pam.d/lightdm-autologin /etc/pam.d/lightdm-greeter | sed 's/^/  /'
echo "  usuario del greeter: $(id lightdm)"
echo "  lightdm.service: $(systemctl is-enabled lightdm.service) (arranca con graphical.target: lo pone 11-entrada-automatica.sh)"
EOF
        ;;
        sassc) echo 'sassc --version | sed "s/^/  /"' ;;
        selawik-fonts) cat << 'EOF'
echo "== Comprobación"
fc-list : family style file | grep -i selawik | sort | sed 's/^/  /'
echo "  «Selawik» es: $(fc-match Selawik)"
EOF
        ;;
        fluent-gtk-theme) cat << 'EOF'
# El instalador acaba siempre con «echo Done.», así que devuelve 0 aunque sassc falle por el camino: se mira lo instalado
echo "== Comprobación"
for t in Fluent-round-Light Fluent-round-Dark; do
    for f in index.theme gtk-2.0/gtkrc gtk-3.0/gtk.css gtk-3.0/gtk-dark.css xfwm4/themerc; do
        test -s /usr/share/themes/$t/$f || { echo "  FALTA /usr/share/themes/$t/$f"; exit 1; }
    done
    echo "  /usr/share/themes/$t: $(du -sh /usr/share/themes/$t | cut -f1), $(grep -c border-radius /usr/share/themes/$t/gtk-3.0/gtk.css) reglas con esquinas redondeadas en gtk-3.0"
done
EOF
        ;;
        fluent-icon-theme) cat << 'EOF'
echo "== Comprobación"
for t in Fluent Fluent-light Fluent-dark; do
    test -s /usr/share/icons/$t/index.theme || { echo "  FALTA /usr/share/icons/$t"; exit 1; }
    # El instalador hace la caché con «|| true»: aquí se rehace y, si falla, se ve
    gtk-update-icon-cache -q -f /usr/share/icons/$t
    echo "  /usr/share/icons/$t (caché: $(du -h /usr/share/icons/$t/icon-theme.cache | cut -f1))"
done
for t in Fluent-cursors Fluent-dark-cursors; do
    test -e /usr/share/icons/$t/cursors/left_ptr || { echo "  FALTA el puntero (left_ptr) de $t"; exit 1; }
done
echo "  cursores: Fluent-cursors (negros) y Fluent-dark-cursors (blancos: los de los temas oscuros, y los de Windows 11)"
du -sh /usr/share/icons/.Fluent-*base | sed 's/^/  carpeta compartida: /'
EOF
        ;;
        xfce4-whiskermenu-plugin) cat << 'EOF'
echo "== Comprobación"
ls /usr/lib/xfce4/panel/plugins/libwhiskermenu.so /usr/share/xfce4/panel/plugins/whiskermenu.desktop /usr/bin/xfce4-popup-whiskermenu | sed 's/^/  /'
EOF
        ;;
        xfce4-docklike-plugin) cat << 'EOF'
echo "== Comprobación"
ls /usr/lib/xfce4/panel/plugins/libdocklike.so /usr/share/xfce4/panel/plugins/docklike.desktop | sed 's/^/  /'
EOF
        ;;
        xfdesktop@3) cat << 'EOF'
echo "== Comprobación: el fondo por defecto que lleva xfdesktop dentro"
grep -a -o '/usr/share/backgrounds/[a-z]*/[a-z.-]*' /usr/bin/xfdesktop | sort -u | sed 's/^/  /'
grep -a -q '/usr/share/backgrounds/rhizome/rhizome.svg' /usr/bin/xfdesktop || { echo "  xfdesktop NO lleva el fondo de Rhizome"; exit 1; }
EOF
        ;;
    esac
}
# ---------------------------------------------------------------------------------------

[ -n "$SECO" ] || mountpoint -q $LFS/proc || { echo "El LFS no está montado: esto se llama desde scripts/lfs-aplicar.sh"; exit 1; }
fila=
for LIBRO in $CATALOGOS; do
    fila=$(awk -F'\t' -v id="$BASE" '$1 == id' "$LIBRO/indice.tsv")
    [ -n "$fila" ] && break
done
[ -n "$fila" ] || { echo "«$BASE» no está ni en scripts/blfs/libro/ (sácalo con extraer-blfs.py) ni en scripts/blfs/propios/"; exit 1; }
IFS=$'\t' read -r _ titulo url md5 _ _ _ <<< "$fila"
[ "$ID" = "$BASE" ] || titulo="$titulo (otra vez: $ID)"
if [ -z "$SECO" ] && [ -e "$LFS/sources/.hecho/blfs-$ID" ]; then
    if [[ ",${REHACER:-}," == *",$ID,"* ]]; then
        echo "= $titulo: marcado como hecho, pero está en REHACER: se construye otra vez"
        rm -f "$LFS/sources/.hecho/blfs-$ID"
    else
        echo "= $titulo (ya hecho)"; exit 0
    fi
fi
if [ -n "$SECO" ]; then RUNDIR=/tmp/blfs-seco; else RUNDIR=$LFS/sources/.run; mkdir -p "$FUENTES" $LFS/sources/.hecho; fi
mkdir -p "$RUNDIR"

descargar() {   # $1 URL, $2 MD5 ; deja el archivo en $FUENTES y comprueba el MD5
    local f=$FUENTES/$(basename "$1")
    if [ ! -s "$f" ]; then
        echo "  descargando $(basename "$f")"
        wget --no-verbose --tries=3 --timeout=60 -O "$f.part" "$1" && mv "$f.part" "$f" || { rm -f "$f.part"; return 1; }
    fi
    if [ "$2" != - ] && ! echo "$2  $f" | md5sum -c --quiet -; then
        echo "  MD5 incorrecto en $(basename "$f"): se borra"; rm -f "$f"; return 1
    fi
}
# Sin un archivo propio: no hay descarga («-») o es una carpeta de la web (las Xorg Libraries, Applications y
# Fonts: el primer bloque lista los archivos y el segundo los baja con wget, ya dentro del LFS)
case $url in -|*/) sin_archivo=1 ;; *) sin_archivo= ;; esac
extras=$( { grep '^# extra: ' "$LIBRO/$BASE.sh" | cut -d' ' -f3-; extra_descargas "$BASE"; } \
          | while read -r u m; do
                for q in $(quitar_extras "$BASE"); do
                    if [[ $q == *'$' ]]; then [[ $u == *"${q%\$}" ]] && continue 2
                    else [[ $u == *"$q"* ]] && continue 2; fi
                done
                echo "$u ${m:--}"
            done )
if [ -z "$SECO" ]; then
    [ -n "$sin_archivo" ] || descargar "$url" "$md5" || exit 1
    while read -r u m; do [ -n "$u" ] && { descargar "$u" "$m" || exit 1; }; done <<< "$extras"
fi

quitar=$(quitar_bloques "$BASE")
run=$RUNDIR/blfs-$ID.sh
{
    echo 'umask 022'
    echo '# Lo que los paquetes dejan en /etc/profile.d (XORG_PREFIX y XORG_CONFIG, por ejemplo), como en una sesión'
    echo 'set +e; for f in /etc/profile.d/*.sh; do [ -r "$f" ] && . "$f"; done; unset f; set -e'
    echo 'cd /sources/blfs'
    if [ -n "$sin_archivo" ]; then
        echo "DIR=$BASE-trabajo"
        echo 'rm -rf "$DIR"; mkdir "$DIR"; cd "$DIR"'
    elif [[ $url == *.zip ]]; then
        # Los .zip no los abre tar, y unzip (libarchive) puede no estar aún: Python, que está desde el LFS
        echo "T=$(basename "$url")"
        echo 'DIR=${T%.zip}'
        echo 'rm -rf "$DIR"; python3 -m zipfile -e "$T" "$DIR"; cd "$DIR"'
        echo '# si dentro hay una sola carpeta, esa es la del paquete'
        echo 'if [ "$(ls | wc -l)" = 1 ] && [ -d "$(ls)" ]; then cd "$(ls)"; fi'
    else
        echo "T=$(basename "$url")"
        echo 'DIR=$(tar -tf "$T" | head -1 | cut -d/ -f1)'
        echo 'rm -rf "$DIR"; tar -xf "$T"; cd "$DIR"'
    fi
    echo 'echo ">>> $(pwd)"'
    # Los bloques van seguidos en el mismo shell, como al teclearlos: si uno hace «cd build»,
    # el siguiente («ninja install») sigue en build, que es lo que el libro espera.
    # Tras cada bloque se mira cómo acabó. «bash -e» no basta: en una cadena «a && b && c» solo se para si falla
    # el último; si falla «a», la cadena se corta sin más y el script sigue. Así pasaron por buenos vte y
    # libnotify: meson se paró (faltaba GTK 4), «ninja install && ...» tampoco hizo nada, y salió OK.
    awk -v quitar=" $quitar " '
        function comprobar() {
            if (previo) print "__rc=$?; [ $__rc -eq 0 ] || { echo \"FALLO: el bloque " previo " acabó con el código $__rc\"; exit $__rc; }"
            previo = 0
        }
        /^# --- bloque [0-9]+ / {
            comprobar()
            n=$4; fuera = index(quitar, " " n " ") > 0
            if (fuera) { print "# (bloque " n " omitido por blfs-paquete.sh)"; next }
            previo = n
        }
        !fuera
        END { comprobar() }' "$LIBRO/$BASE.sh"
    echo
    despues_de "$ID"       # con el id entero: la segunda vez de un paquete puede comprobar otra cosa
    echo
    echo '# Que el enlazador dinámico conozca las librerías nuevas (meson no lo hace al instalar)'
    echo 'ldconfig'
    echo 'cd /sources/blfs && rm -rf "$DIR"'
} > "$run"
r=$(reemplazos "$BASE")
[ -z "$r" ] || sed -i -e "$r" "$run"
chmod 644 "$run"
if grep -q '^# --- bloque .*REEMPLAZAR' "$run"; then
    echo "ALTO en $titulo: queda un bloque con huecos para rellenar (REEMPLAZAR) en $run"; exit 1
fi
if [ -n "$SECO" ]; then echo "  $titulo -> $run"; exit 0; fi

echo "> $titulo"
chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin \
    MAKEFLAGS=-j$NPROC NINJAJOBS=$NPROC \
    /bin/bash +h -e "/sources/.run/blfs-$ID.sh" < /dev/null
rc=$?
[ $rc -eq 0 ] && touch "$LFS/sources/.hecho/blfs-$ID"
exit $rc
