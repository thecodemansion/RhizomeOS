# BLFS · El kernel con «user namespaces» (USER_NS). Se ejecuta DENTRO del LFS, antes de bubblewrap (fase B).
#
# Un «user namespace» deja a un proceso normal tener su propio root DENTRO de una caja: dentro puede montar sus
# carpetas, quitarse la red o cambiar de PID, y fuera sigue siendo el usuario de siempre, sin ningún permiso más.
# Con eso, bubblewrap (la página de BLFS pide NAMESPACES y USER_NS) hace cajas sin ser root. Quien lo usa aquí
# es glycin: GTK abre cada imagen con un decodificador escrito en Rust y metido en una caja sin red y sin acceso
# a los archivos del usuario, porque leer imágenes es por donde entran muchos ataques. Las cajas de los agentes
# podrán usarlo también.
# El make defconfig del capítulo 10 ya trae NAMESPACES y los de PID, red, IPC y UTS, pero no el de usuario.
# Debian y Ubuntu lo traen activado.
# La opción también está añadida en scripts/cap10-arranque.sh, para que un LFS nuevo ya la traiga.
#
# Como en 04 y 07: se recompila solo lo que cambia y el kernel que había pasa a ser el «anterior».
cd /sources/linux-7.1.8
K=vmlinuz-7.1.8-lfs-13.1-systemd
NUEVAS="USER_NS"

echo "== Las opciones nuevas"
for o in $NUEVAS; do scripts/config -e $o; done
make olddefconfig
mal=0
for o in $NUEVAS NAMESPACES PID_NS NET_NS SECCOMP_FILTER DRM_VGEM INPUT_EVDEV NF_TABLES SECURITY_LANDLOCK; do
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
if grep -q '^CONFIG_USER_NS=y$' /boot/config-7.1.8; then echo "  el de /boot ya es de este script: el anterior se deja"
else cp -v /boot/$K /boot/$K.anterior; fi
cp -v arch/x86/boot/bzImage /boot/$K
cp -v System.map /boot/System.map-7.1.8
cp -v .config /boot/config-7.1.8
chown -R 0:0 /sources/linux-7.1.8
grep -q '\.anterior' /boot/grub/grub.cfg || { echo "Falta la entrada del kernel anterior en GRUB (la pone 04)"; exit 1; }
ls -l /boot/$K /boot/$K.anterior | awk '{print "  " $5 "  " $9}'
