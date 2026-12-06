# libnftnl-1.3.2
# id: libnftnl
# descarga: https://www.netfilter.org/projects/libnftnl/files/libnftnl-1.3.2.tar.xz
# md5: eb98e6c483ed16f08f4e81e7d279df5d
# obligatorias: libmnl-1.0.5
# recomendadas: -
# opcionales: -
# Receta propia (BLFS no la trae): ver LEEME.md. La biblioteca con la que nft habla con nf_tables del kernel.

# --- bloque 1 ---
./configure --prefix=/usr --disable-static &&
make

# --- bloque 2 (como root) ---
make install
