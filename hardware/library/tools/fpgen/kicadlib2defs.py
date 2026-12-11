"""Doc footprint thu vien KiCad chinh thuc -> muc FPS cho fpdefs (goc = tam F.Fab, truc y len)."""
import sys
sys.path.insert(0, '/home/claude/fp5')
from kread import info
from fpdefs import pad

SH = {'roundrect': 'rect', 'rect': 'rect', 'circle': 'circle', 'oval': 'oval'}


def conv(path, name, part, mfr, descr, height, dfa, note='', keep_names=None, nopaste=(), mp=None):
    i = info(path)
    xs = [x for k, pts in i['fab'] for x, y in pts]; ys = [y for k, pts in i['fab'] for x, y in pts]
    if not xs:   # khong co F.Fab -> dung bao pad
        xs = [a[0] + s * sz[0] / 2 for _, _, _, a, sz, _ in i['pads'] for s in (-1, 1)]
        ys = [a[1] + s * sz[1] / 2 for _, _, _, a, sz, _ in i['pads'] for s in (-1, 1)]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    bw, bh = round(max(xs) - min(xs), 3), round(max(ys) - min(ys), 3)
    P = []
    for num, typ, shp, at, sz, dr in i['pads']:
        x, y = round(at[0] - cx, 4), round(-(at[1] - cy), 4)
        w, h = sz
        if len(at) > 2 and at[2] in (90, 270, -90):
            w, h = h, w
        kw = dict(shape=SH[shp])
        if typ in ('thru_hole', 'np_thru_hole'):
            d = (float(dr[1]), float(dr[2])) if dr[0] == 'oval' else float(dr[0])
            if isinstance(d, tuple) and h > w:
                d = (d[1], d[0]) if d[0] > d[1] else d
            kw.update(drill=d, plated=(typ == 'thru_hole'))
            P.append(pad(num, x, y, w, h, paste=False, **kw))
        else:
            P.append(pad(num, x, y, w, h, paste=(typ == 'smd' and num not in nopaste), **kw))
    if mp:   # doi ten pad 'MP' (trai -> phai) theo so chan symbol
        mps = sorted([p for p in P if p['num'] == 'MP'], key=lambda p: p['x'])
        assert len(mps) == len(mp), (name, len(mps))
        for p, n in zip(mps, mp):
            p['num'] = n
    src = 'Thu vien KiCad 10 chinh thuc %s (%s); goc doi ve tam than' % (i['name'], i['descr'])
    return dict(name=name, part=part, mfr=mfr, descr=descr, source=src, pads=P, body=(bw, bh), height=height,
                dfa=dfa, paste=[], derived=False, note=note)
