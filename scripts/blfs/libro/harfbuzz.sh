# harfBuzz-14.3.1
# id: harfbuzz
# descarga: https://github.com/harfbuzz/harfbuzz/releases/download/14.3.1/harfbuzz-14.3.1.tar.xz
# md5: 4baccda978c92e5f27702ed8b3ceefa7
# obligatorias: -
# recomendadas: FreeType-2.14.3, GLib-2.88.3, Graphite2-1.3.14, texlive-20260301-source, LibreOffice-26.2.5, icu-78.3
# opcionales: Cairo-1.18.4, Git-2.55.0, GTK-Doc-1.36.1, GLEW-2.3.1, Mesa-26.1.7

# --- bloque 1 ---
mkdir build &&
cd    build &&

meson setup ..             \
      --prefix=/usr        \
      --buildtype=release  \
      -D graphite2=enabled &&
ninja

# --- bloque 2 (como root) ---
ninja install
