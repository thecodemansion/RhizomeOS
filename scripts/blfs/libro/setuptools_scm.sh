# Setuptools_scm-10.1.2
# id: setuptools_scm
# descarga: https://files.pythonhosted.org/packages/source/s/setuptools_scm/setuptools_scm-10.1.2.tar.gz
# md5: fc7dfeae0b61636e3705547acc9f3276
# obligatorias: vcs_versioning-2.2.4
# recomendadas: -
# opcionales: build-1.5.1, Git-2.55.0, Mercurial-7.2.4, Pytest-9.1.1, Sudo-1.9.17p2

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user setuptools_scm

# --- bloque 3 ---
python3 -m venv --system-site-packages testenv &&
testenv/bin/pip3 install --group test          &&
TZ=UTC HOME= testenv/bin/python3 -m pytest
