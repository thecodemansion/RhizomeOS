# libusb-1.0.30
# id: libusb
# descarga: https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2
# md5: b0b0bacc2c6919515db8e863f0517db8
# obligatorias: -
# recomendadas: -
# opcionales: Doxygen-1.18.0, Umockdev-0.19.8

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 ---
pushd doc                &&
  doxygen -u doxygen.cfg &&
  make docs              &&
popd

# --- bloque 3 (como root) ---
make install

# --- bloque 4 (como root) ---
install -v -d -m755 /usr/share/doc/libusb-1.0.30/apidocs &&
install -v -m644    doc/api-1.0/* \
                    /usr/share/doc/libusb-1.0.30/apidocs
