# Recetas propias (fuera del libro)

Paquetes que **BLFS 13.1-systemd no trae** y que Rhizome OS necesita. Tienen el mismo formato que los que
`scripts/extraer-blfs.py` saca del libro (`scripts/blfs/libro/`), así que `blfs-paquete.sh` y `lfs-aplicar.sh`
los tratan igual. La diferencia es de dónde salen los comandos: del `INSTALL` y del `configure --help` de cada paquete.

**Cómo se comprueba la descarga, sin un MD5 del libro.** Se baja el paquete con su firma (`.sig`) de la web oficial y
se verifica con la clave GPG del proyecto. El MD5 que va en la receta es el del archivo que pasó esa verificación, y
desde ahí `blfs-paquete.sh` lo comprueba como cualquier otro.

| Paquete | Por qué | Firma |
|---|---|---|
| libnftnl 1.3.2, nftables 1.1.7 | BLFS solo trae iptables. nftables es lo que lo sustituye desde hace años (Debian lo usa por defecto desde la 10) y lo que limitará la red de cada agente | Netfilter Core Team, `8C5F 7146 A175 7A65 E242 2A94 D70D 1A66 6ACF 2B21` ([clave](https://www.netfilter.org/files/coreteam-gpg-key-0xD70D1A666ACF2B21.txt)); verificada el 06-12-2026 |
