# 9.2. General Network Configuration
# id: ch-config-network
# avisos: REEMPLAZAR

# --- bloque 1 ---
systemctl disable systemd-networkd-wait-online

# --- bloque 2 ---
ln -s /dev/null /etc/systemd/network/99-default.link

# --- bloque 3 ---
cat > /etc/systemd/network/10-ether0.link << "EOF"
[Match]
# Change the MAC address as appropriate for your network device
MACAddress=12:34:45:78:90:AB

[Link]
Name=ether0
EOF

# --- bloque 4 ---
cat > /etc/systemd/network/10-eth-static.network << "EOF"
[Match]
Name=>

[Network]
Address=192.168.0.2/24
Gateway=192.168.0.1
DNS=192.168.0.1
Domains=<Your Domain Name>
EOF

# --- bloque 5 ---
cat > /etc/systemd/network/10-eth-dhcp.network << "EOF"
[Match]
Name=<network-device-name>

[Network]
DHCP=ipv4

[DHCPv4]
UseDomains=true
EOF

# --- bloque 6 ---
systemctl disable systemd-resolved

# --- bloque 7 ---
cat > /etc/resolv.conf << "EOF"
# Begin /etc/resolv.conf

domain >
nameserver <IP address of your primary nameserver>
nameserver <IP address of your secondary nameserver>

# End /etc/resolv.conf
EOF

# --- bloque 8 ---
echo "<lfs>" > /etc/hostname

# --- bloque 9 ---
cat > /etc/hosts << "EOF"
# Begin /etc/hosts

> <FQDN> [alias1] [alias2] ...
::1       ip6-localhost ip6-loopback
ff02::1   ip6-allnodes
ff02::2   ip6-allrouters

# End /etc/hosts
EOF
