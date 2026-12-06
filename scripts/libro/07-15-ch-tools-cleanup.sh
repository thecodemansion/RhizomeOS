# 7.15. Cleaning up and Saving the Temporary System
# id: ch-tools-cleanup
# avisos: INTERACTIVO

# --- bloque 1 ---
rm -rf /usr/share/{info,man,doc}/*

# --- bloque 2 ---
find /usr/{lib,libexec} -name \*.la -delete

# --- bloque 3 ---
rm -rf /tools

# --- bloque 4 ---
exit

# --- bloque 5 ---
mountpoint -q $LFS/dev/shm && umount $LFS/dev/shm
umount $LFS/dev/pts
umount $LFS/{sys,proc,run,dev}

# --- bloque 6 ---
cd $LFS
tar -cJpf $HOME/lfs-temp-tools-13.1-systemd.tar.xz .
