# BLFS · Quién puede usar sudo. Se ejecuta DENTRO del LFS, después del paquete sudo.
#
# El libro deja en /etc/sudoers.d/00-sudo «%wheel ALL=(ALL) ALL»: los del grupo wheel pueden hacer de root
# escribiendo SU contraseña. Pero el usuario de SSH (03) no tiene contraseña: entra con su clave.
# Decisión (06-12-2026): como en las imágenes de nube (Debian, Ubuntu, Fedora en AWS o Azure), quien entra con la
# clave hace sudo sin contraseña. La clave ya es la credencial; pedir una contraseña que no existe solo lo rompería.
# Los agentes no estarán en wheel: tendrán su propio usuario y sus permisos, y lo arriesgado se lo preguntarán
# a una persona. Para volver a lo del libro (con contraseña): borrar 10-rhizome y ponerle contraseña al usuario.
#
# Se deja aparte, en 10-rhizome, y no se toca 00-sudo: así se ve qué es del libro y qué es de Rhizome.
# sudo lee /etc/sudoers.d en orden y, si dos líneas casan, gana la última: la de 10-rhizome.
# Variable (la pasa lfs-aplicar.sh): USUARIO, el usuario que entra en wheel.
: "${USUARIO:?falta USUARIO=nombre}"
id "$USUARIO" > /dev/null || { echo "No existe el usuario $USUARIO (lo crea scripts/blfs/03-usuario.sh)"; exit 1; }

echo "== El grupo wheel (lo trae el LFS, en el capítulo 7: GID 97)"
getent group wheel || groupadd -g 97 wheel
usermod -aG wheel "$USUARIO"
id "$USUARIO"

echo "== /etc/sudoers.d/10-rhizome"
cat > /etc/sudoers.d/10-rhizome << "EOF"
# Rhizome OS: los de wheel entran con su clave SSH y no tienen contraseña, así que sudo no se la pide.
# (Lo del libro, con contraseña, está en 00-sudo; esta línea, al ir después, gana.)
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 440 /etc/sudoers.d/10-rhizome
visudo -c

echo "== Comprobación: ¿qué puede hacer $USUARIO?"
sudo -l -U "$USUARIO" | sed 's/^/  /'
