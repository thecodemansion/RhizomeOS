#!/usr/bin/env python3
"""Saca del libro BLFS (HTML de una sola página) los datos y los comandos de los paquetes que se le pidan.

Genera en la carpeta de salida (scripts/blfs/libro/):
  - Un .sh por paquete (p. ej. curl.sh) con sus bloques de comandos en el orden del libro, tal cual,
    y en la cabecera: título, URL de descarga, MD5, dependencias (obligatorias, recomendadas, opcionales) y
    las «Additional Downloads»: parches y paquetes que se construyen dentro de este (una línea «# extra:» cada uno).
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
    # Un paquete normal es una página: desde su <h2 class="title"> hasta el siguiente.
    # Algunas páginas traen varios (los drivers de entrada de Xorg, los módulos de Python...): entonces el ancla
    # está en un <h3 class="sect2"> y el paquete acaba en el siguiente <h3 class="sect2"> (o en la página siguiente).
    m = re.search(r'<a id="%s" name=\s*"%s"></a>' % (re.escape(pid), re.escape(pid)), t)
    if not m:
        sys.exit(f'No encuentro la sección «{pid}» en el libro')
    h3 = t.rfind('<h3 class="sect2">', 0, m.start())
    if h3 >= 0 and m.start() - h3 < 80:
        fin = min(x for x in (t.find('<h3 class="sect2">', m.end()), t.find('<h2 class="title">', m.end()), len(t)) if x >= 0)
        return t[h3:fin]
    ini = t.rfind('<h2 class="title">', 0, m.start())
    sig = titulo_re.search(t, m.end())
    return t[ini:sig.start() if sig else len(t)]

def deps(s, clase):
    """Dependencias de una clase (required, recommended, optional): los títulos de sus enlaces."""
    out = []
    for p in re.findall(r'<p class="%s">(.*?)</p>' % clase, s, re.S):
        out += [html.unescape(x) for x in re.findall(r'class=\s*"xref"\s+href=\s*"#[^"]+"\s+title=\s*"([^"]+)"', p)]
    return out

def extras(s):
    """Las «Additional Downloads»: (URL, MD5 o -). El libro da el MD5 de los paquetes, no el de los parches."""
    m = re.search(r'Additional Downloads\s*</h4>(.*?)<h4>', s, re.S)
    if not m:
        return []
    out = []
    # El HTML corta las líneas largas en cualquier espacio, también entre «class="ulink"» y «href=»: \s+
    for trozo in re.split(r'(?=<a class="ulink"\s+href=)', m.group(1))[1:]:
        u = re.match(r'<a class="ulink"\s+href=\s*"([^"]+)"', trozo).group(1)
        if u.endswith('/'):        # un enlace a una carpeta (una página de descargas), no un archivo
            continue
        md5 = re.search(r'Download\s+MD5\s+sum:\s+([0-9a-f]{32})', trozo, re.I)
        out.append((u, md5.group(1) if md5 else '-'))
    return out

os.makedirs(salida, exist_ok=True)
indice = []
for pid in ids:
    s = seccion(pid)
    tit = texto(re.search(r'<h[23] class="(?:title|sect2)">(.*?)</h[23]>', s, re.S).group(1))
    url = re.search(r'Download\s+\(HTTPS?\):\s+<a\s+class="ulink"\s+href=\s*"([^"]+)"', s)
    url = url.group(1) if url else '-'
    # «sum» o «Sum», según el paquete; y solo antes de las Additional Downloads, que traen sus propios MD5
    md5 = re.search(r'Download\s+MD5\s+sum:\s+([0-9a-f]{32})', s.split('Additional Downloads')[0], re.I)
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
        for u, m5 in extras(s):
            f.write(f'# extra: {u} {m5}\n')
        for i, (quien, reemplazar, cmd) in enumerate(bloques, 1):
            nota = ' (como root)' if quien == 'root' else ''
            nota += ' REEMPLAZAR' if reemplazar else ''
            f.write(f'\n# --- bloque {i}{nota} ---\n{cmd}\n')
    indice.append((pid, tit, url, md5, ', '.join(req) or '-', ', '.join(rec) or '-', str(len(bloques))))
    print(f'{pid:14} {tit:28} {len(bloques):2} bloques  obligatorias: {", ".join(req) or "-"}  recomendadas: {", ".join(rec) or "-"}')

ruta = os.path.join(salida, 'indice.tsv')
filas = {}
if os.path.exists(ruta):
    for linea in open(ruta, encoding='utf-8'):
        if linea.strip():
            filas[linea.split('\t', 1)[0]] = linea.rstrip('\n')
for fila in indice:
    filas[fila[0]] = '\t'.join(fila)
with open(ruta, 'w', encoding='utf-8', newline='\n') as f:
    for fila in filas.values():
        f.write(fila + '\n')
