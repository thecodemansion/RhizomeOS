# BLFS · Recompilar el kernel con lo que le falta a nftables para el cortafuegos. Se ejecuta DENTRO del LFS.
#
# El kernel del capítulo 10 ya trae lo básico de nftables (tablas, conntrack, reject, y casar paquetes por
# socket y cgroup). Le faltan cosas que pide un cortafuegos de verdad y, más adelante, los agentes:
#   NFT_LOG + NF_LOG_SYSLOG  apuntar en el registro del kernel lo que se descarta (nf_log_syslog era módulo:
#                            pasa a ir dentro, como casi todo en este kernel sin initramfs)
#   NFT_LIMIT                limitar el ritmo («como mucho 5 avisos por minuto»), para que el registro no se llene
#   NFT_QUOTA                cuotas de tráfico: «este agente, como mucho 500 MB»
#   NFT_NAT + NFT_MASQ       NAT: dar salida a la red de los agentes desde su propio espacio de red
#   NFT_FIB_INET (+IPV4/6)   comprobar que un paquete llega por la interfaz que toca (contra la suplantación)
# Las mismas opciones están añadidas en scripts/cap10-arranque.sh, para que un LFS nuevo ya las traiga.
#
# El código del kernel se guardó en /sources/linux-7.1.8 con lo compilado (capítulo 10). Al cambiar unas pocas
# opciones, «make» solo recompila lo que depende de ellas: unos minutos, no la media hora del principio.
# El kernel que había se guarda como .anterior y GRUB gana una entrada para arrancarlo, por si el nuevo falla.
cd /sources/linux-7.1.8
K=vmlinuz-7.1.8-lfs-13.1-systemd

echo "== Las opciones nuevas"
scripts/config -e NFT_LOG -e NF_LOG_SYSLOG -e NFT_LIMIT -e NFT_QUOTA -e NFT_NAT -e NFT_MASQ \
               -e NFT_FIB_INET -e NFT_FIB_IPV4 -e NFT_FIB_IPV6
make olddefconfig
mal=0
for o in NFT_LOG NF_LOG_SYSLOG NFT_LIMIT NFT_QUOTA NFT_NAT NFT_MASQ NFT_FIB_INET NFT_FIB_IPV4 NFT_FIB_IPV6 \
         NF_TABLES NFT_CT NFT_SOCKET NFT_REJECT HYPERV_STORAGE SECURITY_LANDLOCK; do
    if grep -q "^CONFIG_$o=y$" .config; then echo "  sí  $o"; else echo "  FALTA $o"; mal=1; fi
done
[ $mal -eq 0 ] || { echo "La configuración no ha quedado como se pidió: paro antes de compilar"; exit 1; }

echo "== Compilar (solo lo que cambia)"
inicio=$(date +%s)
make -j"$(nproc)"
make modules_install
echo "  compilado en $(( $(date +%s) - inicio )) s"

echo "== Instalar: el kernel que había pasa a ser el «anterior»"
# Solo la primera vez: si este script se vuelve a ejecutar, el «anterior» tiene que seguir siendo el del capítulo 10,
# el que se sabe que arranca, y no el que acaba de salir de aquí.
if [ -e /boot/$K.anterior ]; then echo "  ya hay un kernel anterior guardado: se deja"
else cp -v /boot/$K /boot/$K.anterior; fi
cp -v arch/x86/boot/bzImage /boot/$K
cp -v System.map /boot/System.map-7.1.8
cp -v .config /boot/config-7.1.8
chown -R 0:0 /sources/linux-7.1.8

echo "== GRUB: una entrada para el kernel anterior (una sola vez)"
if grep -q '\.anterior' /boot/grub/grub.cfg; then
    echo "  ya la tiene"
else
    raiz=$(grep -o 'root=PARTUUID=[^ ]*' /boot/grub/grub.cfg | head -1)
    [ -n "$raiz" ] || { echo "No encuentro root=PARTUUID en grub.cfg"; exit 1; }
    cat >> /boot/grub/grub.cfg << EOF

menuentry "Rhizome OS (LFS 13.1-systemd), Linux 7.1.8 (kernel anterior)" {
        linux   /boot/$K.anterior $raiz ro
}
EOF
    echo "  añadida"
fi
grep '^menuentry' /boot/grub/grub.cfg | sed 's/^/  /'
ls -l /boot/$K /boot/$K.anterior | awk '{print "  " $5 "  " $9}'
