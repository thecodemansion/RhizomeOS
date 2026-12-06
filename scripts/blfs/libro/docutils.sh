# docutils-0.23
# id: docutils
# descarga: https://files.pythonhosted.org/packages/source/d/docutils/docutils-0.23.tar.gz
# md5: 39d10acfd1fc81b87f5de84418b88be9
# obligatorias: -
# recomendadas: -
# opcionales: -

# --- bloque 1 (como root) ---
for f in /usr/bin/rst*.py; do
  rm -fv /usr/bin/$(basename $f .py)
done

# --- bloque 2 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 3 (como root) ---
pip3 install --no-index --find-links dist --no-user docutils
