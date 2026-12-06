# 4.3. Adding the LFS User
# id: ch-preps-addinguser
# avisos: INTERACTIVO

# --- bloque 1 ---
groupadd lfs
useradd -s /bin/bash -g lfs -m -k /dev/null lfs

# --- bloque 2 ---
passwd lfs

# --- bloque 3 ---
chown -v lfs $LFS/{usr{,/*},var,etc,tools}
case $(uname -m) in
  x86_64) chown -v lfs $LFS/lib64 ;;
esac

# --- bloque 4 ---
su - lfs
