# Pathspec-1.1.1
# id: pathspec
# descarga: https://files.pythonhosted.org/packages/source/p/pathspec/pathspec-1.1.1.tar.gz
# md5: c762d0a00d6cfc9de003e02d5072b26a
# obligatorias: -
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user pathspec
