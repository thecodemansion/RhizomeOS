# Tomlkit-0.15.1
# id: tomlkit
# descarga: https://files.pythonhosted.org/packages/source/t/tomlkit/tomlkit-0.15.1.tar.gz
# md5: 8e5245fd4099c9a6f99774b24a4591ae
# obligatorias: Poetry-core-2.4.1
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user tomlkit

# --- bloque 3 ---
python3 -m venv --system-site-packages testenv &&
testenv/bin/pip3 install pytest-cov            &&
testenv/bin/python -m pytest
