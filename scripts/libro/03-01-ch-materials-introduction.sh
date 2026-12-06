# 3.1. Introduction
# id: ch-materials-introduction

# --- bloque 1 ---
mkdir -v $LFS/sources

# --- bloque 2 ---
chmod -v a+wt $LFS/sources

# --- bloque 3 ---
wget --input-file=wget-list-systemd --continue --directory-prefix=$LFS/sources

# --- bloque 4 ---
pushd $LFS/sources
  md5sum -c md5sums
popd

# --- bloque 5 ---
chown root:root $LFS/sources/*
