# BLFS · Recompilar el kernel con lo que piden X11 y Mesa. Se ejecuta DENTRO del LFS, antes de construir Xorg.
#
# Lo que pide el libro en las páginas de cada paquete («Kernel Configuration»):
#   DRM_VGEM      Mesa: sin una tarjeta con 3D (Hyper-V no la da), el dibujo lo hace la CPU con llvmpipe, y
#                 para eso hace falta el «Virtual GEM provider». Sin él, los programas de X fallan con un
#                 críptico «couldn't get an RGB, Double-buffered visual». El libro lo quiere dentro del
#                 kernel y no como módulo: como módulo nadie lo carga solo.
#   INPUT_EVDEV   libevdev y libinput: el teclado y el ratón llegan a X por /dev/input/event*
#   INPUT_UINPUT  libinput: dispositivos de entrada hechos por programas (/dev/uinput)
# Lo que ya estaba desde el capítulo 10: DRM (la pantalla, con DRM_HYPERV, la de Hyper-V), el teclado
# (HYPERV_KEYBOARD) y el ratón (HID_HYPERV_MOUSE) de Hyper-V.
# Las mismas opciones están añadidas en scripts/cap10-arranque.sh, para que un LFS nuevo ya las traiga.
#
# Como en 04: se recompila solo lo que cambia y el kernel que había pasa a ser el «anterior», con su
# entrada en GRUB (si ya hay uno guardado, el de 04, se sobrescribe con el actual, el que se sabe que arranca).
cd /sources/linux-7.1.8
K=vmlinuz-7.1.8-lfs-13.1-systemd
NUEVAS="DRM_VGEM INPUT_EVDEV INPUT_UINPUT"

echo "== Las opciones nuevas"
for o in $NUEVAS; do scripts/config -e $o; done
make olddefconfig
mal=0
for o in $NUEVAS DRM DRM_HYPERV HYPERV_KEYBOARD HID_HYPERV_MOUSE NF_TABLES NFT_LOG SECURITY_LANDLOCK; do
    if grep -q "^CONFIG_$o=y$" .config; then echo "  sí  $o"; else echo "  FALTA $o"; mal=1; fi
done
[ $mal -eq 0 ] || { echo "La configuración no ha quedado como se pidió: paro antes de compilar"; exit 1; }

echo "== Compilar (solo lo que cambia)"
inicio=$(date +%s)
make -j"$(nproc)"
make modules_install
echo "  compilado en $(( $(date +%s) - inicio )) s"

echo "== Instalar: el kernel que había pasa a ser el «anterior»"
# Si el de /boot ya es de este script (se relanza), no se toca el anterior: tiene que seguir siendo uno que arrancó
if grep -q '^CONFIG_DRM_VGEM=y$' /boot/config-7.1.8; then echo "  el de /boot ya es de este script: el anterior se deja"
else cp -v /boot/$K /boot/$K.anterior; fi
cp -v arch/x86/boot/bzImage /boot/$K
cp -v System.map /boot/System.map-7.1.8
cp -v .config /boot/config-7.1.8
chown -R 0:0 /sources/linux-7.1.8
grep -q '\.anterior' /boot/grub/grub.cfg || { echo "Falta la entrada del kernel anterior en GRUB (la pone 04)"; exit 1; }
ls -l /boot/$K /boot/$K.anterior | awk '{print "  " $5 "  " $9}'
