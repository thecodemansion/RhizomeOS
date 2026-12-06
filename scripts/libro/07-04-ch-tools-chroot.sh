# 7.4. Entering the Chroot Environment
# id: ch-tools-chroot
# avisos: INTERACTIVO REEMPLAZAR

# --- bloque 1 ---
chroot "$LFS" /usr/bin/env -i   \
    HOME=/root                  \
    TERM="$TERM"                \
    PS1='(lfs chroot) \u:\w\$ ' \
    PATH=/usr/bin:/usr/sbin     \
    MAKEFLAGS="-j>"      \
    TESTSUITEFLAGS="-j>" \
    /bin/bash --login
