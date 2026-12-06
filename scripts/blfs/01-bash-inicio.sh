# BLFS · «The Bash Shell Startup Files», adaptado a Rhizome OS. Se ejecuta DENTRO del LFS (chroot),
# con scripts/lfs-aplicar.ps1 o scripts/lfs-aplicar.sh.
#
# Cómo carga bash sus archivos:
#   - Shell de inicio de sesión (entrar por consola o por SSH): /etc/profile y luego ~/.bash_profile.
#   - Shell interactivo que no es de inicio (escribir «bash», o un terminal en el escritorio): solo ~/.bashrc.
# Para que un alias valga en los dos casos y para todos los usuarios, va en /etc/bashrc, y la cadena es:
#   ~/.bash_profile -> ~/.bashrc -> /etc/bashrc
# Los usuarios nuevos copian sus archivos de /etc/skel; root ya existe, así que se le ponen a mano.
# /etc/profile (el del capítulo 9, que fija el idioma) no se toca.
#
# Decisión del usuario (06-12-2026): «ll» es «ls -l» por defecto. Y que el prompt diga dónde estás
# (lo echó en falta al entrar por SSH: salía «-bash-5.3$»).
# Se puede volver a ejecutar: reescribe /etc/bashrc y /etc/skel, y no toca los archivos de cada usuario.

echo "== /etc/bashrc: el prompt y los alias de todos los usuarios"
# El prompt es la variable PS1. Si nadie la pone, bash usa la suya, «\s-\v\$ » (nombre y versión del shell):
# «-bash-5.3$». El «-» del principio es porque es un shell de inicio de sesión. Esa no dice dónde estás.
# La de Rhizome, al estilo de Debian: «usuario@máquina:carpeta$». \w es la carpeta, con ~ para tu casa.
# root sale en rojo y con «#» (el $ de los usuarios normales), para no confundirse nunca.
# Lo de \[ \] envuelve los códigos de color: le dice a bash que no ocupan sitio, para que no se líe al
# partir líneas largas.
cat > /etc/bashrc << "EOF"
# Begin /etc/bashrc
# Rhizome OS: el prompt y los alias de todo el sistema. Lo cargan los ~/.bashrc.

if [[ $EUID == 0 ]] ; then
  PS1='\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]# '
else
  PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
fi

# Colores en ls y grep, como en BLFS (solo si la salida es un terminal: en una tubería, sin colores)
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ll='ls -l'

# End /etc/bashrc
EOF

echo "== /etc/skel: lo que reciben los usuarios nuevos"
mkdir -p /etc/skel
cat > /etc/skel/.bash_profile << "EOF"
# Begin ~/.bash_profile
# Lo lee bash al iniciar sesión. Carga ~/.bashrc, para que el inicio de sesión tenga lo mismo que cualquier otro shell.

if [ -f "$HOME/.bashrc" ] ; then
  source "$HOME/.bashrc"
fi

# End ~/.bash_profile
EOF
cat > /etc/skel/.bashrc << "EOF"
# Begin ~/.bashrc
# Lo lee cada shell interactivo. Carga lo común del sistema (/etc/bashrc); lo personal, debajo.

if [ -f "/etc/bashrc" ] ; then
  source /etc/bashrc
fi

# End ~/.bashrc
EOF

echo "== root: los mismos archivos (sin pisar los que ya tenga)"
for f in .bash_profile .bashrc; do
    if [ ! -e "/root/$f" ]; then
        cp -v "/etc/skel/$f" "/root/$f"
    else
        echo "/root/$f ya existe: se deja como está"
    fi
done
grep -q '/etc/bashrc' /root/.bashrc || printf '\n# Rhizome OS: lo común del sistema\n[ -f /etc/bashrc ] && source /etc/bashrc\n' >> /root/.bashrc
grep -q '\.bashrc' /root/.bash_profile || printf '\n# Rhizome OS: el inicio de sesión carga ~/.bashrc\n[ -f "$HOME/.bashrc" ] && source "$HOME/.bashrc"\n' >> /root/.bash_profile

echo "== Comprobación: ¿qué es «ll» para root?"
echo "  al iniciar sesión: $(HOME=/root bash -lic 'type ll' </dev/null 2>/dev/null)"
echo "  en un shell normal: $(HOME=/root bash -ic 'type ll' </dev/null 2>/dev/null)"
