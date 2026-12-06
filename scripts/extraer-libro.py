#!/usr/bin/env python3
"""Saca del libro LFS (HTML de una sola página) los comandos de cada sección.

Genera en scripts/libro/:
  - Un .sh por sección (p. ej. 05-02-ch-tools-binutils-pass1.sh) con sus bloques de
    comandos en el orden del libro, tal cual, sin tocar.
  - indice.tsv: orden, sección, id, título, si es paquete, tarball, nº de bloques y avisos.

Lo que el libro deja para rellenar a mano (<em class="replaceable">, p. ej. /dev/<xxx>)
se marca con REEMPLAZAR en el script y en el índice: esas secciones no se ejecutan solas.

Uso: python3 extraer-libro.py libro/LFS-BOOK-13.1-NOCHUNKS.html libro/md5sums scripts/libro
"""
import html, os, re, sys

libro, md5sums, salida = sys.argv[1:4]
t = open(libro, encoding='utf-8').read()
tarballs = [l.split()[1] for l in open(md5sums) if l.strip()]

# Títulos de sección: <h2 class="title"><a id="ID" ...></a>5.2.&nbsp;Binutils-2.47 - Pass 1</h2>
tit_re = re.compile(r'<h2 class="title">\s*<a id="([^"]+)"[^>]*></a>(.*?)</h2>', re.S)
secs = []
for m in tit_re.finditer(t):
    texto = html.unescape(re.sub(r'<[^>]+>', '', m.group(2)))
    texto = ' '.join(texto.split())
    num = re.match(r'^(\d+)\.(\d+)\.\s*(.*)$', texto)
    if not num:
        continue                       # capítulos, prefacio, apéndices sin número
    secs.append((m.start(), m.group(1), int(num.group(1)), int(num.group(2)), num.group(3)))

# Bloques que ejecutan tests o miran sus resultados. construir.sh los deja fallar sin parar
# (el libro avisa de fallos conocidos en varios paquetes) y apunta su código en el log.
TEST_RE = re.compile(r'''^\s*(?:\S+=\S+\s+)*(?:
      make\b[^\n]*\b(?:check|check_local|test|tests|test_harness)\b
    | (?:unshare\ -m\ )?ninja\ test
    | su\ (?:-s\ \S+\ )?tester\b
    | grep\b[^\n]*(?:FAIL|Timed\ out)
    | \.\./contrib/test_summary
    | bash\ tests/run\.sh )''', re.M | re.X)

def norm(s):
    return re.sub(r'[^a-z0-9.]+', '-', s.lower())

def tarball_de(titulo):
    """'Binutils-2.47 - Pass 1' -> binutils-2.47.tar.xz ; 'Libstdc++ from GCC-15.2.0' -> gcc-..."""
    nombre = re.sub(r'\s+-\s+Pass\s+\d+$', '', titulo)
    m = re.search(r'\bfrom\s+(\S+)$', nombre)            # «Libstdc++ from GCC-x», «Libelf from Elfutils-x»
    if m:
        nombre = m.group(1)
    nombre = re.sub(r'\s+API Headers$', '', nombre)      # «Linux-6.x API Headers»
    m = re.match(r'^(.*?)-(\d[\w.]*)$', nombre)
    if not m:
        return None
    paq, ver = norm(m.group(1)), m.group(2)
    cand = [f for f in tarballs if '.tar' in f and not f.endswith('.patch')]
    exacto = [f for f in cand if norm(f).startswith(f'{paq}-{ver}.tar') or norm(f).startswith(f'{paq}-{ver}-src.tar')]
    if exacto:
        return exacto[0]
    # Nombres raros: tcl8.6.x-src, expect5.45.x, flit_core-x, XML-Parser-x...
    suelto = [f for f in cand if ver in f and norm(f).replace('-', '').startswith(paq.replace('-', '')[:4])]
    if len(suelto) > 1:                                   # tcl trae -src y -html: el código es -src
        suelto = [f for f in suelto if '-src' in f]
    return suelto[0] if len(suelto) == 1 else None

os.makedirs(salida, exist_ok=True)
for f in os.listdir(salida):
    if f.endswith('.sh'):
        os.remove(os.path.join(salida, f))

filas = ['orden\tseccion\tid\ttitulo\tpaquete\ttarball\tbloques\tavisos']
for i, (ini, sid, cap, n, titulo) in enumerate(secs):
    fin = secs[i + 1][0] if i + 1 < len(secs) else len(t)
    cuerpo = t[ini:fin]
    es_paquete = 'class="package"' in cuerpo
    bloques, avisos = [], set()
    for b in re.finditer(r'<pre class="(userinput|root)">(.*?)</pre>', cuerpo, re.S):
        crudo = b.group(2)
        if 'class="replaceable"' in crudo:
            avisos.add('REEMPLAZAR')
            crudo = re.sub(r'<em class="replaceable">(.*?)</em>',
                           lambda x: '<<REEMPLAZAR:' + re.sub(r'<[^>]+>', '', x.group(1)) + '>>', crudo, flags=re.S)
        cmd = html.unescape(re.sub(r'<[^>]+>', '', crudo)).rstrip()
        # Huecos para rellenar que el libro escribe sin la marca «replaceable», p. ej. zoneinfo/<xxx>
        if re.search(r'(?<![<\w])<[A-Za-z][\w.-]*>', cmd):
            avisos.add('REEMPLAZAR')
        es_test = bool(TEST_RE.search(cmd))
        if es_test:
            avisos.add('TESTS')
        if re.search(r'^\s*(chroot|exec|exit|logout|passwd|tzselect|su - |su lfs)\b', cmd, re.M):
            avisos.add('INTERACTIVO')
        bloques.append((cmd, es_test))
    tar = tarball_de(titulo) if es_paquete else ''
    if es_paquete and not tar:
        avisos.add('SIN-TARBALL')
    nombre = f'{cap:02d}-{n:02d}-{sid}.sh'
    with open(os.path.join(salida, nombre), 'w', encoding='utf-8', newline='\n') as f:
        f.write(f'# {cap}.{n}. {titulo}\n# id: {sid}\n')
        if es_paquete:
            f.write(f'# paquete: {tar or "??"}\n')
        if avisos:
            f.write(f'# avisos: {" ".join(sorted(avisos))}\n')
        for k, (cmd, es_test) in enumerate(bloques, 1):
            f.write(f'\n# --- bloque {k} ---{" tests" if es_test else ""}\n{cmd}\n')
    # Sin campos vacíos: «read» de bash junta tabuladores seguidos y descolocaría las columnas.
    filas.append(f'{i+1}\t{cap}.{n}\t{sid}\t{titulo}\t{"si" if es_paquete else "no"}\t{tar or "-"}\t{len(bloques)}\t{" ".join(sorted(avisos)) or "-"}')

open(os.path.join(salida, 'indice.tsv'), 'w', encoding='utf-8', newline='\n').write('\n'.join(filas) + '\n')
print(f'{len(secs)} secciones, {sum(1 for s in filas[1:] if s.split(chr(9))[4] == "si")} paquetes -> {salida}')
