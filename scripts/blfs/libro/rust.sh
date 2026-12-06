# Rustc-1.97.1
# id: rust
# descarga: https://static.rust-lang.org/dist/rustc-1.97.1-src.tar.xz
# md5: c6fc3febcd3b1235cf4f00c3e05559b3
# obligatorias: CMake-4.4.2, cURL-8.21.0
# recomendadas: libssh2-1.11.1, LLVM-22.1.8, The Bash Shell Startup Files
# opcionales: GDB-17.2, GCC-16.2.0

# --- bloque 1 (como root) ---
mkdir -pv /opt/rustc-1.97.1      &&
ln -svfn rustc-1.97.1 /opt/rustc

# --- bloque 2 ---
cat << EOF > bootstrap.toml
# See bootstrap.toml.example for more possible options,
# and see src/bootstrap/defaults/bootstrap.dist.toml for a few options
# automatically set when building from a release tarball
# (unfortunately, we have to override many of them).

# Tell x.py that the editors have reviewed the content of this file
# and updated it to follow the major changes of the building system,
# so x.py will not warn users to review that information.
change-id = 154587

[llvm]
# When using the system installed copy of LLVM, prefer the shared libraries
link-shared = true

# If building the shipped LLVM source, only enable the x86 target
# instead of all the targets supported by LLVM.
targets = "X86"

[build]
description = "for BLFS 13.1"

# Omit the documentation to save time and space (the default is to build them).
docs = false

# Only install these extended tools. Cargo, clippy, rustdoc, and rustfmt
# are installed by a default rustup installation, and rust-src is needed
# to build the Rust code in Linux kernel (in case you need such a kernel
# feature).
tools = ["cargo", "clippy", "rustdoc", "rustfmt", "src"]

[install]
prefix = "/opt/rustc-1.97.1"
docdir = "share/doc/rustc-1.97.1"

[rust]
channel = "stable"

# Enable the same optimizations as the official upstream build.
lto = "thin"
codegen-units = 1

# Don't build llvm-bitcode-linker which is only useful for the NVPTX
# backend that we don't enable.
llvm-bitcode-linker = false

[target.x86_64-unknown-linux-gnu]
llvm-config = "/usr/bin/llvm-config"

[target.i686-unknown-linux-gnu]
llvm-config = "/usr/bin/llvm-config"
EOF

# --- bloque 3 ---
export LIBSSH2_SYS_USE_PKG_CONFIG=1
export LIBSQLITE3_SYS_USE_PKG_CONFIG=1
./x.py build

# --- bloque 4 ---
mkdir fake-git && ln -sv /usr/bin/false fake-git/git

# --- bloque 5 ---
PATH+=:$PWD/fake-git \
./x.py test --no-fail-fast | tee rustc-testlog

# --- bloque 6 ---
grep '^test result:' rustc-testlog |
 awk '{sum1 += $4; sum2 += $6} END { print sum1 " passed; " sum2 " failed" }'

# --- bloque 7 (como root) ---
./x.py install

# --- bloque 8 (como root) ---
rm -fv /opt/rustc-1.97.1/share/doc/rustc-1.97.1/*.old   &&
install -vm644 README.md                                \
               /opt/rustc-1.97.1/share/doc/rustc-1.97.1 &&

install -vdm755 /usr/share/zsh/site-functions      &&
ln -sfv /opt/rustc/share/zsh/site-functions/_cargo \
        /usr/share/zsh/site-functions

mv -v /etc/bash_completion.d/cargo /usr/share/bash-completion/completions

# --- bloque 9 ---
unset LIB{SSH2,SQLITE3}_SYS_USE_PKG_CONFIG

# --- bloque 10 (como root) ---
cat > /etc/profile.d/rustc.sh << "EOF"
# Begin /etc/profile.d/rustc.sh

pathprepend /opt/rustc/bin           PATH

# End /etc/profile.d/rustc.sh
EOF

# --- bloque 11 ---
source /etc/profile.d/rustc.sh
