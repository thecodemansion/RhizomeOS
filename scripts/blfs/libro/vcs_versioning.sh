# vcs_versioning-2.2.4
# id: vcs_versioning
# descarga: https://files.pythonhosted.org/packages/source/v/vcs_versioning/vcs_versioning-2.2.4.tar.gz
# md5: 4379f311792d41c845f9b86975b1be18
# obligatorias: -
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user vcs_versioning

# --- bloque 3 ---
python3 -m venv --system-site-packages testenv &&
testenv/bin/pip3 install pytest-timeout        &&
HOME= testenv/bin/python3 -m pytest
