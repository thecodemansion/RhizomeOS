# Poetry-core-2.4.1
# id: poetry-core
# descarga: https://files.pythonhosted.org/packages/source/p/poetry_core/poetry_core-2.4.1.tar.gz
# md5: 6c4fb726467b1e270892f51c54c392ba
# obligatorias: -
# recomendadas: -
# opcionales: Pytest-9.1.1, build-1.5.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user poetry-core

# --- bloque 3 ---
python3 -m venv --system-site-packages testenv                &&
testenv/bin/pip3 install pytest-{cov,mock} tomli-w virtualenv &&
testenv/bin/python -m pytest
