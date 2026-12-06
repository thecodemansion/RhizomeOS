# 9.6. Configuring the Linux Console
# id: ch-config-console

# --- bloque 1 ---
echo FONT=Lat2-Terminus16 > /etc/vconsole.conf

# --- bloque 2 ---
cat > /etc/vconsole.conf << "EOF"
KEYMAP=de-latin1
FONT=Lat2-Terminus16
EOF

# --- bloque 3 ---
localectl set-keymap MAP

# --- bloque 4 ---
localectl set-x11-keymap LAYOUT [MODEL] [VARIANT] [OPTIONS]
