import struct,random,string,math,sys
sys.path.insert(0,'/home/claude/altium')
from schw import *
from cfbw import write_cfb
EL={'IN':0,'IO':1,'OUT':2,'OC':3,'PASS':4,'HIZ':5,'OE':6,'PWR':7}
AREA=11599871; LINE=128; TXT=8388608
STD_PARAMS=['Supplier backup URL','Packaging','Supplier','Supplier Part Number','Supplier backup','Supplier backup Part Number',
 'Manufacturer','Manufacturer Part Number','ComponentLink1Description','ComponentLink1URL','Mount','Operating Temperature Max','Operating Temperature Min','Supplier URL','Package / Case']
def rot_of(side): return {'L':2,'R':0,'T':1,'B':3}[side]
def overbar(n):  # '/NAME' -> N\A\M\E\
    if n.startswith('~'): return ''.join(c+'\\' for c in n[1:])
    return n
def layout_part(pins, side_order=('L','R','T','B')):
    """pins: list of dict(num,name,el,side). returns placed pins + rect."""
    by={s:[p for p in pins if p['side']==s] for s in 'LRTB'}
    rows=max(len(by['L']),len(by['R']),1)
    cols=max(len(by['T']),len(by['B']),0)
    cw=lambda s: max([len(overbar(p['name']).replace('\\','')) for p in by[s]] or [0])
    inner=(cw('L')+cw('R'))*6+40
    wtop=cols*10+20
    w=max(100,inner,wtop); half=int(math.ceil(w/2/10.0)*10)
    height=(rows+1)*10 if not (by['T'] or by['B']) else (rows+1)*10+20
    top=10*int(math.ceil(height/20.0)); bottom=top-height
    placed=[]
    ytop=top-10-(10 if (by['T']) else 0)
    for s in 'LR':
        for k,p in enumerate(by[s]):
            placed.append(dict(p,x=-half if s=='L' else half,y=ytop-10*k,rot=rot_of(s)))
    for s,yy in (('T',top),('B',bottom)):
        n=len(by[s]); x0=-10*((n-1)//2)
        for k,p in enumerate(by[s]):
            placed.append(dict(p,x=x0+10*k,y=yy,rot=rot_of(s)))
    return placed,(-half,bottom,half,top)
def make_symbol(spec):
    """spec: name, desc, designator, comment, footprint, fp_desc, params{}, parts:[ [pins...], ...]"""
    recs=[]  # list of ('t',dict)|('b',bytes)
    parts=spec['parts']
    allpins=[]; rects=[]
    for pi,plist in enumerate(parts,1):
        placed,r=layout_part(plist)
        for p in placed: p['part']=pi
        allpins+=placed; rects.append((pi,r))
    comp={'RECORD':1,'LibReference':spec['name'],'ComponentDescription':spec['desc'],'PartCount':len(parts)+1,'DisplayModeCount':1,
          'IndexInSheet':-1,'OwnerPartId':-1,'CurrentPartId':1,'LibraryPath':'*','SourceLibraryName':'*','SheetPartFileName':'*','TargetFileName':'*',
          'UniqueID':uid(),'AreaColor':AREA,'Color':LINE,'PartIDLocked':'T','AllPinCount':len(allpins)}
    recs.append(('t',comp))
    # hidden params
    P=dict(spec['params']); idx=0
    for n in STD_PARAMS:
        d={'RECORD':41}
        if idx: d['IndexInSheet']=idx
        d.update({'OwnerPartId':-1,'Location.X':-5,'Location.Y':15,'Color':TXT,'FontID':1,'IsHidden':'T','Text':P.get(n,'N/A'),'Name':n,'UniqueID':uid()})
        recs.append(('t',d)); idx+=1
    for pi,(l,b,r_,t) in rects:
        recs.append(('t',{'RECORD':14,'IsNotAccesible':'T','OwnerPartId':pi,'Location.X':l,'Location.Y':b,'Corner.X':r_,'Corner.Y':t,'LineWidth':1,'Color':LINE,'AreaColor':AREA,'IsSolid':'T','UniqueID':uid()}))
    for p in allpins:
        recs.append(('b',enc_pin(dict(part=p['part'],name=overbar(p['name']),des=str(p['num']),el=EL[p['el']],cong=0x38|p['rot'],len=20,x=p['x'],y=p['y']))))
    recs.append(('t',{'RECORD':34,'IndexInSheet':-1,'OwnerPartId':-1,'Location.X':-5,'Location.Y':5,'Color':TXT,'FontID':1,'Text':spec.get('designator','U?'),'Name':'Designator','ReadOnlyState':1,'UniqueID':uid()}))
    recs.append(('t',{'RECORD':41,'IndexInSheet':-1,'OwnerPartId':-1,'Location.X':-5,'Location.Y':-15,'Color':TXT,'FontID':1,'Text':spec.get('comment','*'),'Name':'Comment','UniqueID':uid()}))
    recs.append(('t',{'RECORD':44}))
    i44=len(recs)-1
    recs.append(('t',{'RECORD':45,'OwnerIndex':i44,'IndexInSheet':-1,'Description':spec['fp_desc'],'ModelName':spec['footprint'],'ModelType':'PCBLIB','DatafileCount':1,
                      'ModelDatafileEntity0':spec['footprint'],'ModelDatafileKind0':'PCBLib','IsCurrent':'T','UniqueID':uid()}))
    i45=len(recs)-1
    recs.append(('t',{'RECORD':46,'OwnerIndex':i45}))
    recs.append(('t',{'RECORD':48,'OwnerIndex':i45}))
    data=b''.join(txt(d) if k=='t' else binrec(d) for k,d in recs)
    hdr={'HEADER':'Protel for Windows - Schematic Library Editor Binary File Version 5.0','Weight':len(recs)+1,'MinorVersion':9,'UniqueID':uid(),
         'FontIdCount':1,'Size1':10,'FontName1':'Times New Roman','UseMBCS':'T','IsBOC':'T','SheetStyle':9,'BorderOn':'T','SheetNumberSpaceSize':12,
         'AreaColor':16317695,'SnapGridOn':'T','SnapGridSize':10,'VisibleGridOn':'T','VisibleGridSize':10,'CustomX':18000,'CustomY':18000,
         'UseCustomSheet':'T','ReferenceZonesOn':'T','Display_Unit':0,'CompCount':1,'LibRef0':spec['name'],'CompDescr0':spec['desc'],'PartCount0':len(parts)+1}
    fh=txt(hdr)
    storage=txt({'HEADER':'Icon storage'})
    st={'/FileHeader':fh,'/Storage':storage,'/'+spec['name']+'/Data':data}
    return write_cfb(st, root_clsid=spec.get('clsid',b'\0'*16)), allpins, rects
