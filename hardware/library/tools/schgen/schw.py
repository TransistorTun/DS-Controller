import struct,random,string
def pstr(s):
    b=s.encode('latin-1'); assert len(b)<256; return bytes([len(b)])+b
def rd_pstr(b,i):
    n=b[i]; return b[i+1:i+1+n].decode('latin-1'),i+1+n
def dec_pin(b):
    d={}; i=0
    d['rt'],=struct.unpack_from('<I',b,0); i=4
    d['unk']=b[i]; i+=1
    d['part'],=struct.unpack_from('<H',b,i); i+=2
    d['disp']=b[i]; i+=1
    d['edges']=bytes(b[i:i+4]); i+=4
    d['desc'],i=rd_pstr(b,i)
    d['formal'],d['el'],d['cong']=b[i:i+3]; i+=3
    d['len'],d['x'],d['y']=struct.unpack_from('<hhh',b,i); i+=6
    d['color'],=struct.unpack_from('<I',b,i); i+=4
    d['name'],i=rd_pstr(b,i); d['des'],i=rd_pstr(b,i)
    d['swap'],i=rd_pstr(b,i); d['pas'],i=rd_pstr(b,i); d['dv'],i=rd_pstr(b,i)
    d['tail']=bytes(b[i:])
    return d
def enc_pin(d):
    o=struct.pack('<I',2)+bytes([d.get('unk',0)])+struct.pack('<H',d['part'])+bytes([d.get('disp',0)])+d.get('edges',b'\0\0\0\0')
    o+=pstr(d.get('desc',''))+bytes([d.get('formal',1),d['el'],d['cong']])
    o+=struct.pack('<hhh',d['len'],d['x'],d['y'])+struct.pack('<I',d.get('color',0x800000))
    o+=pstr(d['name'])+pstr(d['des'])+pstr(d.get('swap',''))+pstr(d.get('pas',''))+pstr(d.get('dv',''))
    return o+d.get('tail',b'')
def uid(): return ''.join(random.choice(string.ascii_uppercase) for _ in range(8))
def txt(d):
    s='|'+'|'.join(f'{k}={v}' for k,v in d.items())+'\0'
    b=s.encode('latin-1'); return struct.pack('<I',len(b))+b
def binrec(b): return struct.pack('<I',len(b)|(1<<24))+b
