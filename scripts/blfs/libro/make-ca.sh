# make-ca-1.16.1
# id: make-ca
# descarga: https://github.com/lfs-book/make-ca/archive/v1.16.1/make-ca-1.16.1.tar.gz
# md5: bf9cea2d24fc5344d4951b49f275c595
# obligatorias: p11-kit-0.26.5, libtasn1-4.21.0
# recomendadas: -
# opcionales: NSS-3.126

# --- bloque 1 ---
sed '/mktemp/s/-t //' -i make-ca

# --- bloque 2 (como root) ---
make install &&
install -vdm755 /etc/ssl/local

# --- bloque 3 (como root) ---
/usr/sbin/make-ca -g

# --- bloque 4 (como root) ---
systemctl enable update-pki.timer

# --- bloque 5 ---
wget http://www.cacert.org/certs/root.crt &&
wget http://www.cacert.org/certs/class3.crt &&
openssl x509 -in root.crt -text -fingerprint -setalias "CAcert Class 1 root" \
        -addtrust serverAuth -addtrust emailProtection -addtrust codeSigning \
        > /etc/ssl/local/CAcert_Class_1_root.pem &&
openssl x509 -in class3.crt -text -fingerprint -setalias "CAcert Class 3 root" \
        -addtrust serverAuth -addtrust emailProtection -addtrust codeSigning \
        > /etc/ssl/local/CAcert_Class_3_root.pem &&
/usr/sbin/make-ca -r

# --- bloque 6 ---
openssl x509 -in /etc/ssl/certs/Makebelieve_CA_Root.pem \
             -text \
             -fingerprint \
             -setalias "Disabled Makebelieve CA Root" \
             -addreject serverAuth \
             -addreject emailProtection \
             -addreject codeSigning \
       > /etc/ssl/local/Disabled_Makebelieve_CA_Root.pem &&
/usr/sbin/make-ca -r

# --- bloque 7 ---
export _PIP_STANDALONE_CERT=/etc/pki/tls/certs/ca-bundle.crt

# --- bloque 8 (como root) ---
mkdir -pv /etc/profile.d &&
cat > /etc/profile.d/pythoncerts.sh << "EOF"
# Begin /etc/profile.d/pythoncerts.sh

export _PIP_STANDALONE_CERT=/etc/pki/tls/certs/ca-bundle.crt

# End /etc/profile.d/pythoncerts.sh
EOF
