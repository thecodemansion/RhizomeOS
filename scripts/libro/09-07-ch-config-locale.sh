# 9.7. Configuring the System Locale
# id: ch-config-locale
# avisos: REEMPLAZAR

# --- bloque 1 ---
locale -a

# --- bloque 2 ---
LC_ALL=<locale name> locale charmap

# --- bloque 3 ---
LC_ALL=<locale name> locale language
LC_ALL=<locale name> locale charmap
LC_ALL=<locale name> locale int_curr_symbol
LC_ALL=<locale name> locale int_prefix

# --- bloque 4 ---
cat > /etc/locale.conf << "EOF"
LANG=<ll>_<CC>.<charmap><@modifiers>
EOF

# --- bloque 5 ---
cat > /etc/profile << "EOF"
# Begin /etc/profile

for i in $(locale); do
  unset ${i%=*}
done

if [[ "$TERM" = linux ]]; then
  export LANG=C.UTF-8
else
  source /etc/locale.conf

  for i in $(locale); do
    key=${i%=*}
    if [[ -v $key ]]; then
      export $key
    fi
  done
fi

# End /etc/profile
EOF

# --- bloque 6 ---
localectl set-locale LANG="<ll>_<CC>.<charmap><@modifiers>"

# --- bloque 7 ---
localectl set-locale LANG="en_US.UTF-8" LC_CTYPE="en_US"
