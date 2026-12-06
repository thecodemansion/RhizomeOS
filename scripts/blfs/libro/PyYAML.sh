# PyYAML-6.0.3
# id: PyYAML
# descarga: https://files.pythonhosted.org/packages/source/P/PyYAML/pyyaml-6.0.3.tar.gz
# md5: dbc6f815cd75160ccf12e470be1c8d6e
# obligatorias: -
# recomendadas: Cython-3.2.9, libyaml-0.2.5
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user PyYAML
