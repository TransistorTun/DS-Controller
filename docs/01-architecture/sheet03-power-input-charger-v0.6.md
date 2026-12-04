# Sheet [03] POWER INPUT CHARGER — thiết kế v0.6 (2026-12-03), bản KiCad hoàn thiện

Phạm vi: cổng USB-C (chỉ 5 V) → TVS → eFuse → BQ25792 (sạc 2S, chạy chế độ boost từ 5 V) → ra SYS và BAT. Mạch bảo vệ pin, đế pin và NTC nằm ở sheet [04]. ESD cổng USB-C (D+/D−/CC1/CC2) nay nằm ngay ở sheet này (U303), sát J301.

**Thay đổi v0.6 (2026-12-03, hoàn thiện sheet):**
- Thêm **C324/C325 10 nF 50 V X7R** ở chân ADC CC1_ADC/CC2_ADC (sau điện trở 100 k). Lý do: STM32F4 chỉ cho trở nguồn ADC ≤ 50 kΩ (R_AIN), ở đây là 100 kΩ; tụ 10 nF giữ điện tích cho tụ mẫu ~4 pF (sai số chia điện tích < 0.05 %), τ = 100 k × 10 nF = 1 ms — đủ nhanh cho mức CC tĩnh.
- **Đề xuất:** thêm **U303 TPD4E05U06DQAR** (4 kênh ESD 0.5 pF, 5.5 V, symbol + footprint đã có trong lib) cho D+, D−, CC1, CC2, đặt sát J301. Nếu chốt thì **bỏ USBLC6 dự kiến ở sheet [10]** (ESD phải nằm sát cổng, mà cổng ở sheet này). Nếu không muốn, xóa U303 là xong, không ảnh hưởng mạch khác.
- Shield USB-C: **nối thẳng GND** (máy cầm tay chạy pin, không có đất vỏ). Phương án 1 MΩ‖4.7 nF chỉ cần khi có vỏ kim loại nối đất.
- C301 ghi đúng là **1 µF 50 V X5R 0603** (DB không có 0603 1 µF 50 V X7R; X5R 50 V giữ dung lượng tốt hơn ở 5 V).
- D302 LED đỏ nay dùng đúng footprint `LED_0603_RED` (symbol `LED_0603_RED` trong SchLib đang trỏ nhầm `LED_0603_BLUE`; sheet ghi đè bằng field Footprint).
- Vẽ lại toàn bộ sheet theo khối (USB-C/ESD/CC → eFuse → BQ25792), nối dây trong khối, thêm ghi chú tính toán và khung tên trên sheet.

**Thay đổi v0.5 (2026-12-02, tính lại quanh BQ25792):** ILIM_HIZ đổi 100k/100k → **10k/10k** (dòng rò chân ±1.5 µA qua 50 kΩ gây sai ±94 mA, qua 5 kΩ chỉ ±9 mA). Ghi rõ điện áp/kích thước tụ, thông số cuộn cảm, cách nối QON. Chi tiết ở mục 6.

**Thay đổi v0.4 (2026-12-01, tính lại quanh TPS259470A):** thay 2 cầu phân áp riêng (OVLO 470k/115k, UVLO 100k/47k) bằng **1 chuỗi 3 điện trở 470k–61.9k–120k** như mạch mẫu của TI. Lý do: với cầu UVLO cũ, chân EN/UVLO lên 6.4 V khi VIN = 20 V và 7.9 V ở mức kẹp TVS, vượt giới hạn 6.5 V. UVLO nâng lên ~4.3 V, OVLO lên ~6.5 V để ngưỡng tắt dưới của OVLO luôn > 5.5 V. C_dVdt đổi 220 pF → 1 nF (inrush ~0.1 A). Thêm C_EN 1 nF (đề xuất), AUXOFF để trống + TP.

**Thay đổi v0.3 (2026-12-01 tối):** TVS2200 hết hàng → chốt **TVS1800DRVR** (TI, cùng họ Flat-Clamp, cùng gói WSON-6 DRV0006A, cùng sơ đồ chân). Standoff 18 V, kẹp tối đa 24.7 V @ 40 A 8/20 µs: dư hơn so với giới hạn 28 V ở chân IN của TPS25947. Standoff thấp hơn TVS2200 không ảnh hưởng vì mạch khóa 5 V, không có PD. LCSC C2649846. Không dùng SS34: đó là Schottky chỉnh lưu, không kẹp xung; chống cắm ngược đã có sẵn trong TPS25947 (chịu −15 V, chặn dòng ngược).

**Thay đổi v0.2 so với v0.1:** khóa sạc ở **5 V/2 A** (bạn quyết ngày 2026-12-01, vì 9 V kén củ sạc). Spec gốc ghi "9V/2A hoặc 5V/2A" nên 5 V/2 A vẫn đạt. Hệ quả:
- Bỏ STUSB4500 và toàn bộ linh kiện đi kèm; bỏ bước ghi NVM. CC1/CC2 chỉ cần điện trở Rd 5.1 kΩ.
- OVLO của eFuse hạ xuống khoảng 6.1 V (v0.4: 6.5 V): nguồn nào cấp quá 5 V (củ sạc lỗi, nguồn lạ) đều bị cắt.
- Dòng sạc tự giới hạn bởi công suất vào: khoảng 1.0–1.1 A (ước tính), nên mối lo "mặc định 2 A" của BQ25792 không còn.

Chốt thêm (2026-12-01): dùng 2 chân ADC đọc CC1/CC2 (CC1_SENSE = PA6/ADC1_IN6, CC2_SENSE = PC3/ADC1_IN13) để firmware biết mức dòng của củ sạc USB-C. CHG_CE dùng PD7 (trước là PD_ALERT, nay bỏ), EFUSE_FLT# dùng PB12.

Quyết định giữ nguyên từ v0.1: eFuse TPS25947 (TPS259470A), D+/D− nối cả BQ25792 (nhận dạng BC1.2), NTC SMD sát đế pin, tần số 1.5 MHz + 1 µH (đổi được).

## 1. Ghi chú từ datasheet
- BQ25792 (ZHCSMD3C): PROG 6.04 k → 2S 1.5 MHz, mặc định ICHG 2 A, VSYSMIN 7 V, VREG 8.4 V (Table 9-1/9-2). VBUS khuyến nghị 3.6–24 V, IVBUS ≤ 3.3 A; REGN 4.6–5.0 V @VBUS 5 V; RθJA 44.2 °C/W. Ở 5 V/2 A dòng sạc thực bị giới hạn ở khoảng 1 A nên không vượt.
- BQ25792: OVP ngõ vào mặc định 26 V, đặt được 7 V qua thanh ghi VAC_OVP. ILIM_HIZ: V = 1 V + 0.8 Ω × IINDPM; dưới 0.75 V là HiZ.
- BQ25792 tự nhận dạng nguồn qua D+/D− (BC1.2): cổng máy tính → 500 mA, củ sạc thường → theo ILIM_HIZ.
- Củ sạc chỉ có USB-C (không có tín hiệu BC1.2) báo khả năng dòng qua mức điện áp trên CC (Rp). Muốn tận dụng đủ 2 A từ loại này, MCU đọc điện áp CC bằng ADC rồi đặt IINDPM.
- TPS25947 (SLVSFC9C): chân IN tối đa 28 V (abs max), khuyến nghị ≤ 23 V, chịu −15 V. EN/UVLO, OVLO tuyệt đối 6.5 V; EN khuyến nghị ≤ 5 V. ILIM chỉ cho trong bảng tại 549 Ω…6.65 kΩ. Auto-retry 110 ms. Ngược cực: TVS1800 một chiều sẽ dẫn thuận và kẹp ~−1 V (USB-C gần như không thể ngược cực).
- TVS1800 (SLVSED4A): VRWM 18 V, VBR 19.5–23.8 V, kẹp tối đa 24.7 V @ 40 A; gói DRV0006A bản vẽ 4222173/D (giống TVS2200).

## 2. Linh kiện và giá trị
| Ký hiệu | Linh kiện | Giá trị / nối | Căn cứ |
|---|---|---|---|
| J | USB-C 16 chân TYPE-C-31-M-12 | D+ (A6,B6), D− (A7,B7) → BQ25792 D+/D− và port USB_DP/USB_DN; shield → GND trực tiếp | |
| Rd | 2 × 5.1 kΩ 1% | CC1 → GND, CC2 → GND | sink USB-C, có tác dụng cả khi pin cạn |
| CC → MCU | CC1 → **100 kΩ** → PA6 (CC1_ADC), CC2 → **100 kΩ** → PC3 (CC2_ADC); **10 nF 50 V X7R** xuống GND ở phía ADC (C324/C325) | đọc mức Rp: ~0.25–0.61 V mặc định, ~0.70–1.16 V 1.5 A, ~1.31–2.04 V 3 A (chuẩn USB Type-C) | **sửa 2026-12-02:** 1 kΩ cũ quá nhỏ — khi 3V3 tắt, diode bảo vệ chân MCU kéo CC xuống ~0.7 V, củ sạc 3 A sẽ coi là Ra (cần 0.85–2.45 V) và không cấp VBUS. 100 kΩ chỉ làm CC tụt ~0.06 V |
| TVS VBUS | **TVS1800DRVR** (18 V standoff, kẹp ≤ 24.7 V @40 A) — symbol `TVS_TI_TVS1800DRVR`, footprint `PKG_WSON-6-2X2_TVS1800` | IN (4,5,6) = VBUS, GND (1,2,3, EP 7) | thay TVS2200 (hết hàng); eFuse lo việc cắt quá áp |
| C | 1 µF 50 V X5R 0603 | VBUS | USB-C cho phép ≤ 10 µF trước công tắc |
| ESD (đề xuất) | TPD4E05U06DQAR (U303) | D+, D−, CC1, CC2; GND 2 chân; chân 6/7/9/10 NC (đi dây xuyên qua) | thay USBLC6 ở sheet [10]; 0.5 pF không ảnh hưởng USB 2.0 |
| U eFuse | TPS259470ARPWR (auto-retry) | IN (5) = VBUS, OUT (6) = VBUS_PROTECTED, GND (8) | |
| R1 / R2 / R3 | 470 k / 61.9 k / 120 k 1% (chuỗi VBUS–R1–EN/UVLO–R2–OVLO–R3–GND) | UVLO lên 4.30 V (4.24–4.38), xuống 3.91 V (3.86–4.00); OVLO lên 6.52 V (6.43–6.64), xuống 5.92 V (5.85–6.06); dòng chuỗi 7.7 µA @5 V | Eq.10/11, V_UVLO(R)=V_OV(R)=1.183–1.223 V; R1 ≥ 350 k cho trường hợp ngược cực; EN = 5.0 V @ VIN 18 V (≤ 5 V khuyến nghị, ≤ 6.5 V tuyệt đối) |
| C_EN | 1 nF 50 V X7R tại EN/UVLO (đề xuất) | τ ≈ 131 µs (470k‖181.9k) | lọc xung 8/20 µs: ở mức kẹp TVS 24.7 V, EN không lọc sẽ lên ~6.9 V > 6.5 V |
| R_ILM | 1.33 kΩ 1%, sát chân 9 | I_LIM 2.51 A typ (≈2.2–2.8 A) > IINDPM tối đa 1.88 A; V_ILM 0.455 V @1.88 A | Eq.7 R=3334/I; R_ILM 549–6650 Ω; chân ILM < 50 pF ký sinh, không kéo dây ra MCU |
| C_dVdt | 1 nF 50 V C0G | SR 2 V/ms typ (0.73–3.46), t_R(5 V) 2.5 ms; inrush vào ~50 µF (VBUS+PMID của BQ25792) ≈ 100 mA typ (≤ 174 mA); P_inrush ≈ 0.25 W | Eq.3/4 C(pF)=2000/SR; định mức ≥ VIN+5 V |
| C_ITIMER | 2.2 nF 16 V+ X7R | blanking 1.85 ms typ (1.13–3.19) | Eq.8, ΔV 1.286–1.741 V, I 1.2–2.5 µA |
| FLT | 10 k kéo lên 3V3 → MCU PB12 (EFUSE_FLT#) | thấp khi quá dòng kéo dài (sau t_ITIMER), quá nhiệt, ILM hở/chạm đất, dòng ngược | Table 7-3 |
| AUXOFF | để trống + test point | open-drain, cao khi VIN hợp lệ và inrush xong | không có ghi chú "không để trống" |
| C_OUT | tụ VBUS 10 µF của BQ25792 đặt sát chân OUT | | TI khuyên > 1 µF low-ESR sát OUT |
| U CHG | BQ25792RQMR | VBUS (2,3), VAC1 (9), VAC2 (8) ← VBUS_PROTECTED; ACDRV1 (11), ACDRV2 (10) → GND | không ACFET/RBFET (Fig.9-2) |
| R_PROG | 6.04 kΩ 1% PROG → GND | 2S, 1.5 MHz → mặc định ICHG 2 A, VSYSMIN 7 V, VREG 8.4 V | Table 9-1/9-2 |
| R_ILIM | **10 k / 10 k** 1% (REGN–10k–ILIM_HIZ–10k–GND) | ILIM_HIZ 2.30–2.50 V → kẹp IINDPM 1.63–1.88 A; dòng vào thực 1.46–1.84 A (sai số IINDPM −10…−2 %) | V = 1 V + 0.8 Ω × IINDPM; rò ±1.5 µA; REGN 4.6–5.0 V @VBUS 5 V |
| R_TS | 5.23 k (REGN–TS) / 30.1 k (TS–GND) 1% + NTC 10 k B≈3435 ở sheet [04] | ngừng sạc < 1 °C và > 60 °C; JEITA T2 10 °C, T3 ~43 °C (mặc định) | ref TI 5.24 k/30.31 k; NTC B3380 lệch < 1 °C |
| C_VBUS | 2 × 10 µF 25 V X5R 0603/0805 + 0.1 µF 50 V 0402 | hiệu dụng ≥ 2 µF | pin table, ROC |
| C_PMID | 3 × 10 µF 25 V + 0.1 µF 50 V sát chân 29 | hiệu dụng ≥ 4 µF; gợn ~5 mV | §10.2.2.2 |
| C_SYS | 5 × 10 µF 25 V (≥ 16 V) + 0.1 µF sát chân 25 | hiệu dụng ≥ 6 µF; dòng gợn RMS ~0.85 A chia 5 tụ; gợn ~11 mV | §10.2.2.3 |
| C_BAT | 2 × 10 µF 25 V | hiệu dụng ≥ 3 µF | pin table |
| C_REGN | 4.7 µF 16 V X5R | | |
| C_BTST1/2 | 47 nF 25 V X7R 0402 (BTST1–SW1, BTST2–SW2) | | datasheet: ≥ 10 V |
| L | **Sunlord MWSA0503S-1R0MT** (LCSC C408355), SW1–SW2. 1.0 µH ±20 %, DCR ≤ 14 mΩ, Isat 8.0 A (L giảm 20 %) / 10 A (giảm 30 %), Irms 7.8 A (ΔT 20 °C) / 8.5 A (ΔT 40 °C); thân 5.2 × 5.4 mm, cao 2.8 ± 0.2 mm, loại đúc | đỉnh 2.75 A tệ nhất, RMS 1.94 A → dư ~2.9× Isat; tổn hao đồng ~53 mW | yêu cầu: 1 µH, Isat ≥ 4 A, Irms ≥ 3 A, DCR ≤ 20 mΩ; spec Sunlord MWSA-S rev 2023/1/11. **Footprint chưa làm: cần PDF datasheet có bản vẽ land pattern** |
| R_BATP | 100 Ω 0402, BATP → cực + pack (đi dây Kelvin) | | pin table |
| C_SDRV | 1 nF 50 V 0402 SDRV → GND | | không dùng ship FET ngoài |
| QON | TP + 0 Ω DNP sang PWR_BTN# | kéo lên nội 200 k ~3.2 V; giữ thấp ~1 s → thoát ship mode, 10 s → reset nguồn hệ thống | PWR_BTN# phải ≤ 6 V |
| CE | → PD7 (CHG_CE) + 100 k xuống GND | sạc được khi MCU tắt | không để trống |
| STAT | REGN–2.2 k–LED đỏ–STAT | ~1.1–1.5 mA (STAT chịu ≤ 6 mA) | |
| INT | → PD3 (CHG_INT#), 10 k lên 3V3 | xung thấp 256 µs | |
| SCL/SDA | 10 k lên 3V3 (chỉ 1 bộ trên cả bus) | | |
| D+/D− | nối thẳng D+/D− USB-C | BC1.2 khi cắm | |

Port ra khỏi sheet (bản KiCad): global label USB_DP, USB_DN, CC1_ADC, CC2_ADC, EFUSE_FLT#, CHG_CE, CHG_INT#, CHG_TS, I2C_SCL, I2C_SDA, PWR_BTN#; power port VBUS, VBUS_PROTECTED, SYS, BAT, BOARD_3V3, GND.

## 3. Sạc ở 5 V/2 A (ước tính, cần đo)
- Công suất vào tối đa ≈ 5 V × 1.75 A (IINDPM điển hình) ≈ 8.75 W; hiệu suất boost ~92% → ≈ 8 W. Trừ tải hệ thống khi đang bật → dòng vào pin khoảng 1.0–1.1 A ở 7.4 V.
- Pack 2S 18650 3000 mAh: khoảng 3–3.5 giờ từ cạn đến đầy (cả đoạn CV).

## 4. Việc firmware
1. Đặt VAC_OVP = 7 V; đặt ICHG theo cell; tắt hoặc giữ watchdog BQ25792.
2. Đọc CC1_ADC/CC2_ADC (lấy kênh có điện áp cao hơn), đặt IINDPM: mặc định → 500 mA, 1.5 A → 1.5 A, 3 A → để ILIM_HIZ giới hạn (~1.75 A). Chỉ chạy khi MCU bật; máy tắt thì BQ25792 dựa vào D+/D−.
3. Kiểm tra trên mẫu: dòng sạc thực, nhiệt cuộn cảm, eFuse cắt đúng ~6.5 V, bật ở ~4.3 V, inrush khi cắm.
4. EFUSE_FLT# (PB12): ngắt cạnh xuống → đọc trạng thái BQ25792, báo lỗi nguồn vào.

## 5. Còn mở
- Thư viện: symbol + footprint của BQ25792, TPS259470A, TVS1800 đã có trong TUNA_Altium_Lib (IntLib compile 2026-12-01). TVS2200 vẫn để trong thư viện nhưng không dùng.
- Datasheet TVS1800 (SLVSED4A) chưa có bản PDF trong `hardware\library\datasheet` (workspace không tải được); cần chép tay `TVS_TI_TVS1800DRVR.pdf`.
- Cuộn cảm đã chọn MWSA0503S-1R0MT (2026-12-02); chưa có footprint — cần PDF datasheet Sunlord MWSA-S (bản vẽ kích thước + land pattern).
- Cell 18650 cụ thể chưa chốt.
- STUSB4500 không còn dùng trong thiết kế; symbol/footprint vẫn để trong thư viện.
- Thư viện cần sửa (chờ bạn đồng ý ghi đè SchLib): `LED_0603_RED` (trong LED_SMD.SchLib) trỏ footprint `LED_0603_BLUE`; `IC_TI_BQ25792RQMR` mô tả footprint còn chữ "(footprint CHUA CO trong PcbLib)" dù `PKG_VQFN-29-4X4` đã có. SchDoc sinh ra đã ghi đúng nhờ field KiCad, nhưng đặt linh kiện mới từ lib trong Altium vẫn bị sai.
- Test point TP301/TP302 (symbol `Test Point`) chưa có footprint.
- U303: chốt dùng hay bỏ (kéo theo bỏ USBLC6 ở sheet [10]).
- Phương án khác nếu muốn rẻ/gọn hơn: chip sạc chỉ 5 V như BQ25887 (có cân bằng cell, nhưng không có power path). Chưa áp dụng.

## 6. Tính toán BQ25792 (2026-12-02)
- **ILIM_HIZ:** REGN 4.6–5.0 V ở VBUS 5 V → chân 2.30–2.50 V → kẹp 1.63–1.88 A. Sai số IINDPM tại 2 A: 1.80–1.96 A (−10…−2 %) → dòng vào thực ~1.46–1.84 A, dưới 2 A của củ sạc và dưới I_LIM eFuse tối thiểu 2.2 A. Kẹp này chỉ bị vượt nếu firmware đặt EN_EXTILIM = 0.
- **Cuộn cảm (boost 5 V → VSYS 7–8.4 V):** D = 1 − VBUS/VSYS = 0.29–0.46; gợn ΔI = VBUS·D/(L·f) = 0.95–1.39 A (L 1 µH), tới 1.74 A (L 0.8 µH) → đỉnh ≤ 2.75 A, RMS 1.94 A. Giới hạn dòng từng chu kỳ Q1 7.5 A, Q2/Q3 10 A khi quá độ → chọn loại đúc bão hòa mềm.
- **Tụ SYS:** I_out ≈ 5 V × 1.875 A × 0.92 / 8.4 V ≈ 1.03 A; RMS tụ = I_out·√(D/(1−D)) ≈ 0.85 A; gợn ≈ I_out·D/(f·C) ≈ 11 mV với 25 µF hiệu dụng.
- **TS (103AT, B 3435):** T1 73.3 % REGN → 1.0 °C, nhả 3.7 °C; T5 34.2 % → 59.9 °C, nhả 57.9 °C; T2 (10 °C) 10.3 °C; T3 (45 °C) 42.6 °C.
- **STAT LED:** (4.6–5.0 V − 1.8–2.1 V)/2.2 k ≈ 1.1–1.5 mA; muốn sáng hơn hạ 1 k (≈ 3 mA).
- **Nhiệt:** ~9 W vào, hiệu suất ~92 % → tổn hao IC + L ~0.75 W; RθJA 44.2 °C/W → IC tăng < 30 °C.
- **Firmware thêm:** BC1.2 trên D+/D− chạy khi cắm VBUS; nên bật USB device của MCU (kéo D+ 1.5 k) sau khi BQ25792 báo xong nhận dạng, để không làm sai kết quả.
- **750 kHz (tùy chọn):** PROG 8.2 kΩ + cuộn 2.2 µH — hiệu suất cao hơn chút, cuộn to hơn. Hiện giữ 1.5 MHz.

## 7. Bản nguồn KiCad (hoàn thiện 2026-12-03)
- Project: `Database/KiCad_TUNA_Altium/Projects/DS-Controller/` (sheet gốc + `[03] - POWER INPUT CHARGER.kicad_sch`, A3, title block "Lab UAV", rev 0.6). Bản cũ lưu ở `_gen/bak_[03]_v1_2026-12-03.kicad_sch.bak`.
- Sinh bằng script `_gen/s03_gen_v2.py` (bố cục theo lưới 100 mil, tự tách dây tại điểm nối và đặt junction), kiểm bằng `_gen/s03_check_v2.py` (so kết nối hình học và netlist KiCad với kế hoạch).
- Bố cục: trái trên USB-C J301 → TVS D301 → C301 → chuỗi R301–R303 → eFuse U301 (tụ ITIMER/DVDT, R_ILM ở dưới; FLT kéo lên, TP AUXOFF ở phải). Trái giữa: U303 ESD + 2 cụm CC (Rd, 100 k, 10 nF). Phải: BQ25792 U302 với VBUS_PROTECTED/SYS/BAT nối dây tới dãy tụ, cụm BTST–L–SW, LED STAT, SDRV, CE kéo xuống; cột phải: TS, PROG, ILIM_HIZ, QON, pull-up I2C/INT; dưới: dãy tụ PMID, tụ REGN. Góc trái dưới: ghi chú tính toán.
- Ký hiệu: U301 TPS259470ARPWR, U302 BQ25792RQMR, U303 TPD4E05U06DQAR, D301 TVS1800DRVR, J301 USB-C, L301 MWSA0503S-1R0MT, D302 LED đỏ, TP301 AUXOFF, TP302 QON, R301–R321, C301–C325 (55 linh kiện).
- Đổi tên so với tài liệu cũ: VBUS_CONN → VBUS, VBUS_CHG → VBUS_PROTECTED, TS → CHG_TS, 3V3 → BOARD_3V3.
- Giá trị tụ trên sheet ghi gọn "10uF 25V"; sai số và điện môi nằm ở field ẩn Tolerance/Dielectric để tra DbLib.
- Net đặt tên: CC1, CC2, SW1, SW2, REGN, PMID, PROG, ILIM_HIZ, QON + các port ở mục 2. Net còn lại (EN/UVLO, OVLO, ITIMER, DVDT, ILM, BTST1/2, SDRV, STAT, BATP) để tên tự động.
- Kiểm: ERC 0 lỗi (chỉ cảnh báo thiếu bảng footprint TUNA_Altium trong cấu hình KiCad); netlist KiCad = kế hoạch 38/38 net; netlist dựng lại từ SchDoc = netlist KiCad 44/44 net, không lệch tên.
- SchDoc: `altium_out/[03] - POWER INPUT CHARGER.SchDoc` — 55 linh kiện, 46 R/C nối TUNA_Passive.DbLib. Converter `tools/k2a_sch.py` vá: field Footprint / Footprint Description của KiCad ghi đè model trong SchLib.
