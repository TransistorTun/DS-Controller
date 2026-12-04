import sys; sys.path.insert(0,'/home/claude/altium')
from schgen import make_symbol
def P(num,name,el,side): return dict(num=num,name=name,el=el,side=side)
def pw(l,side): return [P(n,nm,'PWR',side) for n,nm in l]
SPECS=[]
def add(name,desc,comment,mfr,mpn,pkg,fp,fpdesc,parts,sup='LCSC',url='N/A'):
    SPECS.append(dict(name=name,desc=desc,designator='U?',comment=comment,footprint=fp,fp_desc=fpdesc+' (footprint CHUA CO trong PcbLib)',
      params={'Manufacturer':mfr,'Manufacturer Part Number':mpn,'ComponentLink1Description':'Datasheet','ComponentLink1URL':'datasheet\\'+name+'.pdf',
              'Mount':'SMD/SMT','Package / Case':pkg,'Supplier':sup,'Supplier URL':url},parts=[parts]))
# BQ25792 (QFN-29, pin 29 = PMID/pad)
add('IC_TI_BQ25792RQMR','I2C 1-4S buck-boost battery charger, dual input, USB PD OTG, 5A, VQFN-29 (RQM)','BQ25792RQMR','Texas Instruments','BQ25792RQMR','VQFN-29 4x4mm','PKG_VQFN-29-4X4','VQFN, 29-Leads, Body 4.0x4.0mm (pin 29 = PMID pad)',
 [P('2','VBUS','PWR','L'),P('3','VBUS','PWR','L'),P('29','PMID','PWR','L'),P('9','VAC1','PWR','L'),P('8','VAC2','PWR','L'),P('11','ACDRV1','PASS','L'),P('10','ACDRV2','PASS','L'),
  P('6','D+','IO','L'),P('7','D-','IO','L'),P('4','BTST1','PASS','L'),P('28','SW1','PASS','L'),P('5','REGN','PWR','L'),
  P('25','SYS','PWR','R'),P('24','SDRV','PASS','R'),P('22','BAT','PWR','R'),P('23','BAT','PWR','R'),P('18','BATP','PASS','R'),P('26','SW2','PASS','R'),P('19','BTST2','PASS','R'),
  P('16','TS','IN','R'),P('17','ILIM_HIZ','IN','R'),P('20','PROG','IN','R'),P('13','CE','IN','R'),P('12','QON','IN','R'),P('14','SCL','IN','R'),P('15','SDA','IO','R'),P('1','STAT','OC','R'),P('21','INT','OC','R'),
  P('27','GND','PWR','B')])
# STUSB4500 QFN-24 + EP
add('IC_ST_STUSB4500QTR','Standalone USB PD sink controller, short-to-VBUS protection, QFN-24','STUSB4500QTR','STMicroelectronics','STUSB4500QTR','QFN-24 4x4mm','PKG_QFN-24','QFN, 24-Leads + EP, Body 4.0x4.0mm',
 [P('24','VDD','PWR','L'),P('22','VSYS','PWR','L'),P('23','VREG_2V7','PWR','L'),P('21','VREG_1V2','PWR','L'),P('2','CC1','IO','L'),P('1','CC1DB','IO','L'),P('4','CC2','IO','L'),P('5','CC2DB','IO','L'),
  P('18','VBUS_VS_DISCH','IN','L'),P('9','DISCH','IO','L'),
  P('7','SCL','IN','R'),P('8','SDA','IO','R'),P('19','~ALERT','OC','R'),P('6','RESET','IN','R'),P('12','ADDR0','IN','R'),P('13','ADDR1','IN','R'),P('11','~ATTACH','OC','R'),
  P('20','~POWER_OK2','OC','R'),P('14','~POWER_OK3','OC','R'),P('15','~GPIO','OC','R'),P('16','~VBUS_EN_SNK','OC','R'),P('17','~A_B_SIDE','OC','R'),P('3','NC','PASS','R'),
  P('10','GND','PWR','B'),P('25','GND','PWR','B')],url='https://www.lcsc.com/product-detail/C2678061.html')
# TPS62933 SOT-583
add('IC_TI_TPS62933DRLR','3.8-30V 3A synchronous buck converter, SOT-583 (DRL)','TPS62933DRLR','Texas Instruments','TPS62933DRLR','SOT-583-8','PKG_SOT-583','SOT-583, 8-Leads',
 [P('3','VIN','PWR','L'),P('2','EN','IN','L'),P('1','RT','IN','L'),P('7','SS_PG','PASS','L'),P('5','SW','OUT','R'),P('6','BST','PASS','R'),P('8','FB','IN','R'),P('4','GND','PWR','B')],
 url='https://www.lcsc.com/product-detail/DC-DC-Converters_Texas-Instruments-TPS62933DRLR_C3200405.html')
# BQ29209 VSON-8
add('IC_TI_BQ29209DRBR','2S secondary overvoltage protection with cell balance, VSON-8 (DRB)','BQ29209DRBR','Texas Instruments','BQ29209DRBR','VSON-8 3x3mm','PKG_VSON-8-3X3','VSON, 8-Leads + thermal pad, Body 3.0x3.0mm',
 [P('7','VDD','PWR','L'),P('1','VC2','IN','L'),P('2','VC1','IN','L'),P('3','VC1_CB','PASS','L'),P('6','CB_EN','IN','L'),P('4','CD','PASS','R'),P('8','OUT','OUT','R'),
  P('5','GND','PWR','B'),P('9','GND','PWR','B')],url='https://www.lcsc.com/product-detail/C139352.html')
# FM7021DB SOT-23-6
add('IC_FUMAN_FM7021DB','2-cell Li-ion battery protection IC, SOT-23-6','FM7021DB','Shenzhen Fuman Electronics','FM7021DB','SOT-23-6','PKG_SOT-23-6','SOT-23, 6-Leads',
 [P('5','VDD','PWR','L'),P('4','VC','PASS','L'),P('3','CS','IN','L'),P('6','VSS','PWR','L'),P('1','OD','OUT','R'),P('2','OC','OUT','R')],url='https://www.lcsc.com/product-detail/C7420386.html')
# 8205A TSSOP-8
add('IC_TECHPUBLIC_8205A','Dual N-MOSFET 20V 6A 18mOhm common-drain, TSSOP-8','8205A','TECH PUBLIC','8205A','TSSOP-8','PKG_TSSOP-8','TSSOP, 8-Leads (pin 1 and 8 = common drain)',
 [P('4','G1','IN','L'),P('2','S1','PASS','L'),P('3','S1','PASS','L'),P('5','G2','IN','L'),P('6','S2','PASS','L'),P('7','S2','PASS','L'),P('1','D1','PASS','R'),P('8','D2','PASS','R')],url='https://www.lcsc.com/product-detail/C7419210.html')
# SX1281 QFN-24 + EP (pin 0 -> 25)
add('IC_SEMTECH_SX1281IMLTRT','2.4GHz LoRa/FLRC/GFSK transceiver, QFN-24 4x4 (EP = pin 0 in datasheet, numbered 25 here)','SX1281IMLTRT','Semtech','SX1281IMLTRT','QFN-24 4x4mm','PKG_QFN-24-4X4','QFN, 24-Leads + EP, Body 4.0x4.0mm',
 [P('19','NSS_CTS','IN','L'),P('18','SCK_RTSN','IN','L'),P('17','MOSI_RX','IN','L'),P('16','MISO_TX','OUT','L'),P('3','~NRESET','IN','L'),P('7','BUSY','OUT','L'),P('8','DIO1','IO','L'),P('9','DIO2','IO','L'),P('10','DIO3','IO','L'),
  P('22','RFIO','IO','R'),P('4','XTA','PASS','R'),P('6','XTB','PASS','R'),P('1','VR_PA','PWR','R'),P('2','VDD_IN','PWR','R'),P('15','VBAT','PWR','R'),P('11','VBAT_IO','PWR','R'),P('12','DCC_FB','PASS','R'),P('14','DCC_SW','PASS','R'),
  P('5','GND','PWR','B'),P('13','GND','PWR','B'),P('20','GND','PWR','B'),P('21','GND','PWR','B'),P('23','GND','PWR','B'),P('24','GND','PWR','B'),P('25','GND','PWR','B')])
# ESP8285H16 QFN-32 + EP
add('IC_ESPRESSIF_ESP8285H16','Wi-Fi SoC with 2MB flash (NRND), QFN-32 5x5','ESP8285H16','Espressif Systems','ESP8285H16','QFN-32 5x5mm','PKG_QFN-32-5X5','QFN, 32-Leads + EP, Body 5.0x5.0mm',
 [P('1','VDDA','PWR','L'),P('30','VDDA','PWR','L'),P('3','VDD3P3','PWR','L'),P('4','VDD3P3','PWR','L'),P('29','VDDD','PWR','L'),P('5','VDD_RTC','PWR','L'),P('11','VDDPST','PWR','L'),P('17','VDDPST','PWR','L'),
  P('2','LNA','IO','L'),P('28','XTAL_IN','IN','L'),P('27','XTAL_OUT','OUT','L'),P('31','RES12K','PASS','L'),P('32','~EXT_RSTB','IN','L'),
  P('6','TOUT','IN','R'),P('7','CHIP_EN','IN','R'),P('8','XPD_DCDC','IO','R'),P('9','MTMS','IO','R'),P('10','MTDI','IO','R'),P('12','MTCK','IO','R'),P('13','MTDO','IO','R'),P('14','GPIO2','IO','R'),P('15','GPIO0','IO','R'),P('16','GPIO4','IO','R'),
  P('18','SDIO_DATA_2','IO','R'),P('19','SDIO_DATA_3','IO','R'),P('20','SDIO_CMD','IO','R'),P('21','SDIO_CLK','IO','R'),P('22','SDIO_DATA_0','IO','R'),P('23','SDIO_DATA_1','IO','R'),P('24','GPIO5','IO','R'),P('25','U0RXD','IO','R'),P('26','U0TXD','IO','R'),
  P('33','GND','PWR','B')])
# SE2431L QFN-24 + pad
add('IC_SKYWORKS_SE2431L-R','2.4GHz front-end module PA/LNA/bypass + antenna switch, QFN-24 3x4','SE2431L-R','Skyworks','SE2431L-R','QFN-24 3x4mm','PKG_QFN-24-3X4','QFN, 24-Leads + EP, Body 3.0x4.0mm',
 [P('6','T/R','IO','L'),P('1','B2','PASS','L'),P('2','B1','PASS','L'),P('23','BOUT','PASS','L'),P('16','ANT_SEL','IN','L'),P('20','CSD','IN','L'),P('21','CPS','IN','L'),P('24','CTX','IN','L'),
  P('15','ANT1','IO','R'),P('13','ANT2','IO','R'),P('3','NC','PASS','R'),P('4','NC','PASS','R'),P('5','NC','PASS','R'),P('7','NC','PASS','R'),P('8','NC','PASS','R'),P('17','NC','PASS','R'),
  P('22','VCC1','PWR','T'),P('19','VCC2','PWR','T'),
  P('9','GND','PWR','B'),P('10','GND','PWR','B'),P('11','GND','PWR','B'),P('12','GND','PWR','B'),P('14','GND','PWR','B'),P('18','GND','PWR','B'),P('25','GND','PWR','B')],url='https://www.lcsc.com/product-detail/C2649471.html')
# ESP32-WROOM-32E-N4 module (39)
nc=[P(str(n),'NC','PASS','R') for n in (17,18,19,20,21,22,32)]
add('IC_ESPRESSIF_ESP32-WROOM-32E-N4','ESP32 Wi-Fi + BT/BLE module, 4MB flash, 18.0x25.5mm','ESP32-WROOM-32E-N4','Espressif Systems','ESP32-WROOM-32E-N4','Module 18.0x25.5mm','PKG_ESP32-WROOM-32E','Module, 38 pads + GND pad 39 (footprint theo datasheet v2.1)',
 [P('2','3V3','PWR','L'),P('3','EN','IN','L'),P('4','SENSOR_VP','IN','L'),P('5','SENSOR_VN','IN','L'),P('6','IO34','IN','L'),P('7','IO35','IN','L'),P('8','IO32','IO','L'),P('9','IO33','IO','L'),P('10','IO25','IO','L'),P('11','IO26','IO','L'),
  P('12','IO27','IO','L'),P('13','IO14','IO','L'),P('14','IO12','IO','L'),P('16','IO13','IO','L'),
  P('23','IO15','IO','R'),P('24','IO2','IO','R'),P('25','IO0','IO','R'),P('26','IO4','IO','R'),P('27','IO16','IO','R'),P('28','IO17','IO','R'),P('29','IO5','IO','R'),P('30','IO18','IO','R'),P('31','IO19','IO','R'),P('33','IO21','IO','R'),
  P('34','RXD0','IO','R'),P('35','TXD0','IO','R'),P('36','IO22','IO','R'),P('37','IO23','IO','R')]+nc+
 [P('1','GND','PWR','B'),P('15','GND','PWR','B'),P('38','GND','PWR','B'),P('39','GND','PWR','B')],url='https://www.lcsc.com/search?q=ESP32-WROOM-32E-N4')
if __name__=='__main__':
    import os
    for s in SPECS:
        data,pins,rects=make_symbol(s)
        nums=[p['num'] for p in pins]; assert len(nums)==len(set(nums)),(s['name'],[n for n in nums if nums.count(n)>1])
        assert len(s['name'])<=31,s['name']
        open('/home/claude/altium/gen/%s.SchLib'%s['name'],'wb').write(data); print(s['name'],len(pins),'pins',len(s['name']))

# ---- bo 15 truong: dien nhiet do hoat dong, packaging, SPN, link hang (v2) ----
OVR={
 'IC_TI_BQ25792RQMR':dict(tmin='- 40 C',tmax='+ 85 C',pk='Tape & Reel',spn='N/A',link='https://www.ti.com/lit/ds/symlink/bq25792.pdf'),
 'IC_ST_STUSB4500QTR':dict(tmin='- 40 C',tmax='+ 105 C',pk='Tape & Reel',spn='C2678061',link='https://www.st.com/resource/en/datasheet/stusb4500.pdf'),
 'IC_TI_TPS62933DRLR':dict(tmin='- 40 C',tmax='+ 150 C',pk='Tape & Reel',spn='C3200405',link='https://www.ti.com/lit/ds/symlink/tps62933.pdf'),
 'IC_TI_BQ29209DRBR':dict(tmin='- 40 C',tmax='+ 105 C',pk='Tape & Reel',spn='C139352',link='https://www.ti.com/lit/ds/symlink/bq29209.pdf'),
 'IC_FUMAN_FM7021DB':dict(tmin='- 40 C',tmax='+ 85 C',pk='N/A',spn='C7420386',link='https://wmsc.lcsc.com/wmsc/upload/file/pdf/v2/lcsc/2306121443_Shenzhen-Fuman-Elec-FM7021DB_C7420386.pdf'),
 'IC_TECHPUBLIC_8205A':dict(tmin='- 55 C',tmax='+ 150 C',pk='N/A',spn='C7419210',link='https://lcsc.com/datasheet/lcsc_datasheet_2306011005_TECH-PUBLIC-8205A_C7419210.pdf'),
 'IC_SEMTECH_SX1281IMLTRT':dict(tmin='- 40 C',tmax='+ 85 C',pk='Tape & Reel',spn='N/A',link='https://www.semtech.com/products/wireless-rf/lora-connect/sx1281'),
 'IC_ESPRESSIF_ESP8285H16':dict(tmin='- 40 C',tmax='+ 105 C',pk='N/A',spn='N/A',link='https://documentation.espressif.com/0a-esp8285_datasheet_en.pdf'),
 'IC_SKYWORKS_SE2431L-R':dict(tmin='- 40 C',tmax='+ 125 C',pk='Tape & Reel',spn='C2649471',link='https://www.skyworksinc.com/-/media/SkyWorks/Documents/Products/1801-1900/SE2431L_202410L.pdf'),
 'IC_ESPRESSIF_ESP32-WROOM-32E-N4':dict(tmin='- 40 C',tmax='+ 85 C',pk='N/A',spn='N/A',link='https://documentation.espressif.com/esp32-wroom-32e_esp32-wroom-32ue_datasheet_en.pdf'),
}
for s in SPECS:
    o=OVR[s['name']]; p=s['params']
    p['Operating Temperature Min']=o['tmin']; p['Operating Temperature Max']=o['tmax']; p['Packaging']=o['pk']
    p['Supplier Part Number']=o['spn']; p['ComponentLink1URL']=o['link']
