# 8.34. Sed-4.10
# id: ch-system-sed
# paquete: sed-4.10.tar.xz
# avisos: TESTS

# --- bloque 1 ---
./configure --prefix=/usr

# --- bloque 2 ---
make
make html

# --- bloque 3 --- tests
chown -R tester .
su tester -c "PATH=$PATH make check"

# --- bloque 4 ---
make install
install -vDm644 doc/sed.html -t /usr/share/doc/sed-4.10
