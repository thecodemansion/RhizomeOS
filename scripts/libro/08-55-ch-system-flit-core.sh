# 8.55. Flit-Core-4.0.2
# id: ch-system-flit-core
# paquete: flit_core-4.0.2.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist flit_core
