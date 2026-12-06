#!/bin/bash
# Construye UN paquete de BLFS dentro del LFS ya terminado, con los comandos sacados del libro
# (scripts/blfs/libro/<id>.sh, que escribe scripts/extraer-blfs.py). Es el «construir.sh» de BLFS.
# Los paquetes que el libro no trae tienen receta propia, con el mismo formato, en scripts/blfs/propios/.
# Lo llama scripts/lfs-aplicar.sh con el disco ya montado en /mnt/lfs y los sistemas de archivos
# virtuales del kernel también (/dev, /proc, /sys, /run).
#
#   1. Descarga el paquete DESDE EL ANFITRIÓN (el LFS todavía no tiene curl ni wget: son de este paso)
#      a $LFS/sources/blfs/ y comprueba su MD5 con el que da el libro.
#   2. Escribe el script de construcción: descomprimir, entrar en la carpeta, los bloques del libro
#      (menos los que dice quitar_bloques(), con su porqué), lo de despues_de() y borrar la carpeta.
#   3. Lo ejecuta en el chroot. BLFS separa lo que se teclea como usuario normal de lo que se teclea
#      como root; dentro del chroot todo corre como root, igual que el capítulo 8 del LFS.
#
# Los tests: en BLFS no van en un bloque sino en el texto («To test the results, issue: make check»)
# y son opcionales; no se pasan. En su lugar, despues_de() prueba que lo instalado funciona.
#
# Hecho: $LFS/sources/.hecho/blfs-<id> ; al relanzar, el paquete se salta.
# Uso (como root en WSL, con todo montado): blfs-paquete.sh <id>
#      SECO=1 blfs-paquete.sh <id>   -> solo escribe el script de construcción en /tmp/blfs-seco/ para
#                                       revisarlo; no hace falta el disco y no descarga ni ejecuta nada
set -uo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
CATALOGOS="$AQUI/scripts/blfs/libro $AQUI/scripts/blfs/propios"   # el libro y las recetas propias
FUENTES=$LFS/sources/blfs
NPROC=$(nproc)
ID=${1:?Uso: blfs-paquete.sh <id> (uno de scripts/blfs/libro/indice.tsv o scripts/blfs/propios/indice.tsv)}
SECO=${SECO:-}

# ---------------------------------------------------------------------------------------
# Bloques del libro que no se ejecutan
quitar_bloques() {
    case $1 in
        make-ca) echo 5 6 7 ;;    # 5 y 6 son ejemplos: añadir las raíces de CAcert y desconfiar de una CA
                                  #   inventada («Makebelieve»); 7 es el «export» para la sesión de quien
                                  #   teclea: el 8 lo deja para siempre en /etc/profile.d/
        openssh) echo 5 7 8 ;;    # 5: ssh-keygen y ssh-copy-id se hacen en el ordenador CLIENTE, no aquí
                                  #   (la clave del usuario la pone scripts/blfs/03-usuario.sh);
                                  #   7: PAM, y el LFS no tiene Linux-PAM;
                                  #   8: «make install-sshd» va en la carpeta de blfs-systemd-units: despues_de()
        sudo)    echo 5 ;;        # 5: /etc/pam.d/sudo, solo si hay Linux-PAM (sin él, sudo mira /etc/shadow)
    esac
}

# Descargas que el paquete necesita además de la suya: "URL MD5"
extra_descargas() {
    case $1 in
        # El libro no da el MD5 de este; es el de la copia descargada el 06-12-2026
        openssh) echo "https://www.linuxfromscratch.org/blfs/downloads/13.1-systemd/blfs-systemd-units-20251204.tar.xz 5e36b19bcc9a817051a88c4167b51030" ;;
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
        sudo) cat << 'EOF'
# El bloque 4 del libro crea 00-sudo con «cat >», que lo deja en 644. sudo lo acepta (solo rechaza lo que otros
# pueden escribir), pero lo correcto para sudoers es 440, solo lectura, y «visudo -c» lo exige.
chmod 440 /etc/sudoers.d/00-sudo
echo "== Comprobación"
sudo -V | head -1
visudo -c
EOF
        ;;
        openssh) cat << 'EOF'
echo "== La unidad de systemd del libro (blfs-systemd-units): sshd.service, activada"
cd /sources/blfs
U=blfs-systemd-units-20251204
rm -rf $U; tar -xf $U.tar.xz; cd $U
make install-sshd
cd /sources/blfs && rm -rf $U
echo "== Comprobación"
sshd -t && echo "  sshd -t: la configuración es correcta"
echo "  sshd.service: $(systemctl is-enabled sshd.service)"
grep -E '^(PermitRootLogin|PasswordAuthentication|KbdInteractiveAuthentication)' /etc/ssh/sshd_config | sed 's/^/  /'
ssh -V
EOF
        ;;
    esac
}
# ---------------------------------------------------------------------------------------

[ -n "$SECO" ] || mountpoint -q $LFS/proc || { echo "El LFS no está montado: esto se llama desde scripts/lfs-aplicar.sh"; exit 1; }
fila=
for LIBRO in $CATALOGOS; do
    fila=$(awk -F'\t' -v id="$ID" '$1 == id' "$LIBRO/indice.tsv")
    [ -n "$fila" ] && break
done
[ -n "$fila" ] || { echo "«$ID» no está ni en scripts/blfs/libro/ (sácalo con extraer-blfs.py) ni en scripts/blfs/propios/"; exit 1; }
IFS=$'\t' read -r _ titulo url md5 _ _ _ <<< "$fila"
if [ -z "$SECO" ] && [ -e "$LFS/sources/.hecho/blfs-$ID" ]; then echo "= $titulo (ya hecho)"; exit 0; fi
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
[ -n "$SECO" ] || descargar "$url" "$md5" || exit 1
[ -n "$SECO" ] || while read -r u m; do [ -n "$u" ] && { descargar "$u" "$m" || exit 1; }; done <<< "$(extra_descargas "$ID")"

quitar=$(quitar_bloques "$ID")
run=$RUNDIR/blfs-$ID.sh
{
    echo 'umask 022'
    echo 'cd /sources/blfs'
    echo "T=$(basename "$url")"
    echo 'DIR=$(tar -tf "$T" | head -1 | cut -d/ -f1)'
    echo 'rm -rf "$DIR"; tar -xf "$T"; cd "$DIR"'
    echo 'echo ">>> $(pwd)"'
    # Los bloques van seguidos en el mismo shell, como al teclearlos: si uno hace «cd build»,
    # el siguiente («ninja install») sigue en build, que es lo que el libro espera.
    awk -v quitar=" $quitar " '
        /^# --- bloque [0-9]+ / {
            n=$4; fuera = index(quitar, " " n " ") > 0
            if (fuera) { print "# (bloque " n " omitido por blfs-paquete.sh)"; next }
        }
        !fuera' "$LIBRO/$ID.sh"
    echo
    despues_de "$ID"
    echo
    echo 'cd /sources/blfs && rm -rf "$DIR"'
} > "$run"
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
