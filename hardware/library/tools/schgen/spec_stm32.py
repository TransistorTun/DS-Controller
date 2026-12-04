import openpyxl,os,sys
sys.path.insert(0,'/home/claude/altium')
wb=openpyxl.load_workbook('/mnt/user-data/outputs/DS-Controller_BOM_v0.4.xlsx'); ws=wb['BOM']
row=[r for r in ws.iter_rows(values_only=True) if r[3]=='STM32F407VGT6'][0]
link=row[7]
PIN100="""1 PE2|2 PE3|3 PE4|4 PE5|5 PE6|6 VBAT|7 PC13|8 PC14|9 PC15|10 VSS|11 VDD|12 PH0|13 PH1|14 NRST|15 PC0|16 PC1|17 PC2|18 PC3|19 VDD|20 VSSA|21 VREF+|22 VDDA|23 PA0|24 PA1|25 PA2|26 PA3|27 VSS|28 VDD|29 PA4|30 PA5|31 PA6|32 PA7|33 PC4|34 PC5|35 PB0|36 PB1|37 PB2|38 PE7|39 PE8|40 PE9|41 PE10|42 PE11|43 PE12|44 PE13|45 PE14|46 PE15|47 PB10|48 PB11|49 VCAP_1|50 VDD|51 PB12|52 PB13|53 PB14|54 PB15|55 PD8|56 PD9|57 PD10|58 PD11|59 PD12|60 PD13|61 PD14|62 PD15|63 PC6|64 PC7|65 PC8|66 PC9|67 PA8|68 PA9|69 PA10|70 PA11|71 PA12|72 PA13|73 VCAP_2|74 VSS|75 VDD|76 PA14|77 PA15|78 PC10|79 PC11|80 PC12|81 PD0|82 PD1|83 PD2|84 PD3|85 PD4|86 PD5|87 PD6|88 PD7|89 PB3|90 PB4|91 PB5|92 PB6|93 PB7|94 BOOT0|95 PB8|96 PB9|97 PE0|98 PE1|99 VSS|100 VDD"""
pins=[]
for t in PIN100.split('|'):
    n,name=t.split(); pins.append((int(n),name))
assert [n for n,_ in pins]==list(range(1,101))
def key(name):
    import re
    m=re.match(r'P([A-H])(\d+)$',name); return (m.group(1),int(m.group(2))) if m else None
disp={'PC14':'PC14-OSC32_IN','PC15':'PC15-OSC32_OUT','PH0':'PH0-OSC_IN','PH1':'PH1-OSC_OUT'}
io=[];pw=[]
for n,name in pins:
    if name.startswith('V') and name not in('VREF+','VCAP_1','VCAP_2') or name.startswith('VBAT'): pw.append(dict(num=n,name=name,el='PWR'))
    else: io.append((n,name))
p1=[]
for n,name in io:
    k=key(name); nm=disp.get(name,name)
    if k: 
        side='L' if k[0] in 'ABC' else 'R'
        p1.append(dict(num=n,name=nm,el='IO',side=side,_k=(0 if side=='L' else 1,k)))
    elif name=='NRST': p1.append(dict(num=n,name='~NRST',el='IN',side='R',_k=(1,('Z',1))))
    elif name=='BOOT0': p1.append(dict(num=n,name='BOOT0',el='IN',side='R',_k=(1,('Z',2))))
    else: p1.append(dict(num=n,name=name,el='PWR',side='R',_k=(1,('Z',3,n))))
p1.sort(key=lambda p:p['_k'])
for p in p1: del p['_k']
# power part: supply on left, grounds on right
p2=[]
for p in sorted(pw,key=lambda p:(p['name'],p['num'])):
    p['side']='R' if p['name'] in('VSS','VSSA') else 'L'
    p2.append(p)
spec=dict(name='IC_ST_MCU_STM32F407VGT6',desc='ARM Cortex-M4F MCU, 168 MHz, 1 MB flash, 192 KB SRAM, USB OTG FS, SDIO, LQFP-100',
  designator='U?',comment='STM32F407VGT6',footprint='PKG_LQFP-100',fp_desc='LQFP, 100-Leads, Body 14.0x14.0mm, Pitch 0.5mm (footprint CHUA CO trong PcbLib)',
  params={'Manufacturer':'STMicroelectronics','Manufacturer Part Number':'STM32F407VGT6','ComponentLink1Description':'Datasheet',
          'ComponentLink1URL':'https://www.st.com/resource/en/datasheet/stm32f407vg.pdf','Mount':'SMD/SMT','Operating Temperature Max':'+ 85 C','Operating Temperature Min':'- 40 C',
          'Package / Case':'LQFP-100','Supplier':'LCSC','Supplier URL':link,'Packaging':'Tray'},
  parts=[p1,p2])
