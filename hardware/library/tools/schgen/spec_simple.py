import sys; sys.path.insert(0,'/home/claude/altium')
from schgen import make_symbol
def P(num,name,el,side): return dict(num=num,name=name,el=el,side=side)
SPECS=[]
def add(name,desc,des,comment,mfr,mpn,mount,pkg,fp,fpdesc,pins,tmin='N/A',tmax='N/A',spn='N/A',link='N/A',sup='LCSC',supurl='N/A',pk='N/A'):
    SPECS.append(dict(name=name,desc=desc,designator=des,comment=comment,footprint=fp,fp_desc=fpdesc+' (footprint CHUA CO trong PcbLib)',
      params={'Supplier backup URL':'N/A','Packaging':pk,'Supplier':sup,'Supplier Part Number':spn,'Supplier backup':'N/A','Supplier backup Part Number':'N/A',
        'Manufacturer':mfr,'Manufacturer Part Number':mpn,'ComponentLink1Description':'Datasheet','ComponentLink1URL':link,'Mount':mount,
        'Operating Temperature Max':tmax,'Operating Temperature Min':tmin,'Supplier URL':supurl,'Package / Case':pkg},parts=[pins]))
# 1 TCXO 52 MHz, 4 pin 2.0x1.6 (ma chua chot)
add('OSC_TCXO_4PIN','TCXO / clock oscillator 4-pin SMD (52 MHz cho SX1281; ma linh kien chua chot)','Y?','52MHz','N/A','N/A','SMD/SMT','2.0x1.6mm 4-pin','XTAL_2016','TCXO 2.0x1.6mm, pin1 NC/VC, pin2 GND, pin3 OUT, pin4 VCC (thu tu chan CAN doi chieu datasheet ma da chon)',
 [P('4','VCC','PWR','T'),P('1','NC','PASS','L'),P('3','OUT','OUT','R'),P('2','GND','PWR','B')])
# 2 Encoder Alps EC11E15244G1 (5 chan, chua doi chieu datasheet)
add('SW_ALPS_EC11E15244G1','Rotary encoder 15 pulse/30 detent with push switch (Alps EC11E15244G1) - thu tu chan chua doi chieu datasheet','SW?','EC11E15244G1','Alps Alpine','EC11E15244G1','Through-hole','EC11 12mm','SW_EC11E15244G1','Alps EC11E15244G1 (chan: A, C, B + 2 chan nut nhan)',
 [P('A','A','PASS','L'),P('C','C','PASS','L'),P('B','B','PASS','L'),P('S1','SW1','PASS','R'),P('S2','SW2','PASS','R')],spn='C370970')
# 3 SKRHAAE010 (doi chieu datasheet Alps, trang 3)
add('SW_ALPS_SKRHAAE010','5-way tact switch 4 huong + nhan giua, SMD 7.5x7.5 (Alps SKRHAAE010)','SW?','SKRHAAE010','Alps Alpine','SKRHAAE010','SMD/SMT','SMD 7.5x7.5mm 6-pin','SW_SKRHAAE010','Alps SKRHAAE010, 6 chan + 2 pad co khi',
 [P('1','A','PASS','L'),P('2','CENTER','PASS','L'),P('3','C','PASS','L'),P('4','B','PASS','R'),P('6','D','PASS','R'),P('5','COMMON','PASS','B')],
 tmin='- 40 C',tmax='+ 85 C',spn='C202423',link='datasheet\\SW_ALPS_SKRHAAE010.pdf',pk='Tape & Reel')
# 4 MTS-103 SPDT ON-OFF-ON
add('SW_TOGGLE_MTS-103','Toggle switch SPDT ON-OFF-ON 3 vi tri giu (MTS-103), han day','SW?','MTS-103','N/A','MTS-103','Panel / wire','Panel 6mm, 3 solder lug','SW_MTS-103','MTS-103: 3 chan han day (pad han day, chua co footprint)',
 [P('1','1','PASS','L'),P('2','COM','PASS','B'),P('3','3','PASS','R')])
# 5 Keystone 1048
add('BATT_KEYSTONE_1048','18650 battery holder, SMD, Keystone 1048 (+ / -)','BT?','1048','Keystone Electronics','1048','SMD/SMT','18650 single cell','BATT_KEYSTONE_1048','Keystone 1048 18650 holder',
 [P('1','+','PWR','T'),P('2','-','PWR','B')],link='N/A')
# 6 buzzer
add('BUZZER_MAGNETIC_2PIN','Magnetic buzzer 2 chan (ma linh kien chua chot)','BZ?','BUZZER','N/A','N/A','SMD/SMT','2-pin','BUZZER_TBD','Buzzer tu tinh, footprint theo ma se chon',
 [P('1','+','PASS','L'),P('2','-','PASS','R')])
# 7 motor
add('MOTOR_VIBRATION_2PIN','Vibration motor (ERM) 2 chan (ma linh kien chua chot)','M?','MOTOR','N/A','N/A','Wire / SMD','2-pin','MOTOR_TBD','Motor rung ERM, footprint theo ma se chon',
 [P('1','+','PASS','L'),P('2','-','PASS','R')])
if __name__=='__main__':
    for s in SPECS:
        data,pins,rects=make_symbol(s)
        nums=[p['num'] for p in pins]; assert len(nums)==len(set(nums)),s['name']; assert len(s['name'])<=31
        open('/home/claude/altium/gen2/%s.SchLib'%s['name'],'wb').write(data); print(s['name'],len(pins))
