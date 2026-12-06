# 8.58. Setuptools-84.0.0
# id: ch-system-setuptools
# paquete: setuptools-84.0.0.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist setuptools
