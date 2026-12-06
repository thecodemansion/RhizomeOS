# 8.20. Ninja-1.13.2
# id: ch-system-ninja
# paquete: ninja-1.13.2.tar.gz

# --- bloque 1 ---
sed -i '/int Guess/a \
  int   j = 0;\
  char* jobs = getenv( "NINJAJOBS" );\
  if ( jobs != NULL ) j = atoi( jobs );\
  if ( j > 0 ) return j;\
' src/ninja.cc

# --- bloque 2 ---
python3 configure.py --bootstrap --verbose

# --- bloque 3 ---
install -vm755 ninja /usr/bin/
install -vDm644 misc/bash-completion /usr/share/bash-completion/completions/ninja
install -vDm644 misc/zsh-completion  /usr/share/zsh/site-functions/_ninja
