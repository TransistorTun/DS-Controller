import struct
class CFB:
    def __init__(s,path):
        d=open(path,'rb').read(); s.d=d
        assert d[:8]==bytes.fromhex('D0CF11E0A1B11AE1')
        s.ssz=1<<struct.unpack_from('<H',d,30)[0]; s.mssz=1<<struct.unpack_from('<H',d,32)[0]
        nfat,dirstart,_,cutoff,mfstart,nmf,difstart,ndif=struct.unpack_from('<IIIIIIII',d,44)
        s.cutoff=cutoff
        difat=list(struct.unpack_from('<109I',d,76))
        sec=difstart
        for _ in range(ndif):
            o=(sec+1)*s.ssz; v=struct.unpack_from('<%dI'%(s.ssz//4),d,o); difat+=v[:-1]; sec=v[-1]
        fat=[]
        for f in difat[:nfat]:
            o=(f+1)*s.ssz; fat+=struct.unpack_from('<%dI'%(s.ssz//4),d,o)
        s.fat=fat
        s.dirdata=s.chain(dirstart)
        s.ents=[]
        for i in range(len(s.dirdata)//128):
            e=s.dirdata[i*128:(i+1)*128]
            nl=struct.unpack_from('<H',e,64)[0]
            name=e[:max(nl-2,0)].decode('utf-16le')
            typ=e[66]; l,r,c=struct.unpack_from('<III',e,68); st,sz=struct.unpack_from('<IQ',e,116)
            s.ents.append(dict(name=name,type=typ,l=l,r=r,c=c,start=st,size=sz))
        root=s.ents[0]; s.ministream=s.chain(root['start'])[:root['size']]
        mf=s.chain(mfstart) if nmf else b''
        s.minifat=struct.unpack_from('<%dI'%(len(mf)//4),mf,0) if mf else ()
    def chain(s,start):
        out=bytearray(); sec=start; seen=0
        while sec<0xFFFFFFFA and seen<10**7:
            o=(sec+1)*s.ssz; out+=s.d[o:o+s.ssz]; sec=s.fat[sec]; seen+=1
        return bytes(out)
    def minichain(s,start):
        out=bytearray(); sec=start
        while sec<0xFFFFFFFA:
            o=sec*s.mssz; out+=s.ministream[o:o+s.mssz]; sec=s.minifat[sec]
        return bytes(out)
    def read(s,e):
        if e['size']<s.cutoff: return s.minichain(e['start'])[:e['size']]
        return s.chain(e['start'])[:e['size']]
    def walk(s,idx=None,path=''):
        # yield (path, entry) via tree traversal
        if idx is None:
            idx=s.ents[0]['c']; 
        res=[]
        def rec(i,pre):
            if i==0xFFFFFFFF: return
            e=s.ents[i]
            rec(e['l'],pre)
            full=pre+'/'+e['name']
            res.append((full,e))
            if e['type']==1: rec(e['c'],full)
            rec(e['r'],pre)
        rec(idx,'')
        return res
