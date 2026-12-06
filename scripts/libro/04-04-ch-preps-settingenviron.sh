# 4.4. Setting Up the Environment
# id: ch-preps-settingenviron
# avisos: INTERACTIVO

# --- bloque 1 ---
cat > ~/.bash_profile << "EOF"
exec env -i HOME=$HOME TERM=$TERM PS1='\u:\w\$ ' /bin/bash
EOF

# --- bloque 2 ---
cat > ~/.bashrc << "EOF"
set +h
umask 022
LFS=/mnt/lfs
LC_ALL=POSIX
LFS_TGT=$(uname -m)-lfs-linux-gnu
PATH=/usr/bin
if [ ! -L /bin ]; then PATH=/bin:$PATH; fi
PATH=$LFS/tools/bin:$PATH
CONFIG_SITE=$LFS/usr/share/config.site
export LFS LC_ALL LFS_TGT PATH CONFIG_SITE
EOF

# --- bloque 3 ---
[ ! -e /etc/bash.bashrc ] || mv -v /etc/bash.bashrc /etc/bash.bashrc.NOUSE

# --- bloque 4 ---
make -j32

# --- bloque 5 ---
export MAKEFLAGS=-j32

# --- bloque 6 ---
cat >> ~/.bashrc << "EOF"
export MAKEFLAGS=-j$(nproc)
EOF

# --- bloque 7 ---
source ~/.bash_profile
