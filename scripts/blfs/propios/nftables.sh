# nftables-1.1.7
# id: nftables
# descarga: https://www.netfilter.org/projects/nftables/files/nftables-1.1.7.tar.xz
# md5: 97a41dd161157440cf19e9f848834166
# obligatorias: libmnl-1.0.5, libnftnl-1.3.2
# recomendadas: Jansson-2.15.1
# opcionales: -
# Receta propia (BLFS no la trae): ver LEEME.md.
#   --with-json:          «nft -j» lee y escribe las reglas en JSON, que es como las manejarán los agentes (Jansson)
#   --with-cli=readline:  la consola interactiva («nft -i») con readline, que ya está en el LFS (por defecto pide libedit)
#   --with-unitdir:       instala nftables.service, la unidad de systemd del propio proyecto: carga
#                         /etc/nftables/rules/main.nft al arrancar, antes de que haya red
# Las páginas de manual vienen ya hechas en el paquete, así que no hace falta asciidoc.

# --- bloque 1 ---
./configure --prefix=/usr        \
            --sysconfdir=/etc    \
            --disable-static     \
            --with-json          \
            --with-cli=readline  \
            --with-unitdir=/usr/lib/systemd/system &&
make

# --- bloque 2 (como root) ---
make install
