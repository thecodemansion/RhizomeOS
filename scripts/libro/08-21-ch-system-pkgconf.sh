# 8.21. Pkgconf-3.0.5
# id: ch-system-pkgconf
# paquete: pkgconf-3.0.5.tar.xz
# avisos: TESTS

# --- bloque 1 ---
tar -xf ../meson-1.12.0.tar.gz

# --- bloque 2 ---
mkdir build
cd    build

python3 ../meson-1.12.0/meson.py setup --prefix=/usr --buildtype=release ..

# --- bloque 3 ---
ninja

# --- bloque 4 --- tests
ninja test

# --- bloque 5 ---
ninja install
mv /usr/share/doc/pkgconf{,-3.0.5}

# --- bloque 6 ---
ln -sv pkgconf   /usr/bin/pkg-config
ln -sv pkgconf.1 /usr/share/man/man1/pkg-config.1
