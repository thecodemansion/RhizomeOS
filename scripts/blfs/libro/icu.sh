# icu-78.3
# id: icu
# descarga: https://github.com/unicode-org/icu/releases/download/release-78.3/icu4c-78.3-sources.tgz
# md5: a7b736b570ef0e180c96a31715a00c78
# obligatorias: -
# recomendadas: -
# opcionales: Doxygen-1.18.0

# --- bloque 1 ---
ldd <application or library> 

# --- bloque 2 ---
readelf -d  <application or library> | grep NEEDED

# --- bloque 3 ---
case $(uname -m) in
  i?86) sed -e "s/U_PLATFORM_IS_LINUX_BASED/__X86_64__ \&\& &/" \
            -i source/test/intltest/ustrtest.cpp ;;
esac

# --- bloque 4 ---
cd source                 &&
./configure --prefix=/usr &&
make

# --- bloque 5 (como root) ---
make install
