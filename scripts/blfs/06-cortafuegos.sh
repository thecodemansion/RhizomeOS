# BLFS · El cortafuegos, con nftables. Se ejecuta DENTRO del LFS, después de nftables y del kernel nuevo (04).
#
# La idea, la del «Personal Firewall» del libro (que lo hace con iptables): de fuera solo entra lo que se pide
# expresamente; de dentro sale todo. En nftables:
#   - una tabla «inet» vale para IPv4 e IPv6 a la vez (con iptables eran dos: iptables e ip6tables);
#   - cada cadena se engancha a un punto del camino de los paquetes (hook): input, lo que llega a esta máquina;
#     forward, lo que pasaría por ella hacia otra; output, lo que sale de ella;
#   - «policy drop»: lo que no case con ninguna regla se tira, sin contestar (desde fuera parece que no hay nadie).
# Qué entra:
#   - las respuestas a lo que salió de aquí (ct state established,related): sin esto no funcionaría ni una web;
#   - lo que viene de la propia máquina (lo, 127.0.0.1);
#   - ICMP: el ping y, en IPv6, el descubrimiento de vecinos, sin el que IPv6 no funciona;
#   - DHCP: las respuestas del servidor que da la IP;
#   - SSH, puerto 22.
# Lo demás se descarta, y se apunta en el registro del kernel con un límite (5 por minuto) para no llenarlo:
#   journalctl -k | grep descartado
# Más adelante aquí irán las reglas de cada agente (a qué direcciones puede salir), en su propia tabla.
#
# Lo carga nftables.service (la unidad del propio nftables) al arrancar, antes de que haya red.
mkdir -p /etc/nftables/rules
cat > /etc/nftables/rules/main.nft << "EOF"
#!/usr/sbin/nft -f
# Rhizome OS: cortafuegos de la máquina (scripts/blfs/06-cortafuegos.sh). Lo carga nftables.service.
# Ver las reglas cargadas: sudo nft list ruleset   ·   en JSON: sudo nft -j list ruleset

table inet filtro {
    chain entrada {
        type filter hook input priority filter; policy drop;

        ct state established,related accept comment "respuestas a lo que salió de aquí"
        ct state invalid drop
        iif lo accept comment "la propia máquina"

        meta l4proto icmp accept comment "ping"
        meta l4proto ipv6-icmp accept comment "ping y descubrimiento de vecinos (IPv6)"
        udp sport 67 udp dport 68 accept comment "DHCP (IPv4)"
        ip6 saddr fe80::/10 udp sport 547 udp dport 546 accept comment "DHCP (IPv6)"

        tcp dport 22 accept comment "SSH"

        limit rate 5/minute burst 10 packets log prefix "rhizome: descartado: " level info
        counter comment "descartados (por la política)"
    }

    chain reenvio {
        # esta máquina no hace de router
        type filter hook forward priority filter; policy drop;
    }

    chain salida {
        type filter hook output priority filter; policy accept;
    }
}
EOF
chmod 644 /etc/nftables/rules/main.nft

echo "== Las reglas"
cat /etc/nftables/rules/main.nft
echo "== Que se carguen al arrancar"
systemctl enable nftables.service
# Aquí no se cargan: el chroot usa el kernel de WSL, no el de Rhizome. Solo se comprueba que la sintaxis está bien
# (nft -c lo hace sin cambiar nada; si el kernel de WSL no conoce algo, avisa pero no para).
nft -c -f /etc/nftables/rules/main.nft && echo "  nft -c: reglas correctas" \
    || echo "  nft -c no ha podido comprobarlas contra el kernel de WSL: se comprueban al arrancar Rhizome"
