# BLFS · Ajustes de Xorg, de la página «Xorg-7 Testing and Configuration». Se ejecuta DENTRO del LFS,
# después de construir Xorg.
#
# Xorg se configura solo casi siempre: busca la tarjeta, le pone el driver «modesetting» y toma el teclado y
# el ratón por libinput. Dos cosas no las adivina: en Hyper-V, cuál es la pantalla (abajo), y la
# distribución del teclado: por defecto es la de EE. UU. Aquí, la española, la misma que la consola
# (KEYMAP=es en /etc/vconsole.conf, capítulo 9). Es lo que haría «localectl set-x11-keymap es»; en el
# chroot no hay systemd-localed que lo escriba, así que se escribe el archivo, con el ejemplo del libro.
#   terminate:ctrl_alt_bksp   Ctrl+Alt+Retroceso cierra X a la fuerza: la salida de emergencia mientras se prueba
mkdir -pv /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/00-teclado.conf << "EOF"
# Rhizome OS: teclado español en X, como en la consola (scripts/blfs/08-x11-ajustes.sh)
Section "InputClass"
        Identifier "Teclado del sistema"
        MatchIsKeyboard "yes"
        Option "XkbLayout" "es"
        Option "XkbOptions" "terminate:ctrl_alt_bksp"
EndSection
EOF
chmod 644 /etc/X11/xorg.conf.d/00-teclado.conf

# La pantalla en Hyper-V. Sin esto, X arranca y se cierra con «no screens found» (comprobado el 06-12-2026):
#   - Para X, la tarjeta principal es la VGA PCI que Hyper-V emula para la BIOS (1414:5353), pero esa no la
#     maneja ningún driver del kernel: la pantalla de verdad, hyperv_drm, cuelga del bus de Hyper-V (VMBus),
#     y X la ve como un dispositivo «de plataforma», o sea, como una segunda GPU sin pantalla principal.
#   - Además hay otra tarjeta DRM, la de VGEM (07), así que no vale decir «usa /dev/dri/card0».
# Una sección OutputClass dice «si el driver del kernel es hyperv_drm, esa es la GPU principal». Solo actúa si
# hyperv_drm está: en otra máquina no hace nada.
cat > /etc/X11/xorg.conf.d/10-hyperv.conf << "EOF"
# Rhizome OS: la pantalla de Hyper-V es la GPU principal (scripts/blfs/08-x11-ajustes.sh)
Section "OutputClass"
        Identifier "Pantalla de Hyper-V"
        MatchDriver "hyperv_drm"
        Driver "modesetting"
        Option "PrimaryGPU" "yes"
EndSection
EOF
chmod 644 /etc/X11/xorg.conf.d/10-hyperv.conf

# La tecla «Pet Sis» mágica (SysRq), que el libro aconseja antes de probar X: si X se queda colgado con el
# teclado, Alt+PetSis+R devuelve el teclado a la consola y Ctrl+Alt+F2 lleva a otra terminal. El 4 deja
# solo esa función (no las de reiniciar o matar procesos). Para siempre, en /etc/sysctl.d.
cat > /etc/sysctl.d/50-sysrq.conf << "EOF"
# Rhizome OS: SysRq solo para devolver el teclado (Alt+PetSis+R), por si X se cuelga
kernel.sysrq = 4
EOF

echo "== Comprobación"
cat /etc/X11/xorg.conf.d/00-teclado.conf /etc/X11/xorg.conf.d/10-hyperv.conf | sed 's/^/  /'
ls /usr/share/X11/xkb/symbols/es >/dev/null && echo "  la distribución «es» existe en xkeyboard-config"
