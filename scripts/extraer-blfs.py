#!/usr/bin/env python3
"""Saca del libro BLFS (HTML de una sola página) los datos y los comandos de los paquetes que se le pidan.

Genera en la carpeta de salida (scripts/blfs/libro/):
  - Un .sh por paquete (p. ej. curl.sh) con sus bloques de comandos en el orden del libro, tal cual,
    y en la cabecera: título, URL de descarga, MD5 y dependencias (obligatorias, recomendadas, opcionales).
  - indice.tsv: id, título, URL, MD5, dependencias obligatorias y recomendadas, y nº de bloques.
    Si el paquete ya estaba en el índice, su fila se sustituye.

BLFS distingue los bloques que se escriben como usuario normal (<pre class="userinput">) de los que
se escriben como root (<pre class="root">); aquí todo corre como root dentro del chroot, pero el script
lo apunta igualmente. Lo que el libro deja para rellenar (<em class="replaceable">) se marca REEMPLAZAR.

Uso: python3 extraer-blfs.py libro/blfs/BLFS-BOOK-13.1-systemd-nochunks.html scripts/blfs/libro ID [ID...]
"""
import html, os, re, sys

libro, salida, ids = sys.argv[1], sys.argv[2], sys.argv[3:]
t = open(libro, encoding='utf-8').read()
titulo_re = re.compile(r'<h2 class="title">', re.S)

def texto(s):
    return ' '.join(html.unescape(re.sub(r'<[^>]+>', '', s)).split())

def seccion(pid):
    # El HTML a veces parte la línea dentro del ancla: <a id="x" name=\n "x"></a>
    m = re.search(r'<a id="%s" name=\s*"%s"></a>' % (re.escape(pid), re.escape(pid)), t)
    if not m:
        sys.exit(f'No encuentro la sección «{pid}» en el libro')
    ini = t.rfind('<h2 class="title">', 0, m.start())
    sig = titulo_re.search(t, m.end())
    return t[ini:sig.start() if sig else len(t)]

def deps(s, clase):
    """Dependencias de una clase (required, recommended, optional): los títulos de sus enlaces."""
    out = []
    for p in re.findall(r'<p class="%s">(.*?)</p>' % clase, s, re.S):
        out += [html.unescape(x) for x in re.findall(r'class="xref" href="#[^"]+" title=\s*"([^"]+)"', p)]
    return out

os.makedirs(salida, exist_ok=True)
indice = []
for pid in ids:
    s = seccion(pid)
    tit = texto(re.search(r'<h2 class="title">(.*?)</h2>', s, re.S).group(1))
    url = re.search(r'Download \(HTTPS?\): <a class="ulink" href=\s*"([^"]+)"', s)
    url = url.group(1) if url else '-'
    md5 = re.search(r'Download MD5 sum: ([0-9a-f]{32})', s, re.I)   # «sum» o «Sum», según el paquete
    md5 = md5.group(1) if md5 else '-'
    req, rec, opt = deps(s, 'required'), deps(s, 'recommended'), deps(s, 'optional')
    bloques = []
    for m in re.finditer(r'<pre class="(userinput|root)">(.*?)</pre>', s, re.S):
        quien, cuerpo = m.group(1), m.group(2)
        reemplazar = 'class="replaceable"' in cuerpo
        cmd = html.unescape(re.sub(r'<[^>]+>', '', cuerpo)).strip('\n')
        bloques.append((quien, reemplazar, cmd))
    with open(os.path.join(salida, f'{pid}.sh'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(f'# {tit}\n# id: {pid}\n# descarga: {url}\n# md5: {md5}\n')
        f.write(f'# obligatorias: {", ".join(req) or "-"}\n# recomendadas: {", ".join(rec) or "-"}\n')
        f.write(f'# opcionales: {", ".join(opt) or "-"}\n')
        for i, (quien, reemplazar, cmd) in enumerate(bloques, 1):
            nota = ' (como root)' if quien == 'root' else ''
            nota += ' REEMPLAZAR' if reemplazar else ''
            f.write(f'\n# --- bloque {i}{nota} ---\n{cmd}\n')
    indice.append((pid, tit, url, md5, ', '.join(req) or '-', ', '.join(rec) or '-', str(len(bloques))))
    print(f'{pid:14} {tit:28} {len(bloques):2} bloques  obligatorias: {", ".join(req) or "-"}  recomendadas: {", ".join(rec) or "-"}')

with open(os.path.join(salida, 'indice.tsv'), 'a', encoding='utf-8', newline='\n') as f:
    for fila in indice:
        f.write('\t'.join(fila) + '\n')
