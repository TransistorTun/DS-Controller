import sys; sys.path.insert(0,'/home/claude/altium')
def svg(pins,rects,title,scale=2.0):
    parts=sorted({p['part'] for p in pins})
    out=[];ox=0
    W=0
    blocks=[]
    for pi,(l,b,r,t) in rects:
        pw=(r-l)+2*(140)+40; ph=(t-b)+2*60
        blocks.append((pi,l,b,r,t,pw,ph))
    tw=sum(b[5] for b in blocks)*scale; th=max(b[6] for b in blocks)*scale+30
    s=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{tw:.0f}" height="{th:.0f}" font-family="monospace" font-size="8"><rect width="100%" height="100%" fill="#fffff0"/>',f'<text x="6" y="14" font-size="11">{title}</text>']
    x0=0
    for pi,l,b,r,t,pw,ph in blocks:
        def X(x): return x0+(x-l+140+20)*scale
        def Y(y): return 30+(t-y+60)*scale
        s.append(f'<rect x="{X(l):.1f}" y="{Y(t):.1f}" width="{(r-l)*scale:.1f}" height="{(t-b)*scale:.1f}" fill="#ffffb0" stroke="#800000" stroke-width="1.2"/>')
        for p in [q for q in pins if q['part']==pi]:
            x,y=p['x'],p['y']; rot=p['rot']
            dx,dy={0:(20,0),2:(-20,0),1:(0,20),3:(0,-20)}[rot]
            s.append(f'<line x1="{X(x):.1f}" y1="{Y(y):.1f}" x2="{X(x+dx):.1f}" y2="{Y(y+dy):.1f}" stroke="#800000" stroke-width="1"/>')
            nm=p['name'].replace('\\','').lstrip('~')
            if rot==2: s.append(f'<text x="{X(x)+3:.1f}" y="{Y(y)+3:.1f}" fill="#000080">{nm}</text><text x="{X(x+dx)-2:.1f}" y="{Y(y)-2:.1f}" text-anchor="end" fill="#555" font-size="6">{p["num"]}</text>')
            elif rot==0: s.append(f'<text x="{X(x)-3:.1f}" y="{Y(y)+3:.1f}" text-anchor="end" fill="#000080">{nm}</text><text x="{X(x+dx)+2:.1f}" y="{Y(y)-2:.1f}" fill="#555" font-size="6">{p["num"]}</text>')
        s.append(f'<text x="{X(l):.1f}" y="{Y(t)-8:.1f}" font-size="9" fill="#444">part {pi}</text>')
        x0+=pw*scale
    s.append('</svg>'); return '\n'.join(s)
