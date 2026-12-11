import re, sys
def parse(s):
    tok = re.findall(r'\(|\)|"(?:\\.|[^"\\])*"|[^\s()]+', s)
    st = [[]]
    for t in tok:
        if t == '(':
            st.append([])
        elif t == ')':
            x = st.pop(); st[-1].append(x)
        else:
            st[-1].append(t.strip('"') if t.startswith('"') else t)
    return st[0][0]
def find(n, k):
    return [c for c in n if isinstance(c, list) and c and c[0] == k]
def info(path):
    t = parse(open(path).read())
    out = {'name': t[1], 'pads': [], 'fab': [], 'descr': (find(t, 'descr') or [[0, '']])[0][1]}
    for p in find(t, 'pad'):
        at = find(p, 'at')[0][1:]; sz = find(p, 'size')[0][1:]
        dr = find(p, 'drill'); dr = dr[0][1:] if dr else None
        out['pads'].append((p[1], p[2], p[3], [float(v) for v in at[:2]] + ([float(at[2])] if len(at) > 2 else []), [float(v) for v in sz], dr))
    for kind in ('fp_rect', 'fp_line', 'fp_poly', 'fp_circle'):
        for g in find(t, kind):
            if find(g, 'layer') and find(g, 'layer')[0][1] == 'F.Fab':
                pts = [c[1:3] for c in g if isinstance(c, list) and c[0] in ('start', 'end', 'center')]
                if kind == 'fp_poly': pts = [c[1:3] for c in find(g, 'pts')[0][1:]]
                out['fab'].append((kind, [[float(a), float(b)] for a, b in pts]))
    props = {c[1]: c[2] for c in find(t, 'property')}
    out['props'] = props
    return out
if __name__ == '__main__':
    for f in sys.argv[1:]:
        i = info(f); print('==', i['name'], '|', i['descr'])
        for p in i['pads']: print('  ', p)
        xs=[x for k,pts in i['fab'] for x,y in pts]; ys=[y for k,pts in i['fab'] for x,y in pts]
        if xs: print('   fab bbox', min(xs), max(xs), min(ys), max(ys))
