#!/bin/bash
# Construye un capítulo del LFS con los comandos sacados del libro (scripts/libro/*.sh).
# Se ejecuta como root en Ubuntu-24.04:
#     bash construir.sh 5          # capítulo 5 entero
#     bash construir.sh 6 6.17     # capítulo 6 empezando en la sección 6.17
#
# Por cada sección con comandos, en el orden del libro:
#   - si es un paquete: lo descomprime en sources/, entra en su carpeta, ejecuta los comandos
#     y al terminar borra la carpeta (las «instrucciones generales» del libro, 5.1/ii).
#   - capítulos 5 y 6: como usuario lfs y con entorno limpio (env -i), igual que su .bashrc.
#   - capítulo 7 en adelante: dentro del chroot (7.4), con los sistemas de archivos virtuales
#     del kernel montados (7.3); se montan solos en cada ejecución.
#   - si un comando falla, se para ahí y enseña el final del log.
# Las secciones terminadas se marcan en $LFS/sources/.hecho/<id>: al relanzar se saltan.
# Logs completos en logs/capNN/ ; resumen de cada sección en logs/progreso.tsv.
#
# Lo que no sale tal cual del libro está en modo_de() y quitar_bloques(), con su porqué.
set -uo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
LIBRO=${LIBRO:-$AQUI/scripts/libro}
CAP=${1:?Uso: construir.sh <capítulo> [primera-sección]}
DESDE=${2:-}
NPROC=$(nproc)
LOGS=$AQUI/logs/cap$(printf %02d "$CAP")
PROGRESO=$AQUI/logs/progreso.tsv

case $CAP in
    5|6|7|8) ;;
    *) echo "construir.sh solo hace los capítulos 5 a 8; el 9 y el 10 (configuración, kernel, GRUB) van aparte."; exit 1 ;;
esac

mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh" || exit 1
mkdir -p "$LOGS" $LFS/sources/.hecho $LFS/sources/.run
chmod 1777 $LFS/sources/.run
[ -f "$PROGRESO" ] || printf 'fecha\tseccion\ttitulo\tresultado\tsegundos\n' > "$PROGRESO"

# ---------------------------------------------------------------------------------------
# Dónde y cómo se ejecuta cada sección: lfs | anfitrion | chroot | saltar
modo_de() {
    case $1 in
        ch-tools-changingowner) echo anfitrion ;;  # 7.2: chown desde fuera, antes de entrar
        ch-tools-kernfs)        echo saltar ;;     # 7.3: lo hace montar_kernfs() en cada ejecución
        ch-tools-chroot)        echo saltar ;;     # 7.4: entrar en el chroot lo hace ejecutar_chroot()
        ch-system-pkgmgt)       echo saltar ;;     # 8.2: ejemplos con «libfoo» de cómo gestionar paquetes, no son pasos
        *) case $CAP in 5|6) echo lfs ;; *) echo chroot ;; esac ;;
    esac
}

# Bloques del libro que no se ejecutan, porque solo tienen sentido tecleando a mano
quitar_bloques() {
    case $1 in
        ch-tools-createfiles) echo 6 ;;     # 7.6: «exec bash --login» (recargar el prompt); cada sección ya es un bash nuevo
        ch-tools-cleanup)     echo 4 5 6 ;; # 7.15: exit / desmontar / copia -> copia_temporal() lo hace desde fuera
        ch-system-glibc)      echo 11 17 20 ;;  # 8.5: 11 «systemctl disable nscd» es solo al actualizar un sistema ya
                                            #   existente (aquí aún no hay systemctl); 17 instala TODOS los locales
                                            #   (opcional y largo; basta la lista del bloque 16); 20 tzselect (interactivo)
        ch-system-shadow)     echo 11 ;;    # 8.30: «passwd root» pide la contraseña: se pone en el capítulo 9
        ch-system-gmp)        echo 1 ;;     # 8.23: «ABI=32 ./configure ...» es una nota solo para x86 de 32 bits
        ch-system-bash)       echo 6 ;;     # 8.39: «exec bash --login», igual que en 7.6
        ch-system-vim)        echo 10 ;;    # 8.74: «vim -c ':options'» solo enseña las opciones; abre Vim y espera teclado
    esac
}

# Huecos que el libro deja para rellenar (sed sobre el script de la sección)
reemplazos() {
    case $1 in
        ch-system-glibc) echo 's|/usr/share/zoneinfo/<xxx>|/usr/share/zoneinfo/Europe/Madrid|' ;;  # zona horaria
        ch-system-groff) echo 's|PAGE=<paper_size>|PAGE=A4|' ;;                                     # papel europeo
    esac
}

# Secciones que no se paran por un comando fallido (el libro avisa de que esos errores son normales)
no_fatal() {
    case $1 in
        ch-system-stripping) return 0 ;;    # 8.84: strip protesta con los scripts de /usr/bin que no son binarios
        ch-system-cleanup)   return 0 ;;    # 8.85: limpieza; si algo ya no estaba, da igual
    esac
    return 1
}

# Lo que se hace al terminar una sección, fuera del chroot
despues_de() {
    case $1 in
        ch-tools-cleanup) copia_temporal ;;
    esac
}
# ---------------------------------------------------------------------------------------

montar_kernfs() {   # 7.3, sin fallar si ya está montado
    mkdir -p $LFS/{dev,proc,sys,run}
    mountpoint -q $LFS/dev     || mount --bind /dev $LFS/dev
    mountpoint -q $LFS/dev/pts || mount -t devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
    mountpoint -q $LFS/proc    || mount -t proc proc $LFS/proc
    mountpoint -q $LFS/sys     || mount -t sysfs sysfs $LFS/sys
    mountpoint -q $LFS/run     || mount -t tmpfs tmpfs $LFS/run
    if [ -h $LFS/dev/shm ]; then
        install -d -m 1777 $LFS$(realpath /dev/shm)
    else
        mountpoint -q $LFS/dev/shm || mount -t tmpfs -o nosuid,nodev tmpfs $LFS/dev/shm
    fi
}

desmontar_kernfs() {
    mountpoint -q $LFS/dev/shm && umount $LFS/dev/shm
    mountpoint -q $LFS/dev/pts && umount $LFS/dev/pts
    for d in sys proc run dev; do mountpoint -q $LFS/$d && umount $LFS/$d; done
    return 0
}

copia_temporal() {  # 7.15, bloques 5 y 6: copia del sistema temporal antes del capítulo 8
    local dest=$AQUI/copias/lfs-temp-tools-13.1-systemd.tar.xz
    mkdir -p "$AQUI/copias"
    echo "  copia del sistema temporal -> copias/$(basename "$dest") (unos minutos)"
    desmontar_kernfs
    ( cd $LFS && XZ_OPT=-T0 tar -cJpf "$dest" --exclude=./lost+found . ) || { echo "  la copia ha fallado"; return 1; }
    ls -lh "$dest" | awk '{print "  copia: " $5}'
    montar_kernfs
}

ejecutar_lfs() {   # $1 = script envoltorio (ruta del anfitrión)
    runuser -u lfs -- env -i HOME=/home/lfs TERM=xterm LFS=$LFS LC_ALL=POSIX \
        LFS_TGT=$(uname -m)-lfs-linux-gnu PATH=$LFS/tools/bin:/usr/bin \
        CONFIG_SITE=$LFS/usr/share/config.site MAKEFLAGS=-j$NPROC \
        bash +h -e "$1"
}

ejecutar_anfitrion() {
    env -i HOME=/root TERM=xterm LFS=$LFS PATH=/usr/sbin:/usr/bin bash +h -e "$1"
}

ejecutar_chroot() {   # $1 = script envoltorio (ruta dentro del chroot), como en 7.4
    chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin \
        MAKEFLAGS=-j$NPROC TESTSUITEFLAGS=-j$NPROC \
        /bin/bash +h -e "$1"
}

filtrar_bloques() {  # $1 = script ; resto = números de bloque a quitar
    # Quita los bloques indicados y deja fallar los de tests sin parar: apunta su código en el log.
    local f=$1; shift
    awk -v quitar=" $* " '
        function cerrar_test() { if (entest) { print "echo \"### tests (bloque " nt "): código $? ###\""; print "set -e"; entest=0 } }
        /^# --- bloque [0-9]+ ---( tests)?$/ {
            cerrar_test()
            n=$4; fuera = index(quitar, " " n " ") > 0
            if (fuera) { print "# (bloque " n " omitido por construir.sh)"; next }
            print
            if ($6 == "tests") { print "set +e"; entest=1; nt=n }
            next }
        !fuera
        END { cerrar_test() }' "$f"
}

# SECO=1 bash construir.sh 8  -> solo genera los scripts de cada sección (sources/.run/), sin ejecutar nada
SECO=${SECO:-}
[ "$CAP" -ge 7 ] && [ -z "$SECO" ] && montar_kernfs

empezado=${DESDE:+no}
while IFS=$'\t' read -r orden sec sid titulo paquete tarball bloques avisos; do
    [ "${sec%%.*}" = "$CAP" ] || continue
    if [ "$empezado" = no ]; then [ "$sec" = "$DESDE" ] && empezado=si || continue; fi
    [ "$bloques" -gt 0 ] || continue
    if [ -e "$LFS/sources/.hecho/$sid" ]; then echo "= $sec $titulo (ya hecha)"; continue; fi

    modo=$(modo_de "$sid")
    quitar=$(quitar_bloques "$sid")
    sedexp=$(reemplazos "$sid")
    if [ "$modo" = saltar ]; then
        echo "- $sec $titulo (no se ejecuta: ver modo_de en construir.sh)"
        touch "$LFS/sources/.hecho/$sid"; continue
    fi
    # Lo marcado como interactivo o con huecos solo pasa si está ajustado arriba a mano
    case " $avisos " in *" INTERACTIVO "*|*" REEMPLAZAR "*|*" SIN-TARBALL "*)
        if [ -z "$quitar$sedexp" ]; then
            echo "ALTO en $sec $titulo: avisos [$avisos], hay que prepararla a mano"; exit 1
        fi ;;
    esac

    script=$(ls "$LIBRO"/"$(printf '%02d-%02d' "${sec%%.*}" "${sec#*.}")"-*.sh)
    run=$LFS/sources/.run/$sid.sh
    if [ "$modo" = chroot ]; then SRC=/sources; else SRC=$LFS/sources; fi
    {
        echo 'umask 022'
        echo "cd $SRC"
        if [ "$paquete" = si ]; then
            echo "T=$tarball"
            echo 'DIR=$(tar -tf "$T" | head -1 | cut -d/ -f1)'
            echo 'rm -rf "$DIR"; tar -xf "$T"; cd "$DIR"'
            echo 'echo ">>> $(pwd)"'
        fi
        no_fatal "$sid" && echo 'set +e   # sección no fatal (ver no_fatal en construir.sh)'
        if [ -n "$sedexp" ]; then filtrar_bloques "$script" $quitar | sed "$sedexp"
        else filtrar_bloques "$script" $quitar; fi
        if [ "$paquete" = si ]; then
            echo; echo "cd $SRC && rm -rf \"\$DIR\""
        fi
    } > "$run"
    chmod 644 "$run"
    if grep -qE '(^|[^<[:alnum:]_])<[A-Za-z][[:alnum:]_.-]*>' "$run"; then
        echo "ALTO en $sec $titulo: queda un hueco <...> sin rellenar en $run"; exit 1
    fi
    if [ -n "$SECO" ]; then echo "  $sec $titulo [$modo] -> $run"; continue; fi

    log=$LOGS/$(basename "$script" .sh).log
    printf '> %-6s %-40s ' "$sec" "$titulo"
    ini=$(date +%s)
    case $modo in
        lfs)       ejecutar_lfs "$run" ;;
        anfitrion) ejecutar_anfitrion "$run" ;;
        chroot)    ejecutar_chroot "/sources/.run/$sid.sh" ;;
    esac < /dev/null > "$log" 2>&1     # /dev/null: que nada se coma el índice
    rc=$?
    [ $rc -eq 0 ] && { despues_de "$sid" >> "$log" 2>&1 || rc=$?; }
    seg=$(( $(date +%s) - ini ))
    if [ $rc -eq 0 ]; then
        touch "$LFS/sources/.hecho/$sid"
        printf 'OK  (%dm%02ds)\n' $((seg/60)) $((seg%60))
        printf '%s\t%s\t%s\tOK\t%s\n' "$(date '+%F %T')" "$sec" "$titulo" "$seg" >> "$PROGRESO"
    else
        printf 'FALLO (código %d)\n' $rc
        printf '%s\t%s\t%s\tFALLO\t%s\n' "$(date '+%F %T')" "$sec" "$titulo" "$seg" >> "$PROGRESO"
        echo "----- últimas líneas de $log -----"; tail -40 "$log"
        exit 1
    fi
done < "$LIBRO/indice.tsv"
echo "Capítulo $CAP terminado."
