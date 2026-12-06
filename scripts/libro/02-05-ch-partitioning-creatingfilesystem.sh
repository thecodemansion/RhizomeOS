# 2.5. Creating a File System on the Partition
# id: ch-partitioning-creatingfilesystem
# avisos: REEMPLAZAR

# --- bloque 1 ---
mkfs -v -t ext4 /dev/<xxx>

# --- bloque 2 ---
mkswap /dev/<yyy>

# --- bloque 3 ---
mkfs.fat -F 32 /dev/<yyy>

# --- bloque 4 ---
mkfs.vfat /dev/<zzz>
