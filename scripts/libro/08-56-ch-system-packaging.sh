# 8.56. Packaging-26.3
# id: ch-system-packaging
# paquete: packaging-26.3.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist packaging
