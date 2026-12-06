# 8.52. Sqlite-3530400
# id: ch-system-sqlite
# paquete: sqlite-autoconf-3530400.tar.gz

# --- bloque 1 ---
python3 -m zipfile -e ../sqlite-doc-3530400.zip .

# --- bloque 2 ---
./configure --prefix=/usr     \
            --disable-static  \
            --enable-fts{4,5} \
            CPPFLAGS="-D SQLITE_ENABLE_COLUMN_METADATA=1 \
                      -D SQLITE_ENABLE_UNLOCK_NOTIFY=1   \
                      -D SQLITE_ENABLE_DBSTAT_VTAB=1     \
                      -D SQLITE_SECURE_DELETE=1"

# --- bloque 3 ---
make LDFLAGS.rpath=""

# --- bloque 4 ---
make install

# --- bloque 5 ---
cp -v -R sqlite-doc-3530400 -T /usr/share/doc/sqlite-3.53.4
