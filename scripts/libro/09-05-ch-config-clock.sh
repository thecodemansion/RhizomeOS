# 9.5. Configuring the System Clock
# id: ch-config-clock

# --- bloque 1 ---
cat > /etc/adjtime << "EOF"
0.0 0 0.0
0
LOCAL
EOF

# --- bloque 2 ---
timedatectl set-local-rtc 1

# --- bloque 3 ---
timedatectl set-time YYYY-MM-DD HH:MM:SS

# --- bloque 4 ---
timedatectl set-timezone TIMEZONE

# --- bloque 5 ---
timedatectl list-timezones

# --- bloque 6 ---
systemctl disable systemd-timesyncd
