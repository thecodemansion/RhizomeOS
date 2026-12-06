# lxml-6.1.1
# id: lxml
# descarga: https://files.pythonhosted.org/packages/source/l/lxml/lxml-6.1.1.tar.gz
# md5: 6bbd3674ecba1340b08c9180afef1829
# obligatorias: libxslt-1.1.45
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user lxml
