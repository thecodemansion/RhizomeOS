# p11-kit-0.26.5
# id: p11-kit
# descarga: https://github.com/p11-glue/p11-kit/releases/download/0.26.5/p11-kit-0.26.5.tar.xz
# md5: 308306e889850bff08fae74ae7897a21
# obligatorias: -
# recomendadas: libtasn1-4.21.0, make-ca-1.16.1
# opcionales: GTK-Doc-1.36.1, libxslt-1.1.45, NSS-3.126

# --- bloque 1 ---
sed '20,$ d' -i trust/trust-extract-compat &&

cat >> trust/trust-extract-compat << "EOF"
# Copy existing anchor modifications to /etc/ssl/local
/usr/libexec/make-ca/copy-trust-modifications

# Update trust stores
/usr/sbin/make-ca -r
EOF

# --- bloque 2 ---
mkdir p11-build &&
cd    p11-build &&

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D trust_paths=/etc/pki/anchors &&
ninja

# --- bloque 3 (como root) ---
ninja install &&
ln -sfv /usr/libexec/p11-kit/trust-extract-compat \
        /usr/bin/update-ca-certificates

# --- bloque 4 (como root) ---
ln -sfv ./pkcs11/p11-kit-trust.so /usr/lib/libnssckbi.so
