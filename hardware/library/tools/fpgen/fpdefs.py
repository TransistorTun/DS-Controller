# Bang so lieu footprint DS-Controller (mm). Toa do "toan hoc": X sang phai, Y len tren,
# nhin tu mat tren (top view). Goc = tam than linh kien (SMD).
# Moi so lieu ghi nguon (trang/hinh datasheet). "SUY RA" = datasheet khong cho land pattern.

def pad(num, x, y, w, h, paste=True, mask=True, **kw):
    """kw: shape='rect'|'circle'|'oval', drill=d hoac (w, h) khe, plated=True/False (False = NPTH, num ''),
    mm=solder mask margin rieng (mac dinh 0.05)."""
    d = dict(num=str(num), x=x, y=y, w=w, h=h, paste=paste, mask=mask)
    d.update(kw)
    return d

def side_row(nums, start, step, fixed, axis, w, h):
    """nums dat lien tiep; axis='y' -> pad cung X=fixed, Y chay tu start buoc step."""
    out = []
    for i, n in enumerate(nums):
        v = round(start + i * step, 4)
        out.append(pad(n, fixed, v, w, h) if axis == 'y' else pad(n, v, fixed, w, h))
    return out

def quad(n_side, pitch, center, plen, pw, first=1):
    """QFN/QFP 4 canh, pin 1 o dau canh trai (tren), dem nguoc chieu kim dong ho (top view)."""
    k = (n_side - 1) / 2 * pitch
    P = []
    nums = list(range(first, first + 4 * n_side))
    s = [nums[i*n_side:(i+1)*n_side] for i in range(4)]
    P += side_row(s[0], +k, -pitch, -center, 'y', plen, pw)   # trai: tren -> duoi
    P += side_row(s[1], -k, +pitch, -center, 'x', pw, plen)   # duoi: trai -> phai
    P += side_row(s[2], -k, +pitch, +center, 'y', plen, pw)   # phai: duoi -> tren
    P += side_row(s[3], +k, -pitch, +center, 'x', pw, plen)   # tren: phai -> trai
    return P

def dual(n_side, pitch, center, plen, pw):
    """SOIC/SOT/SON 2 hang: 1..n trai tren->duoi, n+1..2n phai duoi->tren."""
    k = (n_side - 1) / 2 * pitch
    P = side_row(range(1, n_side + 1), +k, -pitch, -center, 'y', plen, pw)
    P += side_row(range(n_side + 1, 2 * n_side + 1), -k, +pitch, +center, 'y', plen, pw)
    return P

def paste_grid(cx, cy, w, h, nx, ny, gap):
    """Chia o paste cho EP: nx x ny o, khe 'gap' giua cac o, vien ngoai trung mep EP."""
    cw = (w - (nx - 1) * gap) / nx; ch = (h - (ny - 1) * gap) / ny
    out = []
    for i in range(nx):
        for j in range(ny):
            x = cx - w/2 + cw/2 + i * (cw + gap); y = cy - h/2 + ch/2 + j * (ch + gap)
            out.append((round(x, 4), round(y, 4), round(cw, 4), round(ch, 4)))
    return out

FPS = []

# 1 ---------------------------------------------------------------- STM32F407VGT6
FPS.append(dict(
    name='PKG_LQFP-100', part='STM32F407VGT6', mfr='STMicroelectronics',
    descr='LQFP-100 14x14mm, pitch 0.5mm',
    source='DS8626 Rev12: Table 93 (p173), Figure 78 recommended footprint (p174)',
    pads=quad(25, 0.5, 7.75, 1.2, 0.3), body=(14.0, 14.0), height=1.6, dfa='qfp',
    paste=[], derived=False))

# 2 ---------------------------------------------------------------- STUSB4500QTR
P = quad(6, 0.5, 1.9, 0.6, 0.25) + [pad(25, 0, 0, 2.7, 2.7, paste=False)]
FPS.append(dict(
    name='PKG_QFN-24-4X4_STUSB4500', part='STUSB4500QTR', mfr='STMicroelectronics',
    descr='QFN-24 4x4mm EP 2.7mm, pitch 0.5mm',
    source='DS12499 Rev8: Table 23 + Figure 12 recommended footprint (p32)',
    pads=P, body=(4.0, 4.0), height=1.0, dfa='mlf',
    paste=paste_grid(0, 0, 2.7, 2.7, 2, 2, 0.3), derived=False,
    note='Datasheet khong cho stencil EP: chia 2x2 khe 0.3mm (~55%) theo thuc hanh chung'))

# 3 ---------------------------------------------------------------- SX1281IMLTRT
P = quad(6, 0.5, 2.0, 0.8, 0.3) + [pad(25, 0, 0, 2.7, 2.7, paste=False)]
FPS.append(dict(
    name='PKG_QFN-24-4X4_SX1281', part='SX1281IMLTRT', mfr='Semtech',
    descr='QFN-24 4x4mm EP 2.7mm, pitch 0.5mm (EP = pin 0 datasheet -> 25)',
    source='SX1280/81 DS Rev3.2: Fig.17-2 package (p152), Fig.17-3 land pattern C4.00 G3.20 X0.30 Y0.80 Z4.80 H=K2.70 (p153)',
    pads=P, body=(4.0, 4.0), height=1.0, dfa='mlf',
    paste=paste_grid(0, 0, 2.7, 2.7, 2, 2, 0.3), derived=False,
    note='Stencil EP 2x2 khe 0.3mm (~55%, datasheet khong cho). Huong pin 1 tren hinh land pattern Semtech khong ro: theo JEDEC (pin 1 tren-trai, nguoc kim dong ho)'))

# 4 ---------------------------------------------------------------- TPS62933DRLR
FPS.append(dict(
    name='PKG_SOT-583', part='TPS62933DRLR', mfr='Texas Instruments',
    descr='SOT-583 (DRL0008A) 8 chan, pitch 0.5mm',
    source='TPS62933 datasheet: DRL0008A package outline + example board layout (p48-49)',
    pads=dual(4, 0.5, 0.74, 0.67, 0.30), body=(1.2, 2.1), height=0.6, dfa='sot',
    paste=[], derived=False))

# 5 ---------------------------------------------------------------- BQ29209DRBR
P = dual(4, 0.65, 1.4, 0.6, 0.3) + [pad(9, 0, 0, 1.65, 2.4, paste=False)]
FPS.append(dict(
    name='PKG_VSON-8-3X3', part='BQ29209DRBR', mfr='Texas Instruments',
    descr='VSON-8 3x3mm (DRB) + thermal pad, pitch 0.65mm',
    source='BQ29209 datasheet: DRB0008B package outline + example board layout (p21-22)',
    pads=P, body=(3.0, 3.0), height=1.0, dfa='mlf',
    paste=[(0, 0.63, 1.47, 1.06), (0, -0.63, 1.47, 1.06)], derived=False,
    note='Paste EP theo TI example stencil DRB0008B (p23): 2 o 1.47x1.06, tam +-0.63 (81%)'))

# 6 ---------------------------------------------------------------- SE2431L-R
# Board Metal (Fig.6 p11). Than 4.0 (X) x 3.0 (Y) trong huong cua hinh nay.
P = []
P += [pad(i + 1, -1.2 + 0.4 * i, -1.40, 0.20, 0.60) for i in range(7)]          # 1..7 duoi
P += [pad(8, 1.90, -0.80, 0.60, 0.20)]
P += [pad(9 + i, 1.90, -0.40 + 0.4 * i, 0.60, 0.20) for i in range(4)]           # 9..12 phai (GND)
P += [pad(13 + i, 1.2 - 0.4 * i, 1.40, 0.20, 0.60) for i in range(7)]           # 13..19 tren
P += [pad(20 + i, -1.90, 0.80 - 0.4 * i, 0.60, 0.20) for i in range(5)]         # 20..24 trai
for p_ in P:
    if p_['num'] in ('9', '10', '11', '12', '14', '18'):
        p_['paste'] = True     # nam tren vung dong GND, van in kem nhu pad thuong
SE_POLY = [(-1.35, -0.85), (1.35, -0.85), (1.35, -0.50), (2.20, -0.50), (2.20, 0.90),
           (1.526, 0.90), (1.484, 0.85), (0.90, 0.85), (0.90, 1.70), (0.70, 1.70), (0.70, 0.85),
           (-0.70, 0.85), (-0.70, 1.70), (-0.90, 1.70), (-0.90, 0.85), (-1.35, 0.85)]
P += [pad(25, 0, 0, 2.70, 1.70, paste=False, mask=False)]
FPS.append(dict(
    name='PKG_QFN-24-3X4', part='SE2431L-R', mfr='Skyworks',
    descr='QFN-24 3x4mm, pitch 0.4mm, vung dong GND lien pin 9-12,14,18,EP(25)',
    source='SE2431L datasheet 202410L: Fig.6 Board Metal (p11), Fig.8 package 3.00x4.00x0.85 (p12)',
    pads=P, poly25=SE_POLY, body=(4.0, 3.0), height=0.9, dfa='mlf',
    mask_ap=[(0, 0, 2.50, 1.50)],
    paste=[(x, y, 1.03, 0.53) for x in (-0.615, 0.615) for y in (-0.365, 0.365)], derived=False,
    note='Board Metal/Solder Mask/Stencil theo Fig.6 p11: mask pad 0.30x0.70, mask EP 2.50x1.50 (vung dong con lai phu mask), stencil EP 4 o 1.03x0.53 khe 0.20 (57%). Via 15x d0.254 (Note 4) de layout tu dat'))

# 7 ---------------------------------------------------------------- ESP32-WROOM-32E
P = []
P += [pad(i + 1, -8.75, 5.26 - 1.27 * i, 1.5, 0.9) for i in range(14)]          # 1..14 trai
P += [pad(15 + i, -5.715 + 1.27 * i, -12.50, 0.9, 1.5) for i in range(10)]      # 15..24 duoi
P += [pad(25 + i, 8.75, -11.25 + 1.27 * i, 1.5, 0.9) for i in range(14)]        # 25..38 phai
for i in range(3):
    for j in range(3):
        P.append(pad(39, -1.50 + (i - 1) * 1.4, -2.46 + (j - 1) * 1.4, 0.9, 0.9))
FPS.append(dict(
    name='PKG_ESP32-WROOM-32E', part='ESP32-WROOM-32E-N4', mfr='Espressif Systems',
    descr='Module ESP32-WROOM-32E 18.0x25.5mm, 38 pad + GND 39 (9 pad 0.9mm)',
    source='ESP32-WROOM-32E datasheet v2.1: Fig.10 dimensions (p40), Fig.13 recommended PCB land pattern (p43)',
    pads=P, body=(18.0, 25.5), height=3.25, dfa='conn-sm',
    keepout=(-9.0, 6.56, 9.0, 12.75), paste=[], derived=False,
    note='Vung anten (Keep-Out) theo Fig.13; toa do pad do tren hinh, doi chieu voi cac kich thuoc ghi 1.27/17.5/16.51/10.29/7.5/3.285'))

# 8 ---------------------------------------------------------------- FM7021DB
FPS.append(dict(
    name='PKG_SOT-23-6_FM7021DB', part='FM7021DB', mfr='Fuman',
    descr='SOT-23-6, pitch 0.95mm',
    source='FM7021DB v1.2 p5 (kich thuoc goi); land pattern: TI DBV0006A example board layout (cung goi JEDEC MO-178)',
    pads=dual(3, 0.95, 1.3, 1.1, 0.6), body=(1.6, 2.9), height=1.24, dfa='sot',
    paste=[], derived=True,
    note='Datasheet Fuman khong co land pattern; dung land TI DBV0006A (pad 1.1x0.6, tam hang 2.6)'))

# 9 ---------------------------------------------------------------- 8205A
FPS.append(dict(
    name='PKG_TSSOP-8_8205A', part='8205A', mfr='TECH PUBLIC',
    descr='TSSOP-8 4.4x3.0mm, pitch 0.65mm',
    source='8205A Techpublic p6 (kich thuoc goi); land pattern: TI PW0008A example board layout',
    pads=dual(4, 0.65, 2.9, 1.5, 0.45), body=(4.4, 3.0), height=1.1, dfa='sop',
    paste=[], derived=True,
    note='Datasheet Techpublic khong co land pattern; dung land TI PW0008A (pad 1.5x0.45, tam hang 5.8). Cao = C max 0.95 + h max 0.15'))

# 10 --------------------------------------------------------------- ESP8285H16
P = quad(8, 0.5, 2.5, 0.9, 0.25) + [pad(33, 0, 0, 3.7, 3.7, paste=False)]
FPS.append(dict(
    name='PKG_QFN-32-5X5_ESP8285', part='ESP8285H16', mfr='Espressif Systems',
    descr='QFN-32 5x5mm EP 3.7mm, pitch 0.5mm',
    source='ESP8285 datasheet 2025.11 Fig.6-1 (p21): D=E 5.00, D2=E2 3.70, b 0.25, L 0.40, e 0.50',
    pads=P, body=(5.0, 5.0), height=0.9, dfa='mlf',
    paste=paste_grid(0, 0, 3.7, 3.7, 2, 2, 0.3), derived=True,
    note='Datasheet khong co land pattern: SUY RA theo IPC-7351B muc N (Z 5.90, G 4.10, X 0.25), EP = D2 danh dinh 3.70; stencil EP 2x2 khe 0.3mm (~57%)'))

# Symbol hien tai tham chieu ten nao (de doi ModelName)
SYMBOL_FP = {
    'IC_ST_MCU_STM32F407VGT6': ('PKG_LQFP-100', 'PKG_LQFP-100'),
    'IC_ST_STUSB4500QTR': ('PKG_QFN-24', 'PKG_QFN-24-4X4_STUSB4500'),
    'IC_SEMTECH_SX1281IMLTRT': ('PKG_QFN-24-4X4', 'PKG_QFN-24-4X4_SX1281'),
    'IC_TI_TPS62933DRLR': ('PKG_SOT-583', 'PKG_SOT-583'),
    'IC_TI_BQ29209DRBR': ('PKG_VSON-8-3X3', 'PKG_VSON-8-3X3'),
    'IC_SKYWORKS_SE2431L-R': ('PKG_QFN-24-3X4', 'PKG_QFN-24-3X4'),
    'IC_ESPRESSIF_ESP32-WROOM-32E-N4': ('PKG_ESP32-WROOM-32E', 'PKG_ESP32-WROOM-32E'),
    'IC_FUMAN_FM7021DB': ('PKG_SOT-23-6', 'PKG_SOT-23-6_FM7021DB'),
    'IC_TECHPUBLIC_8205A': ('PKG_TSSOP-8', 'PKG_TSSOP-8_8205A'),
    'IC_ESPRESSIF_ESP8285H16': ('PKG_QFN-32-5X5', 'PKG_QFN-32-5X5_ESP8285'),
}

# ======================= Đợt 2 (2026-12-01): sheet [03] =======================
def lpad(num, arm, leg, paste=True):
    """Pad chữ L (VQFN-HR): arm/leg = (x0, y0, x1, y1); anchor = arm, leg là phần thêm."""
    x0, y0, x1, y1 = arm
    p = pad(num, round((x0 + x1) / 2, 4), round((y0 + y1) / 2, 4), round(x1 - x0, 4), round(y1 - y0, 4), paste=paste)
    p['extra'] = [leg]
    return p

# 11 --------------------------------------------------------------- BQ25792RQMR
P = []
P.append(lpad(1, (-2.2, 1.5, -1.25, 1.7), (-1.45, 1.5, -1.25, 2.2)))
P += [pad(2 + i, -1.9, 1.2 - 0.4 * i, 0.6, 0.2) for i in range(7)]               # 2..8 trái, trên -> dưới
P.append(lpad(9, (-2.2, -1.7, -1.3, -1.5), (-1.5, -2.2, -1.3, -1.5)))
P += [pad(10 + i, -1.0 + 0.4 * i, -1.9, 0.2, 0.6) for i in range(6)]             # 10..15 dưới, trái -> phải
P.append(lpad(16, (1.3, -1.7, 2.2, -1.5), (1.3, -2.2, 1.5, -1.5)))
for i, ln in enumerate([0.7, 0.65, 0.675, 0.6, 0.6, 0.6, 0.6]):                  # 17..23 phải, dưới -> trên
    P.append(pad(17 + i, round(2.2 - ln / 2, 4), -1.2 + 0.4 * i, ln, 0.2))
P.append(lpad(24, (1.25, 1.5, 2.2, 1.7), (1.25, 1.5, 1.45, 2.2)))
for i in range(5):                                                                # 25..29 trên, phải -> trái
    y0 = 1.25 if i == 4 else 1.2
    P.append(pad(25 + i, round(0.9 - 0.45 * i, 4), round((y0 + 2.2) / 2, 4), 0.2, round(2.2 - y0, 4)))
FPS.append(dict(
    name='PKG_VQFN-29-4X4', part='BQ25792RQMR', mfr='Texas Instruments',
    descr='VQFN-HR-29 (RQM0029A) 4x4mm, pitch 0.4mm, 4 pad góc chữ L',
    source='BQ25792 ZHCSMD3C (Rev C): RQM0029A package outline (p142), example board layout (p143), stencil 1:1 (p144)',
    pads=P, body=(4.0, 4.0), height=1.0, dfa='mlf', paste=[], derived=False,
    note='Pad 17/18/19 dài 0.70/0.65/0.675 (nhãn 0.68, tâm 1.8625) theo hình hãng; không có EP'))

# 12 --------------------------------------------------------------- TPS259470ARPWR
P = []
P.append(lpad(1, (-1.2, 0.55, -0.6, 0.85), (-0.85, 0.85, -0.6, 1.2), paste=False))
P.append(pad(2, -0.9, 0.225, 0.6, 0.25))
P.append(pad(3, -0.9, -0.225, 0.6, 0.25))
P.append(lpad(4, (-1.2, -0.85, -0.6, -0.55), (-0.85, -1.2, -0.6, -0.85), paste=False))
P.append(pad(5, -0.25, 0, 0.3, 2.4, paste=False))
P.append(pad(6, 0.25, 0, 0.3, 2.4, paste=False))
P.append(lpad(7, (0.6, -0.85, 1.2, -0.55), (0.6, -1.2, 0.85, -0.85), paste=False))
P.append(pad(8, 0.9, -0.225, 0.6, 0.25))
P.append(pad(9, 0.9, 0.225, 0.6, 0.25))
P.append(lpad(10, (0.6, 0.55, 1.2, 0.85), (0.6, 0.85, 0.85, 1.2), paste=False))
ST = []
for sx in (-1, 1):
    for sy in (-1, 1):
        ST.append((sx * 0.9, sy * 0.6875, 0.6, 0.275))          # tay ngang góc
        ST.append((sx * 0.7125, sy * 0.9925, 0.225, 0.335))     # chân dọc góc (0.825..1.16)
        ST.append((sx * 0.25, sy * 0.63, 0.28, 1.06))           # pad 5/6 chia 2 ô
FPS.append(dict(
    name='PKG_VQFN-10-2X2_TPS25947', part='TPS259470ARPWR', mfr='Texas Instruments',
    descr='VQFN-HR-10 (RPW0010A) 2x2mm, IN/OUT pad dài, 4 pad góc chữ L',
    source='TPS25947 SLVSFC9C: RPW0010A outline (p72), example board layout (p73), stencil (p74)',
    pads=P, body=(2.0, 2.0), height=1.0, dfa='mlf', paste=ST, derived=False,
    note='Stencil theo TI: pad góc ~93%, pad 5/6 82% (2 ô 0.28x1.06)'))

# 13 --------------------------------------------------------------- TVS2200DRVR
P = dual(3, 0.65, 0.975, 0.45, 0.3) + [pad(7, 0, 0, 1.0, 1.6, paste=False)]
FPS.append(dict(
    name='PKG_WSON-6-2X2_TVS2200', part='TVS2200DRVR', mfr='Texas Instruments',
    descr='WSON-6 (DRV0006A) 2x2mm + EP 1.0x1.6, pitch 0.65mm; 1-3 GND, 4-6 IN, 7 GND',
    source='TVS2200 SLVSED5C: DRV0006A outline (p18), example board layout (p19), stencil (p20)',
    pads=P, body=(2.0, 2.0), height=0.8, dfa='mlf',
    paste=[(0, 0.45, 1.0, 0.7), (0, -0.45, 1.0, 0.7)], derived=False,
    note='Stencil EP 2 ô 1.0x0.7 (88%); via EP tùy chọn, để layout tự đặt'))

# 14 --------------------------------------------------------------- TVS1800DRVR (thay TVS2200, 2026-12-01)
# TVS1800 SLVSED4A dùng cùng bản vẽ DRV0006A 4222173/D như TVS2200 -> hình học giống hệt
P = dual(3, 0.65, 0.975, 0.45, 0.3) + [pad(7, 0, 0, 1.0, 1.6, paste=False)]
FPS.append(dict(
    name='PKG_WSON-6-2X2_TVS1800', part='TVS1800DRVR', mfr='Texas Instruments',
    descr='WSON-6 (DRV0006A) 2x2mm + EP 1.0x1.6, pitch 0.65mm; 1-3 GND, 4-6 IN, 7 GND',
    source='TVS1800 SLVSED4A: DRV0006A 4222173/D (outline, example board layout, stencil) - cung ban ve voi TVS2200',
    pads=P, body=(2.0, 2.0), height=0.8, dfa='mlf',
    paste=[(0, 0.45, 1.0, 0.7), (0, -0.45, 1.0, 0.7)], derived=False,
    note='Stencil EP 2 o 1.0x0.7 (88%); via EP tuy chon'))

# ======================= Đợt 4 (2026-12-10): DS-Controller rev5 =======================
# 15 --------------------------------------------------------------- FIDUCIAL 1 mm
FPS.append(dict(
    name='PKG_FIDUCIAL_1MM', part='FIDUCIAL', mfr='N/A',
    descr='Fiducial: dong tron 1.0mm, mo mask 2.0mm, khong paste',
    source='Khong co datasheet: theo thuc hanh SMT chung (IPC-7351 / huong dan JLC: dong 1mm, vung trong 2mm)',
    pads=[pad(1, 0, 0, 1.0, 1.0, paste=False, shape='circle', mm=0.5)], body=(2.0, 2.0), height=0.035, dfa='tbd',
    paste=[], derived=True, no_silk=True,
    note='De xuat: dat 3 fiducial khong doi xung o 3 goc board'))

# 16 --------------------------------------------------------------- TEST POINT pad SMD tron 1.0 mm
FPS.append(dict(
    name='PKG_TP_SMD_1MM', part='TEST_POINT', mfr='N/A',
    descr='Test point: pad SMD tron 1.0mm, mask +0.05, khong paste',
    source='Khong co datasheet: pad do bang que / pogo, chon 1.0mm (user chot 2026-12-10)',
    pads=[pad(1, 0, 0, 1.0, 1.0, paste=False, shape='circle')], body=(1.0, 1.0), height=0.035, dfa='tbd',
    paste=[], derived=True, no_silk=True,
    note='Khong paste de pad phang cho que do; muon co diem han thi bat paste'))

# 17 --------------------------------------------------------------- Header 1x7 2.54 mm thang (OLED)
P = [pad(i + 1, 0, round(7.62 - 2.54 * i, 4), 1.7, 1.7, paste=False, shape='rect' if i == 0 else 'circle', drill=1.0)
     for i in range(7)]
FPS.append(dict(
    name='PKG_HDR_1X7_P2.54_V', part='HEADER_1X7_2.54_FEMALE', mfr='Generic',
    descr='Header cai 1x7 buoc 2.54mm thang, THT; chan 1 vuong',
    source='Chuan header 2.54mm (chan vuong 0.64mm): lo 1.0mm, pad 1.7mm; than danh dinh 2.54 x 17.78',
    pads=P, body=(2.54, 17.78), height=8.5, dfa='conn-th',
    paste=[], derived=True,
    note='Generic (chua chot ma header/module OLED): kiem lai khi chon ma cu the'))

# 18 --------------------------------------------------------------- Alps SKRHAAE010 (cong tac 5 huong)
# Land Dimensions (p3, nhin tu mat lap): pad tin hieu: mep ngoai 8.5, mep trong 5.8 -> dai 1.35, tam x = +-3.575;
# cao 1.0 (giua), 3 pad: tong 3.85, khe trong 1.85 -> pitch 1.425. Pad giu 2.0 x 1.8 (9.9 / 6.3) tai y = +-4.05.
# Thu tu chan theo Dimensions (p2, mat tren): 1/2/3 ben trai tu tren xuong, 4/5/6 ben phai tu tren xuong.
P = [pad(n, x, y, 1.35, 1.0) for (n, x, y) in
     [(1, -3.575, 1.425), (2, -3.575, 0), (3, -3.575, -1.425), (4, 3.575, 1.425), (5, 3.575, 0), (6, 3.575, -1.425)]]
P += [pad('MP', 0, 4.05, 2.0, 1.8), pad('MP', 0, -4.05, 2.0, 1.8)]
FPS.append(dict(
    name='SW_SKRHAAE010', part='SKRHAAE010', mfr='Alps Alpine',
    descr='Cong tac 5 huong SKRH 7.5x7.5mm SMD, 6 chan + 2 pad giu (MP)',
    source='Alps SKRHAAE010: Dimensions (p2), Land Dimensions (p3, viewed from mounting face)',
    pads=P, body=(7.5, 7.5), height=5.0, dfa='conn-sm', paste=[], derived=False,
    note='Pad giu 2 cai cung ten MP (khong noi dien); Allegro can doi ten neu xuat sang'))

# ======================= Đợt 5 (2026-12-11): lay tu thu vien KiCad 10 chinh thuc =======================
# Thu vien KiCad sinh footprint theo ban ve hang (link datasheet trong descr). Goc doi ve tam than (F.Fab).
# Chieu cao: ghi chu 'CAN KIEM' khi chua doi chieu datasheet.
from kicadlib2defs import conv as _kc
_K = '/mnt/user-data/uploads/footprints/'
FPS += [
    _kc(_K + 'Connector_JST.pretty/JST_SH_SM03B-SRSS-TB_1x03-1MP_P1.00mm_Horizontal.kicad_mod',
        'PKG_CONN_JST_SM03B-SRSS-TB', 'SM03B-SRSS-TB', 'JST', 'JST SH 1.0mm 3P SMD cam ngang + 2 MP',
        2.95, 'conn-sm', 'Height CAN KIEM eSH.pdf; MP -> 4 (trai), 5 (phai) theo symbol', mp=('4', '5')),
    _kc(_K + 'Connector_JST.pretty/JST_GH_SM09B-GHS-TB_1x09-1MP_P1.25mm_Horizontal.kicad_mod',
        'PKG_CONN_JST_SM09B-GHS-TB', 'SM09B-GHS-TB', 'JST', 'JST GH 1.25mm 9P SMD cam ngang + 2 MP',
        4.25, 'conn-sm', 'Height CAN KIEM eGH.pdf; MP -> 10 (trai), 11 (phai) theo symbol', mp=('10', '11')),
    _kc(_K + 'Connector_JST.pretty/JST_XH_S2B-XH-A_1x02_P2.50mm_Horizontal.kicad_mod',
        'PKG_CONN_JST_S2B-XH-A', 'S2B-XH-A', 'JST', 'JST XH 2.5mm 2P THT cam ngang (loa)',
        7.0, 'conn-th', 'Hang thegioiic la XH2.54 OEM: kiem chan/khoang cach tren mau that; Height CAN KIEM eXH.pdf'),
    _kc(_K + 'LED_SMD.pretty/LED_WS2812B-2020_PLCC4_2.0x2.0mm.kicad_mod',
        'PKG_LED_WS2812B-2020', 'WS2812B-2020', 'Worldsemi', 'LED RGB dia chi 2.0x2.0mm, 4 pad',
        0.84, 'chip-0805', 'Height CAN KIEM datasheet V1.2'),
    _kc(_K + 'Crystal.pretty/Crystal_SMD_5032-2Pin_5.0x3.2mm.kicad_mod',
        'PKG_XTAL_5032-2', 'ECS-80-12-30Q-DS-TR', 'ECS', 'Thach anh 5.0x3.2mm 2 pad',
        0.8, 'sm-can', 'Land generic 5032-2 (HKC) cua KiCad: CAN DOI CHIEU ban ve ECX-53Q'),
    _kc(_K + 'Inductor_SMD.pretty/L_Sunlord_MWSA0503S.kicad_mod',
        'PKG_IND_MWSA0503S', 'MWSA0503S-4R7MT', 'Sunlord', 'Cuon cam molded 5.4x5.2x2.8mm',
        2.8, 'chip-ge-1210', ''),
    _kc(_K + 'Inductor_SMD.pretty/L_0805_2012Metric.kicad_mod',
        'IND_0805', 'MLZ2012M150W', 'TDK', 'Cuon cam 0805 (2012), land IPC-7351 nominal',
        1.25, 'chip-0805', 'Land IPC generic, chua doi chieu TDK MLZ2012'),
    _kc(_K + 'Battery.pretty/BatteryHolder_Keystone_3000_1x12mm.kicad_mod',
        'PKG_BATT_KEYSTONE_3000', '3000', 'Keystone', 'De pin cuc 12mm SMT: 2 tab (+) va pad tron (-) 10.2mm',
        3.17, 'sm-can', 'Pad (-) la dong duoi pin: khong dat via/duong khac trong vung nay'),
    _kc(_K + 'Rotary_Encoder.pretty/RotaryEncoder_Alps_EC11E-Switch_Vertical_H20mm.kicad_mod',
        'SW_EC11E15244G1', 'EC11E15244G1', 'Alps Alpine', 'Encoder EC11 co nut nhan, truc dung 20mm, THT',
        20.0, 'conn-th', 'MP = 2 chan giu (lo khe)'),
    _kc(_K + 'Connector.pretty/Tag-Connect_TC2030-IDC-NL_2x03_P1.27mm_Vertical.kicad_mod',
        'PKG_TC2030-IDC-NL', 'TC2030-IDC-NL', 'Tag-Connect', 'Pad cap Tag-Connect TC2030 No-Legs: 6 pad 0.787 + 3 lo NPTH 0.991',
        0.035, 'tbd', 'Khong lap linh kien; giu vung trong quanh pad theo ban ve Tag-Connect'),
]

# ======================= Đợt 6 (2026-12-11) =======================
FPS.append(dict(
    name='PKG_SW_TACT_6X6_SMD', part='KH-6X6X5H-STM', mfr='Kinghelm',
    descr='Nut nhan 6x6mm cao 5mm SMD 4 chan; A-B noi nhau = pin 1-2, C-D noi nhau = pin 3-4',
    source='Kinghelm KH-6X6X5H-STM (RS6647WA-LF): Recommended P.C.B layout 10.0/8.0 x 5.5/3.5 -> pad 1.0x1.0 tai (+-4.5, +-2.25); than 6x6',
    pads=[pad('1', -4.5, 2.25, 1.0, 1.0), pad('2', 4.5, 2.25, 1.0, 1.0),
          pad('3', -4.5, -2.25, 1.0, 1.0), pad('4', 4.5, -2.25, 1.0, 1.0)],
    body=(6.0, 6.0), height=5.0, dfa='conn-sm', paste=[], derived=False,
    note='Pin A,B,C,D cua ban ve -> 1,2,3,4 theo symbol SW_KINGHELM_KH-6X6X5H-SMT-FS-D (1-2 / 3-4 noi trong)'))
FPS.append(_kc(_K + 'Connector_JST.pretty/JST_XH_S3B-XH-SM4-TB_1x03-1MP_P2.50mm_Horizontal.kicad_mod',
    'PKG_CONN_JST_S3B-XH-SM4-TB', 'S3B-XH-SM4-TB', 'JST', 'JST XH 2.5mm 3P SMD cam ngang + 2 MP (pin 2S: BAT+/MID/BAT-)',
    9.9, 'conn-sm', 'Height CAN KIEM eXH.pdf'))

# ======================= Đợt 7 (2026-12-11): dau motor rung =======================
FPS.append(_kc(_K + 'Connector_JST.pretty/JST_SH_SM02B-SRSS-TB_1x02-1MP_P1.00mm_Horizontal.kicad_mod',
    'PKG_CONN_JST_SM02B-SRSS-TB', 'SM02B-SRSS-TB', 'JST', 'JST SH 1.0mm 2P SMD cam ngang + 2 MP (motor rung)',
    2.95, 'conn-sm', 'Height CAN KIEM eSH.pdf; MP khong noi mang'))
