# 4.2. Creating a Limited Directory Layout in the LFS Filesystem
# id: ch-tools-creatingminlayout

# --- bloque 1 ---
mkdir -pv $LFS/{etc,var} $LFS/usr/{bin,lib,sbin}

for i in bin lib sbin; do
  ln -sv usr/$i $LFS/$i
done

case $(uname -m) in
  x86_64) mkdir -pv $LFS/lib64 ;;
esac

# --- bloque 2 ---
mkdir -pv $LFS/tools
