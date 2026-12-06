# Trove-Classifiers-2026.6.1.19
# id: trove-classifiers
# descarga: https://files.pythonhosted.org/packages/source/t/trove_classifiers/trove_classifiers-2026.6.1.19.tar.gz
# md5: fb231b2e9492a5d34fb9bec0250f0f55
# obligatorias: -
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
sed -i '/calver/s/^/#/;$iversion="2026.6.1.19"' setup.py

# --- bloque 2 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 3 (como root) ---
pip3 install --no-index --find-links dist --no-user trove-classifiers
