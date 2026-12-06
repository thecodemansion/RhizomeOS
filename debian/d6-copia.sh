#!/bin/bash
# D6 · Copia de fábrica: una instantánea de btrfs, de solo lectura, del sistema recién hecho (@).
# Es la base de «todo se puede deshacer»: una instantánea no copia nada al hacerse (comparte los datos
# hasta que cambian), así que es instantánea y casi no ocupa. Se hace antes del primer arranque, para
# que quede limpia: sin machine-id, sin logs y sin nombre todavía.
# Al final desmonta el disco, para que D7 pueda arrancarlo en Hyper-V.
source "$(dirname "$0")/comun.sh"
capitulo D6 "Copia de fábrica"
montar

NOMBRE=fabrica-$(date +%Y%m%d)
if [ -e "$R/.snapshots/$NOMBRE" ]; then
    echo "Ya existe la copia $NOMBRE"
else
    btrfs subvolume snapshot -r "$R" "$R/.snapshots/$NOMBRE"
fi
btrfs subvolume list "$R"
btrfs filesystem du -s "$R" "$R/.snapshots/$NOMBRE" 2>/dev/null || true

desmontar
echo "Disco desmontado: listo para Hyper-V (debian\\hyperv.ps1)"
