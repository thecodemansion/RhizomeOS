# Cython-3.2.9
# id: cython
# descarga: https://github.com/cython/cython/releases/download/3.2.9/cython-3.2.9.tar.gz
# md5: 775ad752cdb021193f3ef323228388d5
# obligatorias: -
# recomendadas: -
# opcionales: GDB-17.2, Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user Cython
