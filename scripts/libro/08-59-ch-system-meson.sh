# 8.59. Meson-1.12.0
# id: ch-system-meson
# paquete: meson-1.12.0.tar.gz

# --- bloque 1 ---
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

# --- bloque 2 ---
pip3 install --no-index --find-links dist meson
install -vDm644 data/shell-completions/bash/meson /usr/share/bash-completion/completions/meson
install -vDm644 data/shell-completions/zsh/_meson /usr/share/zsh/site-functions/_meson
