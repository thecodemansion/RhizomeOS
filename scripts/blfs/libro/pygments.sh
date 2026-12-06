# Pygments-2.20.0
# id: pygments
# descarga: https://files.pythonhosted.org/packages/source/P/Pygments/pygments-2.20.0.tar.gz
# md5: 358297d0a1db8e4beff8eebc0620960e
# obligatorias: Hatchling-1.32.0
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user Pygments

# --- bloque 3 ---
python3 -m venv --system-site-packages testenv &&
testenv/bin/pip3 install wcag-contrast-ratio   &&
testenv/bin/python -m pytest
