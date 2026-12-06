# 8.76. Jinja2-3.1.6
# id: ch-system-jinja2
# paquete: jinja2-3.1.6.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist Jinja2
