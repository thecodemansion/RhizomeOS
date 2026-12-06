# LLVM-22.1.8
# id: llvm
# descarga: https://github.com/llvm/llvm-project/releases/download/llvmorg-22.1.8/llvm-project-22.1.8.src.tar.xz
# md5: 69065494ebcb1150b2a329c1b3db7584
# obligatorias: CMake-4.4.2
# recomendadas: -
# opcionales: Doxygen-1.18.0, Git-2.55.0, Graphviz-15.1.1, libunwind-1.8.3, libxml2-2.15.3, psutil-7.2.2, Pygments-2.20.0, PyYAML-6.0.3, rsync-3.5.0, Sphinx-9.1.0, Systemd-261.2, texlive-20260301-source, install-tl-unx, Valgrind-3.27.1, Zip-3.0
# extra: https://www.linuxfromscratch.org/patches/blfs/13.1/llvm-22.1.8-upstream_fix-1.patch -

# --- bloque 1 ---
patch -Np1 -i ../llvm-22.1.8-upstream_fix-1.patch

# --- bloque 2 ---
grep -rl '#!.*python$' | xargs sed -i '1s/python$/python3/'

# --- bloque 3 ---
sed 's/utility/tool/' -i llvm/utils/FileCheck/CMakeLists.txt

# --- bloque 4 (como root) ---
mkdir -pv /etc/clang &&
for i in clang clang++; do
  echo -fstack-protector-strong > /etc/clang/$i.cfg
done

# --- bloque 5 ---
mkdir -v llvm/build &&
cd       llvm/build &&

CC=gcc CXX=g++                               \
cmake -D CMAKE_INSTALL_PREFIX=/usr           \
      -D CMAKE_SKIP_INSTALL_RPATH=ON         \
      -D LLVM_ENABLE_FFI=ON                  \
      -D CMAKE_BUILD_TYPE=Release            \
      -D LLVM_BUILD_LLVM_DYLIB=ON            \
      -D LLVM_LINK_LLVM_DYLIB=ON             \
      -D LLVM_ENABLE_RTTI=ON                 \
      -D LLVM_TARGETS_TO_BUILD="host;AMDGPU" \
      -D LLVM_ENABLE_PROJECTS=clang          \
      -D LLVM_ENABLE_RUNTIMES=compiler-rt    \
      -D LLVM_BINUTILS_INCDIR=/usr/include   \
      -D LLVM_INCLUDE_BENCHMARKS=OFF         \
      -D CLANG_DEFAULT_PIE_ON_LINUX=ON       \
      -D CLANG_CONFIG_FILE_SYSTEM_DIR=/etc/clang \
      -W no-author -G Ninja ..               &&
ninja

# --- bloque 6 ---
systemctl   --user start dbus &&
systemd-run --user --pty -d -G -p LimitCORE=0 ninja check-all

# --- bloque 7 (como root) ---
ninja install
