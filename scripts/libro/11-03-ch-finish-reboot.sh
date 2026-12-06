# 11.3. Rebooting the System
# id: ch-finish-reboot
# avisos: INTERACTIVO

# --- bloque 1 ---
logout

# --- bloque 2 ---
umount -v $LFS/dev/pts
mountpoint -q $LFS/dev/shm && umount -v $LFS/dev/shm
umount -v $LFS/dev
umount -v $LFS/run
umount -v $LFS/proc
umount -v $LFS/sys

# --- bloque 3 ---
umount -v $LFS/home
umount -v $LFS

# --- bloque 4 ---
umount -v $LFS
