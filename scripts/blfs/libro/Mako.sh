# Mako-1.4.1
# id: Mako
# descarga: https://files.pythonhosted.org/packages/source/M/Mako/mako-1.4.1.tar.gz
# md5: 9c09a897c23a34df7ba614ec2d7229e1
# obligatorias: -
# recomendadas: -
# opcionales: Pytest-9.1.1

# --- bloque 1 ---
pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD

# --- bloque 2 (como root) ---
pip3 install --no-index --find-links dist --no-user Mako
