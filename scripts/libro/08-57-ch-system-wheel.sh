# 8.57. Wheel-0.48.0
# id: ch-system-wheel
# paquete: wheel-0.48.0.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist wheel
