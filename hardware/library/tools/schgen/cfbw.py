import struct
END=0xFFFFFFFE; FREE=0xFFFFFFFF; FATSEC=0xFFFFFFFD
def _key(n): return (len(n), n.upper())
def write_cfb(streams, root_clsid=b'\0'*16, mtime=0):
    """streams: dict '/A/B' -> bytes. Storages implied by paths."""
    # build tree
    tree={}  # name -> ('s',bytes) | ('d',subtree)
    for path,data in streams.items():
        parts=[p for p in path.split('/') if p]
        t=tree
        for p in parts[:-1]:
            assert len(p)<=31
            t=t.setdefault(p,('d',{}))[1]
        assert len(parts[-1])<=31, parts[-1]
        t[parts[-1]]=('s',data)
    ents=[]  # dict entries
    def add(name,typ,data=b'',clsid=b'\0'*16):
        ents.append(dict(name=name,type=typ,color=1,l=FREE,r=FREE,c=FREE,data=data,clsid=clsid,start=END if typ!=2 else END,size=0))
        return len(ents)-1
    root=add('Root Entry',5,clsid=root_clsid)
    def build(sub):
        names=sorted(sub,key=_key)
        idxs=[]
        for n in names:
            kind,val=sub[n]
            i=add(n,2 if kind=='s' else 1, val if kind=='s' else b'')
            if kind=='d': ents[i]['c']=build(val)
            idxs.append(i)
        # balanced BST
        def bst(lo,hi,depth):
            if lo>hi: return FREE,0
            m=(lo+hi)//2; i=idxs[m]
            l,dl=bst(lo,m-1,depth+1); r,dr=bst(m+1,hi,depth+1)
            ents[i]['l']=l; ents[i]['r']=r
            return i,1+max(dl,dr)
        top,h=bst(0,len(idxs)-1,0) if idxs else (FREE,0)
        # colour: all black, except nodes on last level when tree is not perfect -> red
        n=len(idxs)
        if idxs and (n+1)&n:  # not 2^k-1
            def mark(i,d):
                if i==FREE: return
                e=ents[i]; 
                if d==h-1: e['color']=0
                mark(e['l'],d+1); mark(e['r'],d+1)
            mark(top,0)
        return top
    ents[root]['c']=build(tree)
    # sectors
    SS=512; MS=64; CUT=4096
    mini=bytearray(); minifat=[]
    large=[]  # (entry idx)
    for i,e in enumerate(ents):
        if e['type']!=2: continue
        d=e['data']; e['size']=len(d)
        if len(d)==0: e['start']=END; continue
        if len(d)<CUT:
            e['start']=len(mini)//MS
            n=(len(d)+MS-1)//MS
            for k in range(n): minifat.append(len(mini)//MS+k+1 if k<n-1 else END)
            mini+=d+b'\0'*(n*MS-len(d))
            # fix minifat indexes: entries appended in order, recompute
        else: large.append(i)
    # recompute minifat properly
    minifat=[]; pos=0
    for i,e in enumerate(ents):
        if e['type']==2 and 0<len(e['data'])<CUT:
            n=(len(e['data'])+MS-1)//MS
            e['start']=pos
            for k in range(n): minifat.append(pos+k+1 if k<n-1 else END)
            pos+=n
    ents[root]['size']=len(mini); 
    def nsec(b,s): return (b+s-1)//s
    n_dir=nsec(len(ents)*128,SS)
    n_mf=nsec(len(minifat)*4,SS)
    n_mini=nsec(len(mini),SS)
    n_large=sum(nsec(len(ents[i]['data']),SS) for i in large)
    base=n_dir+n_mf+n_mini+n_large
    n_fat=1
    while n_fat*128 < base+n_fat: n_fat+=1
    assert n_fat<=109
    fat=[FREE]*(n_fat*128)
    cur=0
    for k in range(n_fat): fat[cur]=FATSEC; cur+=1
    def chain(n):
        nonlocal cur
        s=cur
        for k in range(n): fat[cur]=cur+1 if k<n-1 else END; cur+=1
        return s if n else END
    dir_start=chain(n_dir); mf_start=chain(n_mf); ministart=chain(n_mini)
    ents[root]['start']=ministart if n_mini else END
    body=bytearray()
    # order of sector data must match allocation order: fat, dir, minifat, mini, large
    fatb=struct.pack('<%dI'%len(fat),*fat)
    dirb=bytearray()
    for i in large:
        ents[i]['start']=chain(nsec(len(ents[i]['data']),SS))
    # now fat is final
    fatb=struct.pack('<%dI'%len(fat),*fat)
    for e in ents:
        nm=e['name'].encode('utf-16le')
        rec=nm+b'\0'*(64-len(nm))
        rec+=struct.pack('<HBB',len(nm)+2,e['type'],e['color'])
        rec+=struct.pack('<III',e['l'],e['r'],e['c'])
        rec+=e['clsid']+struct.pack('<I',0)+struct.pack('<QQ',0,0)
        rec+=struct.pack('<IQ',e['start'] if e['size'] or e['type']!=2 else END,e['size'])
        if e['type']==1: rec=rec[:116]+struct.pack('<IQ',0,0)
        if e['type']==5: rec=rec[:116]+struct.pack('<IQ',e['start'],e['size'])
        assert len(rec)==128
        dirb+=rec
    while len(dirb)%SS: dirb+=b'\xff\xff\xff\xff\x00\x00'+b'\0'*0 if False else b''; break
    # pad directory with free entries
    free_entry=(b'\0'*64+struct.pack('<HBB',0,0,0)+struct.pack('<III',FREE,FREE,FREE)+b'\0'*16+b'\0'*4+b'\0'*16+struct.pack('<IQ',0,0))
    while len(dirb)<n_dir*SS: dirb+=free_entry
    mfb=struct.pack('<%dI'%len(minifat),*minifat)+b'\xff'*(n_mf*SS-len(minifat)*4)
    miniblk=bytes(mini)+b'\0'*(n_mini*SS-len(mini))
    largeb=b''.join(bytes(ents[i]['data'])+b'\0'*(nsec(len(ents[i]['data']),SS)*SS-len(ents[i]['data'])) for i in large)
    hdr=bytearray(b'\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1'+b'\0'*16)
    hdr+=struct.pack('<HHHHH',0x3E,3,0xFFFE,9,6)+b'\0'*6
    hdr+=struct.pack('<IIIIIIIII',0,n_fat,dir_start,0,CUT,mf_start if n_mf else END,n_mf,END,0)
    difat=list(range(n_fat))+[FREE]*(109-n_fat)
    hdr+=struct.pack('<109I',*difat)
    assert len(hdr)==512
    return bytes(hdr)+fatb+bytes(dirb)+mfb+miniblk+largeb
