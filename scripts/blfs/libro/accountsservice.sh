# AccountsService-26.27.3
# id: accountsservice
# descarga: https://gitlab.freedesktop.org/accountsservice/accountsservice/-/archive/26.27.3/accountsservice-26.27.3.tar.bz2
# md5: 61f56055b9d4564ad29bab799222e386
# obligatorias: Polkit-127
# recomendadas: GLib-2.88.3, Systemd-261.2, Vala-0.56.19
# opcionales: GTK-Doc-1.36.1, xmlto-0.0.29, dbusmock-0.38.1, PyGObject-3.56.3

# --- bloque 1 ---
sed -i '/^SIMULATED_SYSTEM_LOCALE/s/en_IE.UTF-8/en_HK.iso88591/' tests/test-daemon.py

# --- bloque 2 ---
mkdir build &&
cd    build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D admin_group=adm

# --- bloque 3 ---
ninja

# --- bloque 4 (como root) ---
ninja install

# --- bloque 5 (como root) ---
cat > /etc/polkit-1/rules.d/40-adm.rules << "EOF"
polkit.addAdminRule(function(action, subject) {
   return ["unix-group:adm"];
   });
EOF
