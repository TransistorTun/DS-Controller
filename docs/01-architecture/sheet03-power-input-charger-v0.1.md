# Sheet [03] POWER INPUT CHARGER — thiết kế v0.1 (2026-11-30)

Phạm vi: cổng USB-C → STUSB4500 (PD sink) → TVS → eFuse → BQ25792 (sạc 2S buck-boost) → ra SYS và BAT. Mạch bảo vệ pin, đế pin và NTC nằm ở sheet [04]. ESD D+/D− (USBLC6) nằm ở sheet [10].
Quyết định đã chốt (2026-11-30): eFuse **TPS25947** (TPS259470A, OVLO chỉnh được), D+/D− nối cả BQ25792, NTC SMD sát đế pin. Tần số chốt tạm 1.5 MHz + 1 µH (đổi được, xem mục 4).

## 1. Phát hiện từ datasheet (ảnh hưởng thiết kế)
- STUSB4500: NVM xuất xưởng xin PDO2 15 V/1.5 A, **PDO3 20 V/1.0 A (ưu tiên cao nhất)** (DS12499 Table 18). Phải ghi NVM một lần: PDO1 5 V/2 A, PDO2 9 V/2 A, SNK_PDO_NUMB = 2.
- STUSB4500: khi cả VDD lẫn VSYS mất nguồn, chip kéo SCL/SDA xuống (DS12499 mục 2.2.4) → **VSYS nối 3V3**, nếu không bus I2C chung với BQ25792 bị treo khi chạy pin.
- BQ25792 (SLUSDG1D): PROG 2S → mặc định ICHG 2 A, VSYSMIN 7 V, VREG 8.4 V; watchdog hết giờ cũng trả về các giá trị này (Table 8-2). Khi MCU không quản lý, pin nhận tới 2 A.
- BQ25792: OVP ngõ vào mặc định 26 V (VAC_OVP 18/12/7 V qua thanh ghi). ILIM_HIZ: V = 1 V + 0.8 Ω × IINDPM; dưới 0.75 V là HiZ.
- PD: PDO2 9 V/2 A chỉ khớp nguồn cấp ≥ 2 A ở 9 V; nguồn yếu hơn (vd 9 V/1.67 A) sẽ về 5 V.

## 2. Linh kiện và giá trị
| Ký hiệu | Linh kiện | Giá trị / nối | Căn cứ |
|---|---|---|---|
| J | USB-C 16 chân TYPE-C-31-M-12 | CC1/CC2 → STUSB4500; D+ (A6,B6), D− (A7,B7) → BQ25792 D+/D− và port USB_DP/USB_DN; shield → GND (trực tiếp hay 1 MΩ‖4.7 nF: quyết khi layout) | |
| TVS VBUS | **TVS2200** (22 V standoff, kẹp ≤ 28.4 V @40 A) | VBUS_CONN → GND | Chịu được 20 V nếu NVM chưa ghi; SMAJ15A sẽ dẫn ở 16.7 V |
| C | 1 µF 50 V X7R | VBUS_CONN | USB-C cho phép ≤ 10 µF trước công tắc |
| U eFuse | TPS259470A (RPW, auto-retry) | IN = VBUS_CONN, OUT = VBUS_CHG | |
| R OVLO | 470 k / 56 k | trip lên 11.1–11.5 V, xuống ~10.2 V | V_OV(R) 1.20 V |
| R UVLO (EN) | 100 k / 47 k | bật ~3.75 V, tắt ~3.4 V | V_UVLO(R) 1.20 V |
| R ILM | 1.33 kΩ 1% | I_LIM ≈ 2.51 A ±10% | R = 3334/I_LIM |
| C dVdt | 220 pF | ~9 V/ms → dòng nạp tụ ~0.45 A với ~50 µF | C(pF) = 2000/SR |
| C ITIMER | 2.2 nF | chặn ~1.85 ms | ΔV 1.51 V / 1.8 µA |
| FLT# | 10 k kéo lên 3V3 → MCU (EFUSE_FLT#) | | |
| U PD | STUSB4500QTR | VDD ← VBUS_CONN (1 µF), VSYS ← 3V3, VREG_2V7 1 µF, VREG_1V2 1 µF, CC1DB=CC1, CC2DB=CC2 | DS12499 Fig.10 |
| | | VBUS_VS_DISCH ← VBUS_CONN qua 1 kΩ; DISCH ← VBUS_CHG qua 1 kΩ | dòng xả ≤ 50 mA |
| | | ADDR0/ADDR1 → GND (0x28); RESET → MCU + 10 k xuống; ALERT# → MCU (10 k lên 3V3); ATTACH, POWER_OK2/3, GPIO, A_B_SIDE: để trống/TP | |
| U CHG | BQ25792RQMR | VBUS, VAC1, VAC2 ← VBUS_CHG; ACDRV1/2 → GND | không ACFET |
| | PROG | 6.04 kΩ 1% → 2S, 1.5 MHz | Table 8-1 |
| | ILIM_HIZ | REGN–100 k–ILIM–100 k–GND → IINDPM 1.62–2.0 A theo REGN | |
| | TS | REGN–5.23 k–TS, TS–30.1 k–GND, NTC 10 k (sheet [04]) → ngưỡng ~1 °C / ~60 °C | RT1 5.24 k, RT2 30.31 k của TI |
| | Tụ | VBUS 2×10 µF 25 V + 0.1 µF; PMID 3×10 µF 25 V + 0.1 µF; SYS 5×10 µF 25 V + 0.1 µF; BAT 2×10 µF 25 V; REGN 4.7 µF 10 V; BTST1, BTST2 47 nF 25 V | pin table |
| | L | 1 µH, Isat ≥ 4.5 A, Irms ≥ 3 A, DCR thấp; chọn họ có cả 2.2 µH cùng footprint | đỉnh tính ~2.9 A |
| | BATP | 100 Ω → BAT (cực + pack) | pin table |
| | SDRV | 1 nF 50 V 0402 → GND | không dùng ship FET |
| | QON | TP + 0 Ω DNP sang PWR_BTN# | thoát ship mode |
| | CE | → MCU (CHG_CE) + 100 k xuống GND | vẫn sạc khi MCU tắt |
| | STAT | REGN–2.2 k–LED đỏ–STAT | đèn báo sạc |
| | INT | → MCU (CHG_INT#), 10 k lên 3V3 | |
| | SCL/SDA | bus I2C chung với STUSB4500, 10 k lên 3V3 | |

Port ra khỏi sheet: USB_DP, USB_DN, SYS, BAT, TS, I2C_SCL, I2C_SDA, CHG_INT#, CHG_CE, PD_ALERT#, PD_RESET, EFUSE_FLT#, PWR_BTN#, 3V3, GND.

## 3. Việc firmware / sản xuất
1. Ghi NVM STUSB4500 (PDO 5 V/2 A, 9 V/2 A) trước lần cắm sạc PD đầu tiên.
2. Khi MCU chạy: đọc hợp đồng PD từ STUSB4500, đặt IINDPM; đặt ICHG theo cell; tắt hoặc giữ watchdog BQ25792; đặt VAC_OVP = 12 V.
3. Kiểm tra trên mẫu: dòng sạc thực ở 5 V và 9 V, nhiệt cuộn cảm, OVLO cắt đúng ~11 V.

## 4. Còn mở
- Cần datasheet PDF TPS25947 (SLVSFC9) và TVS2200 (SLVSED5) trong `hardware\library\datasheet` để làm footprint chính xác.
- Tần số 750 kHz: đổi PROG thành 8.2 kΩ + cuộn 2.2 µH.
- Cell 18650 cụ thể (dòng sạc tối đa ≥ 2 A?) chưa chốt.
- ESD cho CC1/CC2 (ST dùng ESDA25W): đề xuất thêm, chưa có trong thư viện.
