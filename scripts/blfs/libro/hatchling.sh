# Hatchling-1.32.0
# id: hatchling
# descarga: https://files.pythonhosted.org/packages/source/h/hatchling/hatchling-1.32.0.tar.gz
# md5: e5870c28ce4403c12b3d9a4a4f8866fe
# obligatorias: Pathspec-1.1.1, Pluggy-1.6.0, Tomlkit-0.15.1, Trove-Classifiers-2026.6.1.19
# recomendadas: -
# opcionales: -

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user hatchling
