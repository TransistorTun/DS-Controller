"""Sinh .kicad_mod (ban goc) + anh xem truoc + kiem tra tu bang fpdefs.
Toa do trong fpdefs: Y len tren. KiCad: Y xuong duoi -> doi dau Y khi ghi."""
import os, sys, math, json
sys.path.insert(0, os.path.dirname(__file__))
from fpdefs import FPS

OUT = os.path.join(os.path.dirname(__file__), 'out', 'LabUAV_DS.pretty')
MASK = 0.05      # mm, ho mask moi canh (convention)
SILK_W = 0.15    # 6 mil
SILK_CLR = 0.10  # silk cach mep mask >= 4 mil
FAB_W = 0.10     # 4 mil
CRT_W = 0.05
CRT_GAP = 0.25

f = lambda v: ('%.4f' % v).rstrip('0').rstrip('.') if abs(v) > 1e-9 else '0'

def pad_bbox(p, grow=0.0):
    return (p['x'] - p['w']/2 - grow, p['y'] - p['h']/2 - grow, p['x'] + p['w']/2 + grow, p['y'] + p['h']/2 + grow)

def union(boxes):
    return (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))

def all_copper_boxes(fp):
    bx = [pad_bbox(p) for p in fp['pads']]
    for p in fp['pads']:
        bx += [tuple(r) for r in p.get('extra', [])]
    if fp.get('poly25'):
        xs = [q[0] for q in fp['poly25']]; ys = [q[1] for q in fp['poly25']]
        bx.append((min(xs), min(ys), max(xs), max(ys)))
    return bx

def clip_segment(a, b, obstacles):
    """a,b: diem dau/cuoi (doan ngang hoac doc). Tra ve cac doan con sau khi bo phan nam trong obstacle."""
    (x1, y1), (x2, y2) = a, b
    horiz = abs(y1 - y2) < 1e-9
    lo, hi = (min(x1, x2), max(x1, x2)) if horiz else (min(y1, y2), max(y1, y2))
    cuts = []
    for (L, B, R, T) in obstacles:
        if horiz and B <= y1 <= T: cuts.append((L, R))
        if not horiz and L <= x1 <= R: cuts.append((B, T))
    segs = [(lo, hi)]
    for c0, c1 in cuts:
        nxt = []
        for s0, s1 in segs:
            if c1 <= s0 or c0 >= s1: nxt.append((s0, s1)); continue
            if c0 > s0: nxt.append((s0, c0))
            if c1 < s1: nxt.append((c1, s1))
        segs = nxt
    out = []
    for s0, s1 in segs:
        if s1 - s0 < 0.2: continue
        out.append(((s0, y1), (s1, y1)) if horiz else ((x1, s0), (x1, s1)))
    return out

def pin1_dir(fp):
    c = [p for p in fp['pads'] if p['num'] == fp.get('pin1', '1')] or [p for p in fp['pads'] if p['num'] in ('1', 'A')] \
        or [p for p in fp['pads'] if p['num']]
    p1 = c[0]
    if abs(p1['x']) >= abs(p1['y']) * (fp['body'][0] / fp['body'][1]):   # pad o canh trai/phai
        return p1, (-1 if p1['x'] < 0 else 1, 0)
    return p1, (0, -1 if p1['y'] < 0 else 1)

def build(fp):
    bw, bh = fp['body']
    gr = MASK + SILK_CLR + SILK_W/2
    obst = [pad_bbox(p, gr) for p in fp['pads']]
    for p in fp['pads']:
        obst += [(r[0]-gr, r[1]-gr, r[2]+gr, r[3]+gr) for r in p.get('extra', [])]
    if fp.get('poly25'):
        xs = [q[0] for q in fp['poly25']]; ys = [q[1] for q in fp['poly25']]
        obst.append((min(xs) - .3, min(ys) - .3, max(xs) + .3, max(ys) + .3))
    # silk: vien than lui ra ngoai 0.1 + nua net
    o = 0.1 + SILK_W/2
    L, B, R, T = -bw/2 - o, -bh/2 - o, bw/2 + o, bh/2 + o
    silk = []
    if not fp.get('no_silk'):
        for a, b in [((L, B), (R, B)), ((R, B), (R, T)), ((R, T), (L, T)), ((L, T), (L, B))]:
            silk += clip_segment(a, b, obst)
    # dau pin 1: cham tron ngoai pad 1, theo huong ra ngoai
    p1, (dx, dy) = pin1_dir(fp)
    ext = (p1['w'] if dx else p1['h']) / 2 + MASK + SILK_CLR + 0.25
    dot = (p1['x'] + dx * ext, p1['y'] + dy * ext, 0.15)
    # fab: duong bao than + vat goc pin 1
    fab = (bw, bh)
    cu = union(all_copper_boxes(fp) + [(-bw/2, -bh/2, bw/2, bh/2)])
    place = cu                                      # PLACE_BOUND = than U pad
    crt = (place[0] - CRT_GAP, place[1] - CRT_GAP, place[2] + CRT_GAP, place[3] + CRT_GAP)
    crt = tuple(round(v / 0.01) * 0.01 for v in crt)
    return dict(silk=silk, dot=dot, fab=fab, place=place, crt=crt)

def ky(y): return -y

def kicad_mod(fp, g):
    bw, bh = fp['body']
    L = []
    A = L.append
    A('(footprint "%s" (version 20221018) (generator tuna_fpgen) (layer "F.Cu")' % fp['name'])
    A('  (descr "%s | %s | %s%s")' % (fp['part'], fp['descr'], fp['source'], (' | ' + fp['note']) if fp.get('note') else ''))
    A('  (tags "%s %s")' % (fp['part'], fp['dfa']))
    A('  (property "Height" "%s")' % f(fp['height']))
    A('  (property "DFA_DEV_CLASS" "%s")' % fp['dfa'])
    A('  (property "Datasheet" "%s")' % fp['source'])
    A('  (attr %s)' % ('through_hole' if any(p.get('drill') is not None for p in fp['pads']) else 'smd'))
    ty = g['crt'][3] + 0.8
    A('  (fp_text reference "REF**" (at 0 %s) (layer "F.SilkS") (effects (font (size 1 1) (thickness 0.15))))' % f(ky(ty)))
    A('  (fp_text value "%s" (at 0 %s) (layer "F.Fab") (effects (font (size 1 1) (thickness 0.15))))' % (fp['name'], f(ky(g['crt'][1] - 0.8))))
    A('  (fp_text user "${REFERENCE}" (at 0 0) (layer "F.Fab") (effects (font (size 0.5 0.5) (thickness 0.08))))')
    yb = g['crt'][1] - 1.8
    for i, t in enumerate(['MANUFACTURE: ' + fp['mfr'], 'P/N: ' + fp['part']]):
        A('  (fp_text user "%s" (at 0 %s) (layer "Cmts.User") (effects (font (size 0.5 0.5) (thickness 0.08))))' % (t, f(ky(yb - 0.8 * i))))
    # F.Fab: 1 duong bao kin than (poly) + vat goc pin 1 (marking rieng)
    x0, y0, x1, y1 = -bw/2, -bh/2, bw/2, bh/2
    A('  (fp_rect (start %s %s) (end %s %s) (stroke (width %s) (type solid)) (fill none) (layer "F.Fab"))' % (f(x0), f(ky(y1)), f(x1), f(ky(y0)), f(FAB_W)))
    p1, (dx, dy) = pin1_dir(fp)
    c = min(bw, bh) * 0.15
    cx = x0 if p1['x'] < 0 else x1; cy = y1 if p1['y'] > 0 else y0
    sx = 1 if cx == x0 else -1; sy = -1 if cy == y1 else 1
    A('  (fp_line (start %s %s) (end %s %s) (stroke (width %s) (type solid)) (layer "F.Fab"))' % (f(cx + sx*c), f(ky(cy)), f(cx), f(ky(cy + sy*c)), f(FAB_W)))
    for (a, b) in g['silk']:
        A('  (fp_line (start %s %s) (end %s %s) (stroke (width %s) (type solid)) (layer "F.SilkS"))' % (f(a[0]), f(ky(a[1])), f(b[0]), f(ky(b[1])), f(SILK_W)))
    d = g['dot']
    if not fp.get('no_silk'): A('  (fp_circle (center %s %s) (end %s %s) (stroke (width 0.15) (type solid)) (fill solid) (layer "F.SilkS"))' % (f(d[0]), f(ky(d[1])), f(d[0] + d[2]/2), f(ky(d[1]))))
    c_ = g['crt']
    A('  (fp_rect (start %s %s) (end %s %s) (stroke (width %s) (type solid)) (fill none) (layer "F.CrtYd"))' % (f(c_[0]), f(ky(c_[3])), f(c_[2]), f(ky(c_[1])), f(CRT_W)))
    # pads
    for p in fp['pads']:
        lay = ['"F.Cu"'] + (['"F.Paste"'] if p['paste'] else []) + (['"F.Mask"'] if p['mask'] else [])
        if fp.get('poly25') and p['num'] == '25':
            pts = ' '.join('(xy %s %s)' % (f(x), f(ky(y))) for x, y in fp['poly25'])
            A('  (pad "25" smd custom (at 0 0) (size %s %s) (layers %s) (solder_mask_margin %s)' % (f(p['w']), f(p['h']), ' '.join(lay), f(MASK)))
            A('    (options (clearance outline) (anchor rect))')
            A('    (primitives (gr_poly (pts %s) (width 0) (fill yes))))' % pts)
            continue
        if p.get('extra'):
            A('  (pad "%s" smd custom (at %s %s) (size %s %s) (layers %s) (solder_mask_margin %s)' % (p['num'], f(p['x']), f(ky(p['y'])), f(p['w']), f(p['h']), ' '.join(lay), f(MASK)))
            A('    (options (clearance outline) (anchor rect))')
            prims = []
            for (x0, y0, x1, y1) in p['extra']:
                pts = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
                prims.append('(gr_poly (pts %s) (width 0) (fill yes))' % ' '.join('(xy %s %s)' % (f(px - p['x']), f(-(py - p['y']))) for px, py in pts))
            A('    (primitives %s))' % ' '.join(prims))
            continue
        shp = {'rect': 'rect', 'circle': 'circle', 'oval': 'oval'}[p.get('shape', 'rect')]
        mmg = p.get('mm', MASK)
        if p.get('drill') is not None:                  # chan xuyen lo (PTH) hoac lo khong ma (NPTH)
            d = p['drill']
            dr = ('(drill %s)' % f(d)) if not isinstance(d, (tuple, list)) else ('(drill oval %s %s)' % (f(d[0]), f(d[1])))
            if p.get('plated', True):
                A('  (pad "%s" thru_hole %s (at %s %s) (size %s %s) %s (layers "*.Cu" "*.Mask") (solder_mask_margin %s))' % (p['num'], shp, f(p['x']), f(ky(p['y'])), f(p['w']), f(p['h']), dr, f(mmg)))
            else:
                A('  (pad "" np_thru_hole %s (at %s %s) (size %s %s) %s (layers "*.Cu" "*.Mask") (solder_mask_margin %s))' % (shp, f(p['x']), f(ky(p['y'])), f(p['w']), f(p['h']), dr, f(mmg)))
            continue
        A('  (pad "%s" smd %s (at %s %s) (size %s %s) (layers %s) (solder_mask_margin %s))' % (p['num'], shp, f(p['x']), f(ky(p['y'])), f(p['w']), f(p['h']), ' '.join(lay), f(mmg)))
    for (x, y, w, h) in fp.get('mask_ap', []):
        A('  (pad "" smd rect (at %s %s) (size %s %s) (layers "F.Mask"))' % (f(x), f(ky(y)), f(w), f(h)))
    for (x, y, w, h) in fp.get('paste', []):
        A('  (pad "" smd rect (at %s %s) (size %s %s) (layers "F.Paste"))' % (f(x), f(ky(y)), f(w), f(h)))
    if fp.get('keepout'):
        k = fp['keepout']
        A('  (zone (net 0) (net_name "") (layers "F&B.Cu") (hatch edge 0.5) (connect_pads (clearance 0)) (min_thickness 0.25)')
        A('    (keepout (tracks not_allowed) (vias not_allowed) (pads not_allowed) (copperpour not_allowed) (footprints allowed))')
        A('    (fill (thermal_gap 0.5) (thermal_bridge_width 0.5))')
        A('    (polygon (pts (xy %s %s) (xy %s %s) (xy %s %s) (xy %s %s))))' % (f(k[0]), f(ky(k[1])), f(k[2]), f(ky(k[1])), f(k[2]), f(ky(k[3])), f(k[0]), f(ky(k[3]))))
    A(')')
    return '\n'.join(L) + '\n'

def preview(fp, g, path):
    import matplotlib; matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    from matplotlib.patches import Rectangle, Polygon, Circle
    fig, ax = plt.subplots(figsize=(8, 8))
    bw, bh = fp['body']
    c = g['crt']
    ax.add_patch(Rectangle((c[0], c[1]), c[2]-c[0], c[3]-c[1], fill=False, ec='#999', lw=0.6, ls='--'))
    if fp.get('keepout'):
        k = fp['keepout']; ax.add_patch(Rectangle((k[0], k[1]), k[2]-k[0], k[3]-k[1], fc='#fdd', ec='r', lw=0.6, hatch='//'))
    ax.add_patch(Rectangle((-bw/2, -bh/2), bw, bh, fill=False, ec='#b5a000', lw=1.2))
    if fp.get('poly25'):
        ax.add_patch(Polygon(fp['poly25'], fc='#c0392b', ec='k', lw=0.4, alpha=0.85))
    for p in fp['pads']:
        if fp.get('poly25') and p['num'] == '25': continue
        ax.add_patch(Rectangle((p['x']-p['w']/2, p['y']-p['h']/2), p['w'], p['h'], fc='#c0392b', ec='k', lw=0.4, alpha=0.9))
        for (x0, y0, x1, y1) in p.get('extra', []):
            ax.add_patch(Rectangle((x0, y0), x1-x0, y1-y0, fc='#c0392b', ec='k', lw=0.4, alpha=0.9))
        fs = 6 if len(fp['pads']) < 60 else 4
        ax.text(p['x'], p['y'], p['num'], ha='center', va='center', fontsize=fs, color='w')
    for (x, y, w, h) in fp.get('paste', []):
        ax.add_patch(Rectangle((x-w/2, y-h/2), w, h, fc='none', ec='#555', lw=0.6, ls=':'))
    for (x, y, w, h) in fp.get('mask_ap', []):
        ax.add_patch(Rectangle((x-w/2, y-h/2), w, h, fc='none', ec='#0a0', lw=1.0, ls='--'))
    for (a, b) in g['silk']:
        ax.plot([a[0], b[0]], [a[1], b[1]], color='#2a7fff', lw=1.5)
    d = g['dot']; ax.add_patch(Circle((d[0], d[1]), d[2]/2, color='#2a7fff'))
    ax.plot([0], [0], '+', color='k')
    ax.set_aspect('equal'); ax.autoscale_view()
    ax.margins(0.08); ax.grid(True, lw=0.3)
    ax.set_title('%s  (%s)\nden=pad do, vang=than, xanh=silk, cham=paste, xam=courtyard' % (fp['name'], fp['part']), fontsize=9)
    fig.savefig(path, dpi=110, bbox_inches='tight'); plt.close(fig)

def checks(fp):
    msgs = []
    nums = [p['num'] for p in fp['pads']]
    # pitch theo hang
    rows = {}
    for p in fp['pads']:
        key = ('x', round(p['x'], 3)) if p['w'] > p['h'] else ('y', round(p['y'], 3))
        rows.setdefault(key, []).append(p)
    pitches = set()
    for (ax_, v), ps in rows.items():
        if len(ps) < 3: continue
        coord = sorted((p['y'] if ax_ == 'x' else p['x']) for p in ps)
        pitches |= {round(coord[i+1] - coord[i], 3) for i in range(len(coord) - 1)}
    # khe ho giua pad khac so
    mind = 9
    P = [p for p in fp['pads']]
    for i in range(len(P)):
        for j in range(i + 1, len(P)):
            a, b = P[i], P[j]
            if a['num'] == b['num'] or not a['num'] or not b['num']: continue
            gap = 9
            for ga in [pad_bbox(a)] + [tuple(r) for r in a.get('extra', [])]:
                for gb in [pad_bbox(b)] + [tuple(r) for r in b.get('extra', [])]:
                    dx = max(gb[0] - ga[2], ga[0] - gb[2], 0); dy = max(gb[1] - ga[3], ga[1] - gb[3], 0)
                    gap = min(gap, math.hypot(dx, dy))
            if gap < mind: mind = gap; pair = (a['num'], b['num'])
    if mind == 9: pair = None
    return dict(n_pads=len(nums), uniq=sorted(set(nums), key=lambda s: (len(s), s)), pitch=sorted(pitches),
                min_gap=round(mind, 3), min_gap_pair=pair, mask_web=round(mind - 2*MASK, 3))

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.join(os.path.dirname(OUT), 'preview'), exist_ok=True)
    rep = {}
    for fp in FPS:
        g = build(fp)
        open(os.path.join(OUT, fp['name'] + '.kicad_mod'), 'w', newline='\n').write(kicad_mod(fp, g))
        preview(fp, g, os.path.join(os.path.dirname(OUT), 'preview', fp['name'] + '.png'))
        c = checks(fp); c['place'] = [round(v, 3) for v in g['place']]
        rep[fp['name']] = c
        print(fp['name'], json.dumps({k: v for k, v in c.items() if k != 'uniq'}), 'pads', c['uniq'][:3], '...', c['uniq'][-2:])
