# BLFS · Arranque gráfico con entrada automática (fase D). Se ejecuta DENTRO del LFS, después de LightDM.
#
# Hasta aquí, el sistema arrancaba en modo texto (multi-user.target) y el escritorio se abría a mano con startxfce4.
# Ahora arranca en modo gráfico (graphical.target, que arranca el gestor de pantallas: LightDM) y entra solo, sin
# pedir nada, como el usuario que se le diga. Es lo que eligió el usuario de esta máquina: su cuenta no tiene
# contraseña (entra por SSH con clave; 03-usuario.sh).
#
# La variable la pasa lfs-aplicar.sh al ejecutar, para que no se escriba en el repositorio:
#   USUARIO    quién entra solo al arrancar
#
# Dos piezas de LightDM:
#   - La entrada automática solo ocurre AL ARRANCAR (src/seat.c, seat_real_start). Al cerrar la sesión sale la
#     pantalla de entrada (el greeter), y ahí una cuenta sin contraseña se quedaría fuera. Para eso, el grupo
#     «nopasswdlogin»: a sus miembros, /etc/pam.d/lightdm los deja entrar sin contraseña (pam_succeed_if). Es la
#     solución de Arch y de Ubuntu. Solo vale en la pantalla de entrada: login, su, sudo y SSH no cambian.
#   - La entrada automática usa su propio fichero de PAM, /etc/pam.d/lightdm-autologin, que deja pasar sin
#     autenticar pero sí mira que la cuenta esté activa (pam_unix) y que su shell no sea /bin/false.
#
# Y una tercera, que no es de LightDM: los servicios del usuario (systemd --user) tienen que saber en qué pantalla
# está la sesión (DISPLAY y XAUTHORITY). systemd trae para eso /etc/X11/xinit/xinitrc.d/50-systemd-user.sh, pero solo
# lo lee startx; LightDM lanza la sesión con su envoltorio (lightdm-session), que no pasa por ahí, y el xinitrc de
# Xfce le da a systemd las variables XDG_* pero no esas dos. Sin ellas, el servicio de las notificaciones
# (xfce4-notifyd.service) falla con «cannot open display» y Xfce lo arranca a mano, fuera de systemd. Rhizome pone su
# propio envoltorio, como Arch y Fedora: el mismo de LightDM, pero pasando antes por xinitrc.d.
#
# Ojo con lo que esto significa: quien tenga delante la pantalla de esta máquina es este usuario, y este usuario está
# en wheel (sudo sin contraseña, 05-sudo.sh). En una máquina virtual de pruebas, bien; en un equipo de verdad, la
# entrada automática debería ser una decisión de quien lo instala.
: "${USUARIO:?falta USUARIO=nombre}"
id "$USUARIO" > /dev/null 2>&1 || { echo "El usuario «$USUARIO» no existe (lo crea 03-usuario.sh)"; exit 1; }
[ -x /usr/bin/lightdm ] || { echo "Falta LightDM: este script va después del paquete lightdm"; exit 1; }
[ -e /usr/share/xsessions/xfce.desktop ] || { echo "Falta la sesión de Xfce (/usr/share/xsessions/xfce.desktop)"; exit 1; }

echo "== El envoltorio de las sesiones (/etc/lightdm/Xsession)"
# LightDM lo ejecuta ya como el usuario y con DISPLAY y XAUTHORITY puestos, y le pasa la orden de la sesión entera en
# el primer argumento (por eso «exec $1», sin comillas, igual que lightdm-session). «bash --login»: un shell de
# entrada, que lee /etc/profile y ~/.bash_profile, como el de LightDM
cat > /etc/lightdm/Xsession << "EOF"
#!/bin/bash --login
# Rhizome OS: el envoltorio de las sesiones gráficas de LightDM (scripts/blfs/11-entrada-automatica.sh).
# Es el de LightDM (lightdm-session) pasando antes por /etc/X11/xinit/xinitrc.d, como startx: ahí systemd deja
# 50-systemd-user.sh, que da DISPLAY y XAUTHORITY a los servicios del usuario
for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
    [ -x "$f" ] && . "$f"
done
unset f
exec $1
EOF
chmod 755 /etc/lightdm/Xsession

echo "== La entrada automática (/etc/lightdm/lightdm.conf.d/50-rhizome.conf)"
# Un fichero aparte en lightdm.conf.d, sin tocar el lightdm.conf que instala el paquete (todo comentado)
install -v -d -m755 /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-rhizome.conf << EOF
# Rhizome OS: arranque gráfico con entrada automática (scripts/blfs/11-entrada-automatica.sh)
[Seat:*]
# La sesión por defecto: Xfce (/usr/share/xsessions/xfce.desktop)
user-session=xfce
# Al arrancar, entra solo como este usuario, sin esperar (0 segundos), en Xfce
autologin-user=$USUARIO
autologin-user-timeout=0
autologin-session=xfce
# El envoltorio de las sesiones: el de LightDM, más xinitrc.d (lo de arriba)
session-wrapper=/etc/lightdm/Xsession
EOF
sed 's/^/  /' /etc/lightdm/lightdm.conf.d/50-rhizome.conf

echo "== Entrar sin contraseña desde la pantalla de entrada (grupo nopasswdlogin)"
getent group nopasswdlogin > /dev/null || groupadd -r nopasswdlogin
usermod -aG nopasswdlogin "$USUARIO"
# La línea va después de pam_nologin (si /etc/nologin existe, no entra nadie) y de pam_env, y antes de pam_unix (la
# contraseña). «sufficient»: si el usuario está en el grupo, basta y PAM no sigue; si no, sigue y pide la contraseña
if ! grep -q 'pam_succeed_if.so user ingroup nopasswdlogin' /etc/pam.d/lightdm; then
    sed -i '/^auth\s\+required\s\+pam_env\.so/a # Rhizome OS: los del grupo nopasswdlogin entran sin contraseña (scripts/blfs/11-entrada-automatica.sh)\nauth      sufficient pam_succeed_if.so user ingroup nopasswdlogin' /etc/pam.d/lightdm
fi
grep -q 'pam_succeed_if.so user ingroup nopasswdlogin' /etc/pam.d/lightdm \
    || { echo "  No se pudo añadir la línea a /etc/pam.d/lightdm (¿ha cambiado el fichero?)"; exit 1; }
grep -E '^auth' /etc/pam.d/lightdm | sed 's/^/  /'

echo "== Arranque gráfico"
# lightdm.service ya está activado (make install-lightdm), pero solo arranca con graphical.target
systemctl enable lightdm.service
systemctl set-default graphical.target

echo "== Comprobación"
echo "  objetivo por defecto: $(systemctl get-default)"
echo "  lightdm.service: $(systemctl is-enabled lightdm.service)"
bash -n /etc/lightdm/Xsession && echo "  /etc/lightdm/Xsession: sintaxis correcta; leerá: $(ls /etc/X11/xinit/xinitrc.d/ 2>/dev/null | tr '\n' ' ')"
echo "  $(id "$USUARIO")"
