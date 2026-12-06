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

echo "== Comprobación: una sesión nueva de root ve lo de /etc/profile.d"
ls /etc/profile.d/
echo "  _PIP_STANDALONE_CERT=$(HOME=/root bash -lc 'echo $_PIP_STANDALONE_CERT' </dev/null 2>/dev/null)"
