# 8.49. OpenSSL-4.0.1
# id: ch-system-openssl
# paquete: openssl-4.0.1.tar.gz
# avisos: TESTS

# --- bloque 1 ---
./config --prefix=/usr         \
         --openssldir=/etc/ssl \
         --libdir=lib          \
         shared                \
         zlib-dynamic

# --- bloque 2 ---
make

# --- bloque 3 --- tests
make test

# --- bloque 4 ---
make INSTALL_LIBS= MANSUFFIX=ssl install

# --- bloque 5 ---
mv -v /usr/share/doc/openssl /usr/share/doc/openssl-4.0.1

# --- bloque 6 ---
cp -vfr doc/* /usr/share/doc/openssl-4.0.1
