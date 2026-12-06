# Pluggy-1.6.0
# id: pluggy
# descarga: https://files.pythonhosted.org/packages/source/p/pluggy/pluggy-1.6.0.tar.gz
# md5: 54391218af778acb006c2d915085d469
# obligatorias: -
# recomendadas: Setuptools_scm-10.1.2
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user pluggy
