# BLFS · /etc/profile.d: que el inicio de sesión cargue lo que dejan ahí los paquetes. Se ejecuta DENTRO del LFS.
#
# El /etc/profile del capítulo 9 solo fija el idioma. BLFS, en «The Bash Shell Startup Files», lo
# sustituye por uno que, además, lee cada /etc/profile.d/*.sh: así un paquete añade sus variables
# dejando un archivo suyo, sin editar /etc/profile. make-ca deja ahí pythoncerts.sh (pip usa el
# almacén de certificados del sistema) y habrá más.
# Aquí no se sustituye: se añade el bucle al final del que ya hay, una sola vez.

if grep -q '/etc/profile.d/' /etc/profile; then
    echo "/etc/profile ya carga /etc/profile.d: no se toca"
else
    cat >> /etc/profile << "EOF"

# Rhizome OS: lo que los paquetes dejan en /etc/profile.d/ (como el /etc/profile de BLFS)
for script in /etc/profile.d/*.sh ; do
  if [ -r "$script" ] ; then
    . "$script"
  fi
done
unset script
EOF
    echo "/etc/profile: añadido el bucle de /etc/profile.d"
fi
mkdir -pv /etc/profile.d

# Las funciones del /etc/profile de BLFS para tocar rutas sin repetirlas: pathprepend /opt/rustc/bin PATH pone esa
# carpeta delante (quitándola antes si ya estaba), pathappend la pone detrás, pathremove la quita. Los archivos que
# dejan algunos paquetes en /etc/profile.d las usan (Rust, en la fase B: rustc.sh). Como aquí no se sustituye
# /etc/profile, van en un archivo propio que se carga el primero (00-). Añadido el 06-12-2026, para la fase B.
cat > /etc/profile.d/00-rutas.sh << "EOF"
# Rhizome OS: las funciones de rutas del /etc/profile de BLFS (scripts/blfs/02-perfil-d.sh)
# Second argument is the name of the path variable to be modified (default: PATH)
pathremove () {
        local IFS=':'
        local NEWPATH
        local DIR
        local PATHVARIABLE=${2:-PATH}
        for DIR in ${!PATHVARIABLE} ; do
                if [ "$DIR" != "$1" ] ; then
                  NEWPATH=${NEWPATH:+$NEWPATH:}$DIR
                fi
        done
        export $PATHVARIABLE="$NEWPATH"
}

pathprepend () {
        pathremove $1 $2
        local PATHVARIABLE=${2:-PATH}
        export $PATHVARIABLE="$1${!PATHVARIABLE:+:${!PATHVARIABLE}}"
}

pathappend () {
        pathremove $1 $2
        local PATHVARIABLE=${2:-PATH}
        export $PATHVARIABLE="${!PATHVARIABLE:+${!PATHVARIABLE}:}$1"
}

export -f pathremove pathprepend pathappend
EOF
chmod 644 /etc/profile.d/00-rutas.sh

echo "== Comprobación: una sesión nueva de root ve lo de /etc/profile.d"
ls /etc/profile.d/
echo "  _PIP_STANDALONE_CERT=$(HOME=/root bash -lc 'echo $_PIP_STANDALONE_CERT' </dev/null 2>/dev/null)"
