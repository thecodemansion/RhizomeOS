#!/usr/bin/env python3
"""Calcula, con el libro BLFS, qué hay que construir para tener unos paquetes, y en qué orden.

Cada paquete de BLFS lista sus dependencias en tres grupos: obligatorias (required), recomendadas (recommended)
y opcionales (optional). Las recomendadas, según el propio libro, «se deben instalar salvo que se sepa por qué
no»; las opcionales, no. Así que se recorren las obligatorias y las recomendadas hacia atrás, de dependencia
en dependencia, y sale un orden en el que cada paquete va después de todo lo que necesita.

Los enlaces del libro a paquetes del LFS no cuentan: ya están instalados.
Algunas recomendadas forman ciclos (A recomienda B y B recomienda A); el libro los resuelve construyendo uno
sin el otro primero. Aquí se avisa del ciclo y se rompe por la recomendada.

Uso: python3 dependencias-blfs.py <libro BLFS html> [opciones] ID [ID...]
     --hecho id,id,...    paquetes ya instalados (no se listan)
     --sin id,id,...      paquetes que se deciden no instalar
     --ignora a:b,...     «a» no espera a «b» (p. ej. una dependencia que solo es en tiempo de ejecución)
     --anade a:b,...      «a» espera a «b» aunque el libro la dé como opcional (p. ej. Mesa a LLVM)
Salida: una línea por paquete, en orden: id, título, tipo (paquete / varios / nota) y quién lo pide.
"""
import html, re, sys

args = sys.argv[1:]
libro = args.pop(0)
hecho, sin, ignora, anade = set(), set(), set(), {}
while args and args[0].startswith('--'):
    op, val = args.pop(0), [x for x in args.pop(0).split(',') if x]
    if op == '--hecho':   hecho.update(val)
    elif op == '--sin':   sin.update(val)
    elif op == '--ignora': ignora.update(tuple(x.split(':')) for x in val)
    elif op == '--anade':
        for x in val:
            a, b = x.split(':'); anade.setdefault(a, []).append(b)
    else: sys.exit(f'Opción desconocida: {op}')
objetivos = args
t = open(libro, encoding='utf-8').read()
titulo_re = re.compile(r'<h2 class="title">')
cache = {}

def seccion(pid):
    if pid not in cache:
        cache[pid] = _seccion(pid)
    return cache[pid]

def _seccion(pid):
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

def titulo(pid):
    m = re.search(r'<h[23] class="(?:title|sect2)">(.*?)</h[23]>', seccion(pid), re.S)
    return ' '.join(html.unescape(re.sub(r'<[^>]+>', '', m.group(1))).split())

def deps(pid, clase):
    out = []
    for p in re.findall(r'<p class="%s">(.*?)</p>' % clase, seccion(pid), re.S):
        # Lo que va entre paréntesis es explicación, no dependencia: «Graphite2 (required for building texlive)»
        texto = re.sub(r'<[^>]*>', lambda x: x.group(0).replace('(', '').replace(')', ''), p)
        while True:
            sin_par = re.sub(r'\([^()]*\)', '', texto)
            if sin_par == texto:
                break
            texto = sin_par
        out += re.findall(r'class=\s*"xref"\s+href=\s*"#([^"]+)"', texto)   # el HTML parte las etiquetas en líneas
    return [d for d in dict.fromkeys(out) if d != pid]

def tipo(pid):
    """paquete (una descarga) · varios (sin una descarga, pero con comandos: las Xorg Libraries y parecidas) · nota"""
    s = seccion(pid)
    if re.search(r'Download\s+\(HTTPS?\):\s+<a\s+class="ulink"\s+href=\s*"', s):
        return 'paquete'
    return 'varios' if re.search(r'<pre class="(userinput|root)">', s) else 'nota'

# 1. Todo lo que hace falta: los objetivos y, hacia atrás, sus obligatorias y recomendadas
duras, blandas, pedido_por = {}, {}, {}      # pid -> lista de dependencias
pendientes = list(objetivos)
while pendientes:
    pid = pendientes.pop(0)
    if pid in duras or pid in hecho or pid in sin:
        continue
    duras[pid] = [d for d in deps(pid, 'required') + anade.get(pid, [])
                  if d not in hecho and d not in sin and (pid, d) not in ignora]
    blandas[pid] = [d for d in deps(pid, 'recommended')
                    if d not in hecho and d not in sin and d not in duras[pid] and (pid, d) not in ignora]
    for d in duras[pid] + blandas[pid]:
        pedido_por.setdefault(d, [])
        if pid not in pedido_por[d]:
            pedido_por[d].append(pid)
        pendientes.append(d)

# 2. Ciclos: grupos de paquetes que se necesitan entre sí (componentes fuertemente conexas, Tarjan).
#    Dentro de un grupo se quitan las recomendadas: lo obligatorio manda. Ej.: el servidor Xorg recomienda
#    el driver libinput, pero el driver necesita al servidor para compilar -> primero el servidor.
def grupos(aristas):
    indice, bajo, pila, en_pila, out, n = {}, {}, [], set(), [], [0]
    def visita(v):
        indice[v] = bajo[v] = n[0]; n[0] += 1; pila.append(v); en_pila.add(v)
        for w in aristas[v]:
            if w not in indice:
                visita(w); bajo[v] = min(bajo[v], bajo[w])
            elif w in en_pila:
                bajo[v] = min(bajo[v], indice[w])
        if bajo[v] == indice[v]:
            g = []
            while True:
                w = pila.pop(); en_pila.discard(w); g.append(w)
                if w == v: break
            out.append(g)
    sys.setrecursionlimit(10000)
    for v in aristas:
        if v not in indice:
            visita(v)
    return out

aristas = {p: duras[p] + blandas[p] for p in duras}
ciclos, despues = [], {}    # despues[p]: recomendadas de p que, por un ciclo, se construyen detrás de p
for g in grupos(aristas):
    if len(g) > 1 or g[0] in aristas[g[0]]:
        quitadas = [(p, d) for p in g for d in blandas[p] if d in g]
        ciclos.append((sorted(g), quitadas))
        for p, d in quitadas:
            aristas[p].remove(d)
            despues.setdefault(p, []).append(d)
duros = [g for g in grupos(aristas) if len(g) > 1]

# 3. Orden: cada paquete después de lo que necesita, recorriendo en el orden del libro (obligatorias primero)
orden, visto = [], set()
def colocar(pid):
    if pid in visto:
        return
    visto.add(pid)
    for d in aristas[pid]:
        colocar(d)
    orden.append(pid)
    for d in despues.get(pid, []):     # lo que recomienda pero, por el ciclo, va detrás
        colocar(d)
for o in objetivos:
    if o in aristas:
        colocar(o)

for pid in orden:
    print(f'{pid}\t{titulo(pid)}\t{tipo(pid)}\t{", ".join(pedido_por.get(pid, [])) or "(objetivo)"}')
for g, quitadas in ciclos:
    print(f'# ciclo entre {", ".join(g)}: ' +
          '; '.join(f'{p} va antes que {d}, que recomienda' for p, d in quitadas
                    if orden.index(p) < orden.index(d)), file=sys.stderr)
for g in duros:
    print(f'# ¡CICLO DE OBLIGATORIAS!: {", ".join(g)}', file=sys.stderr)
cuenta = {}
for pid in orden:
    cuenta[tipo(pid)] = cuenta.get(tipo(pid), 0) + 1
print(f'# {len(orden)} en total: ' + ', '.join(f'{v} {k}' for k, v in cuenta.items()), file=sys.stderr)
