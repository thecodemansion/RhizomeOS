# 2.7. Mounting the New Partition
# id: ch-partitioning-mounting
# avisos: REEMPLAZAR

# --- bloque 1 ---
mkdir -pv $LFS
mount -v -t ext4 /dev/<xxx> $LFS

# --- bloque 2 ---
mkdir -pv $LFS
mount -v -t ext4 /dev/<xxx> $LFS
mkdir -v $LFS/home
mount -v -t ext4 /dev/<yyy> $LFS/home

# --- bloque 3 ---
chown root:root $LFS
chmod 755 $LFS

# --- bloque 4 ---
/sbin/swapon -v /dev/<zzz>
