# 8.85. Cleaning Up
# id: ch-system-cleanup

# --- bloque 1 ---
rm -rf /tmp/{*,.*}

# --- bloque 2 ---
find /usr/lib /usr/libexec -name \*.la -delete

# --- bloque 3 ---
find /usr -depth -name $(uname -m)-lfs-linux-gnu\* | xargs rm -rf

# --- bloque 4 ---
userdel -r tester
