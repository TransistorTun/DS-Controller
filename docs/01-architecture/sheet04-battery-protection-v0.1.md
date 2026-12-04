# Sheet [04] BATTERY PROTECTION — thiết kế v0.1 (2026-12-03), bản KiCad

Phạm vi: pack 2S1P 18650 (2 đế Keystone 1048), bảo vệ chính FM7021DB + MOSFET kép 8205A (đặt ở cực âm), bảo vệ quá áp thứ cấp + cân bằng cell BQ29209, NTC cho BQ25792 (CHG_TS) và cho MCU (NTC_ADC), chia áp VBAT_ADC.

Linh kiện chính theo quyết định trước (library-gap v0.1: FM7021DB + 8205A; component-selection v0.4: BQ29209 là OVP thứ cấp). Datasheet: `hardware\library\datasheet\IC_FUMAN_FM7021DB.pdf`, `IC_TECHPUBLIC_8205A.pdf` (bản scan), `IC_TI_BQ29209DRBR.pdf` (SLUSC62D).

## 1. Tên net
- **BAT** = cực + pack = cực + cell trên (P+ = B+), nối BQ25792 BAT ở sheet [03].
- **BAT_MID** = điểm giữa 2 cell. **BAT_N** = cực − cell dưới (B−), là đất của FM7021 và BQ29209.
- **GND** = P− (sau 2 FET) = đất hệ thống. Bảo vệ đặt phía âm nên khi FET ngắt, GND hệ thống tách khỏi B−.

## 2. Linh kiện và tính toán
| Ký hiệu | Linh kiện | Giá trị / nối | Tính toán, căn cứ |
|---|---|---|---|
| BT401, BT402 | Keystone 1048 (đế 18650) | BT401: BAT_N → BAT_MID; BT402: BAT_MID → BAT | footprint `BATT_KEYSTONE_1048` **chưa có** trong PcbLib |
| U401 | FM7021DB (SOT-23-6) | VDD ← R401 330R ← BAT; VC ← R402 330R ← BAT_MID; VSS = BAT_N; CS ← R403 2k ← GND; OD → G1, OC → G2 | Quá áp 4.28 V ±25 mV (trễ 1.0 s), nhả 4.08 V; quá xả 2.25 V ±80 mV (110 ms), nhả 2.95 V; quá dòng xả V_DIP 0.20 V ±30 mV (10 ms); quá dòng nạp −0.17 V (7 ms); ngắn mạch 1.0 V ±0.4 V (250 µs). Giá trị R/C theo mạch mẫu của hãng (R1/R2 100–470 Ω, R3 1–4 kΩ, C ≥ 0.01 µF) |
| C401, C402 | 100 nF 50 V X7R 0402 | VDD–BAT_N, VC–BAT_N | ổn định VDD/VC |
| U403 | 8205A (TSSOP-8, 2 NMOS drain chung) | M1 (G1/S1): xả, S1 = BAT_N; M2 (G2/S2): nạp, S2 = GND; D1 = D2 chỉ nối với nhau | VDS 20 V, VGS ±12 V (gate lên tối đa VDD 8.6 V: đạt), Rds(on) 19 mΩ typ / 25 mΩ max @4.5 V, 6 A DC, 25 A xung |
| — | Ngưỡng dòng | I_xả = V_DIP / (2·Rds) | typ 0.20/0.038 ≈ **5.3 A**; tệ nhất 0.17/0.050 ≈ **3.4 A**. Ngắn mạch ≈ 1.0/0.038 ≈ 26 A (16–37 A), cắt sau 250 µs. Tải hệ thống < 1.5 A nên không cắt nhầm |
| — | Tổn hao FET | I²·2Rds | 1 A → ~40 mV, ~40 mW; 2 A → ~150 mW |
| U402 | BQ29209DRBR (VSON-8 + PAD) | VC2 ← R404 270R ← BAT; VC1 ← R405 270R ← BAT_MID; C403 100 nF VC2–VC1; C404 100 nF VC1–BAT_N; VDD ← R407 100R ← BAT, C405 100 nF; VC1_CB ← R406 470R ← BAT_MID; CD → C406 330 nF; GND + PAD = BAT_N | OVP 4.30 V ±10 mV, trễ hồi 300 mV. Trễ t = C_CD × 9 s/µF = **3.0 s** (1.8–4.5 s) — dự phòng sau FM7021 (4.28 V, 1 s). Mạch mẫu TI dùng 260/440 Ω; ở đây lấy 270/470 Ω (E24, có trong DB) |
| — | Cân bằng cell | I_CB1 = V/(R406 + 300 Ω), I_CB2 = V/(R406 + 235 Ω + R407) | @3.8 V: ~4.9 mA / ~4.7 mA. Bắt đầu khi lệch > 30 mV, dừng khi lệch ~0 mV |
| R410, R411 | 1k / 100k | CB_EN ← R410 ← CELL_BAL_DIS (MCU); R411 kéo CB_EN xuống BAT_N | CB_EN tích cực mức thấp → **mặc định bật cân bằng** (cả khi MCU tắt, đang sạc). MCU kéo cao (3.3 V > 2.2 V) để tắt khi VBAT < 6 V (TI khuyên) |
| R408, R409 | 100k / 47k | OUT → BAT_OVP → GND | OUT lên ≤ 9.5 V → BAT_OVP ≤ 3.04 V; tại VDD 8.6 V ≈ 2.75 V > V_IH 2.31 V. Dòng ≤ 65 µA khi báo lỗi |
| R412, R413, C407 | 1M / 499k 1%, 100 nF | BAT → VBAT_ADC → GND | tỉ số 0.333: 8.4 V → 2.80 V, 8.6 V → 2.86 V; dòng nghỉ 5.6 µA; C407 giữ mẫu ADC (nguồn 333 kΩ), τ 33 ms. Đo chính xác vẫn dùng ADC của BQ25792 qua I2C |
| R414, RT402, C408 | 10k 1% + NTC 10k + 100 nF | BOARD_3V3 → NTC_ADC → GND | 25 °C → 1.65 V; chỉ đo khi MCU bật |
| RT401 | NTC 10k (NCP18XH103F03RB) | CHG_TS → GND | song song R314 30.1k ở sheet [03]; cửa sổ sạc 1–60 °C (tính ở sheet [03]); B 3380 so với 3435 lệch < 1 °C |

Symbol mới: `NTC_MURATA_NCP18XH103F03RB` (Murata NCP18XH103F03RB, 10 kΩ ±1 %, B25/50 3380 K ±1 %, 0603; designator RT, footprint `RES_0603`). File `AltiumLib\SchLib\NTC_MURATA_NCP18XH103F03RB.SchLib`, đã đồng bộ sang `TUNA_Altium.kicad_sym` (121 symbol).

Dòng nghỉ từ pin: FM7021 ~4 µA + BQ29209 ~3 µA + VBAT_ADC 5.6 µA ≈ 13 µA (chưa kể BQ25792).

## 3. Port ra khỏi sheet
Global label: CHG_TS, VBAT_ADC, NTC_ADC, CELL_BAL_DIS, BAT_OVP. Power port: BAT, BOARD_3V3, GND. Net nội bộ: BAT_MID, BAT_N, FM_*, BQ_*, DSG_G, CHG_G.

Gán chân MCU (đề xuất, cập nhật mcu-pin-map): VBAT_ADC = PC0, NTC_ADC = PC2 (đã có trong pin map); **BAT_OVP → PB13** (vào, mức cao = quá áp); **CELL_BAL_DIS → PE15** (ra, mức cao = tắt cân bằng). Hai chân này lấy từ nhóm chân trống.

## 4. Việc firmware
1. Tắt máy khi cell thấp nhất < 3.0 V (đọc BQ25792 VBAT hoặc VBAT_ADC/2 xấp xỉ) — FM7021DB chỉ cắt ở 2.25 V/cell, thấp hơn mức nên dùng cho 18650.
2. CELL_BAL_DIS = 1 khi VBAT < 6.0 V; = 0 (cân bằng) khi sạc / pin đầy.
3. BAT_OVP = 1 → tắt sạc (CHG_CE = 1), báo lỗi pin.

## 5. Còn mở
- Footprint Keystone 1048: cần datasheet (bản vẽ chân) để làm.
- Có thể đổi FM7021DB → **FM7021NB** (quá xả 2.80 V, cùng sơ đồ chân và chân) nếu muốn mạch cứng tự bảo vệ ở mức an toàn hơn cho 18650; hiện giữ DB theo quyết định trước.
- Cầu chì dự phòng trên BAT (ví dụ 1206 / 1812, lib có FUSE_1206/1812): chưa thêm, cân nhắc khi chốt dòng tối đa của hệ thống.
- Symbol `IC_ESD_TPD4E05U06DQAR`, `IC_TECHPUBLIC_8205A`… vẫn là kiểu cũ; không ảnh hưởng chuyển Altium.

## 6. Bản nguồn KiCad
- `Database/KiCad_TUNA_Altium/Projects/DS-Controller/[04] - BATTERY PROTECTION.kicad_sch` (A3, sub-sheet thứ 2 của root), sinh bằng `_gen/s04_gen.py` dùng thư viện chung `tools/k2a_gen.py` (đặt linh kiện theo lưới, cột "pi" R–nút–C, tự tách dây + junction, kiểm kết nối với kế hoạch).
- Kiểm: kết nối hình học 23/23 net; ERC 0 lỗi (cảnh báo: thư viện footprint TUNA_Altium chưa khai báo trong KiCad, CHG_TS chỉ 1 chân trong sheet vì đầu kia ở sheet [03]); netlist KiCad = kế hoạch 23/23; netlist SchDoc = KiCad 23/23, không lệch tên. Netlist toàn project: CHG_TS = R313, R314, RT401, U302.
- SchDoc: `altium_out/[04] - BATTERY PROTECTION.SchDoc` — 29 linh kiện, 22 R/C nối DbLib, xếp chữ không còn chỗ chạm; đã mở thử trong Altium 24.
- Converter cập nhật (áp dụng cả sheet [03], đã sinh lại và kiểm 44/44): độ dài port Altium đo theo font thật (bản cũ ước 6 đơn vị/ký tự làm port dài, đầu port chạm dây net khác); bỏ đoạn dây cụt chỉ dẫn tới PWR_FLAG.
