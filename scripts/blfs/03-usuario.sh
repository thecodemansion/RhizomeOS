# BLFS · El primer usuario normal, el que entra por SSH. Se ejecuta DENTRO del LFS.
#
# root nunca entra por la red (decisión de Rhizome; en sshd_config, «PermitRootLogin no»), así que para
# entrar por SSH hace falta un usuario normal. Se entra con clave, no con contraseña
# («PasswordAuthentication no», bloque 6 de OpenSSH en el libro): la clave privada se queda en el
# ordenador desde el que se entra, y aquí solo se guarda la pública, en ~/.ssh/authorized_keys.
#
# Las dos variables las pasa lfs-aplicar.sh al ejecutar, para que no se escriban en el repositorio:
#   USUARIO    el nombre del usuario
#   CLAVE_SSH  su clave pública (la línea de un .pub; con CLAVE_SSH=@ruta lfs-aplicar.sh lee el archivo)
#
# Sin contraseña: en /etc/shadow lleva «*», que no coincide con ninguna contraseña, así que solo se
# entra con la clave. No vale «!», lo que pone useradd: sin PAM, sshd lo toma por cuenta bloqueada y
# rechaza también la clave. Para hacer de root: «su -» con la contraseña de root.
# Si algún día quiere entrar por la consola, root le pone una con «passwd <usuario>».
: "${USUARIO:?falta USUARIO=nombre}" "${CLAVE_SSH:?falta CLAVE_SSH=@ruta/de/la/clave.pub}"

[[ $USUARIO =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || { echo "«$USUARIO» no vale como nombre de usuario"; exit 1; }
if grep -q 'PRIVATE KEY' <<< "$CLAVE_SSH"; then
    echo "CLAVE_SSH es una clave PRIVADA: aquí va la pública (el .pub). No se guarda nada."; exit 1
fi
grep -qE '^(ssh-(ed25519|rsa)|ecdsa-sha2-nistp[0-9]+|sk-[a-z0-9@.-]+) [A-Za-z0-9+/=]+' <<< "$CLAVE_SSH" \
    || { echo "CLAVE_SSH no parece una clave pública de SSH"; exit 1; }

echo "== El usuario"
if id "$USUARIO" > /dev/null 2>&1; then
    echo "ya existe: se deja como está y solo se le pone la clave"
else
    useradd -m -s /bin/bash -c "Rhizome OS" "$USUARIO"     # -m: crea /home/$USUARIO copiando /etc/skel (01)
fi
usermod -p '*' "$USUARIO"
id "$USUARIO"

echo "== Su clave pública"
CASA=$(getent passwd "$USUARIO" | cut -d: -f6)
GRUPO=$(id -gn "$USUARIO")
install -d -m 700 -o "$USUARIO" -g "$GRUPO" "$CASA/.ssh"
printf '%s\n' "$CLAVE_SSH" > "$CASA/.ssh/authorized_keys"
chown "$USUARIO:$GRUPO" "$CASA/.ssh/authorized_keys"
chmod 600 "$CASA/.ssh/authorized_keys"
ssh-keygen -lf "$CASA/.ssh/authorized_keys" | sed 's/^/  /'

echo "== Comprobación: ¿tiene «ll» el usuario nuevo al iniciar sesión?"
# «alias ll» y no «type ll»: en un shell no interactivo (como este «su -c») bash define los alias pero no
# los expande, y entonces «type» no los ve. Al teclear (shell interactivo), sí.
echo "  $(su - "$USUARIO" -c 'alias ll' </dev/null 2>&1)"
