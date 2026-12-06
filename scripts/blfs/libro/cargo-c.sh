# cargo-c-0.10.24
# id: cargo-c
# descarga: https://github.com/lu-zero/cargo-c/archive/v0.10.24/cargo-c-0.10.24.tar.gz
# md5: b6247bf8f5eac962f001ee8a37f1c25f
# obligatorias: Rustc-1.97.1
# recomendadas: libssh2-1.11.1
# opcionales: -

# --- bloque 1 ---
curl -fLO https://github.com/lu-zero/cargo-c/releases/download/v0.10.24/Cargo.lock

# --- bloque 2 ---
export LIBSSH2_SYS_USE_PKG_CONFIG=1    &&
export LIBSQLITE3_SYS_USE_PKG_CONFIG=1 &&

cargo build --release

# --- bloque 3 (como root) ---
install -vm755 target/release/cargo-{capi,cbuild,cinstall,ctest} /usr/bin/

# --- bloque 4 ---
unset LIB{SSH2,SQLITE3}_SYS_USE_PKG_CONFIG
