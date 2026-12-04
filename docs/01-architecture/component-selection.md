# Danh sách IC / thiết bị chính — bản nháp v0.4 (2026-11-25)

Thay đổi so với v0.3: (1) MCU đổi sang STM32F407VGT6 (khác PRD, bạn đã chốt); (2) màn hình chốt OLED đơn sắc 128×64 SPI không đèn nền; (3) chốt bộ nút và phương án board phụ (nút và LED đặt trên board riêng, nối mainboard bằng connector); (4) USB-PD chốt STUSB4500QTR; (5) 3V3_A và 3V3_RF lọc LC từ 3V3_D, bỏ LDO AP2112K (chỉ chịu VIN 6 V); (6) công tắc gạt SA–SD dùng MTS-103 cho bản mẫu. Sơ đồ: `System-Diagram.drawio`, `Power-Diagram.drawio`. BOM: `hardware/bom/DS-Controller_BOM_v0.4.xlsx`.

Trạng thái: **Chốt** (bạn đã quyết) · **Theo spec** (chọn/tính theo PRD) · **Đề xuất** (ứng viên của tôi, không có trong PRD) · **Cần xác nhận**.

## 1. Danh sách

| Khối | Linh kiện | Trạng thái | Ghi chú |
|---|---|---|---|
| Gimbal | RadioMaster X5 Replacement Gimbals (Hall) | Chốt | Chưa biết pinout, điện áp, connector; phải đo trên mẫu thật. |
| MCU | STM32F407VGT6 (LQFP-100, Cortex-M4F 168 MHz, 1 MB flash, SRAM 192 KB), LCSC C12345 | Chốt (khác PRD) | PRD ghi STM32F429BI. F407VGT6 do tôi đề xuất, bạn đã chốt. Không có LTDC/SDRAM, đủ cho OLED SPI. Xem mục 5. |
| RF (ELRS) | ESP32 + SX1281 + TCXO 52 MHz + ESP8285 (Backpack) | Đề xuất | Nối mainboard qua UART CRSF. Gộp mainboard hay board rời: chưa chốt. Xem `RF-Module-Block-Diagram.drawio`. |
| RF front-end | PA/LNA FEM (vd. SE2431L), lọc hài/BPF, matching | Đề xuất | Không PA: khoảng 13 dBm. Có PA: tới 100 mW (20 dBm). Có PA hay không: chưa chốt. |
| Ăng-ten | PCB antenna dạng footprint (đã thiết kế, mô phỏng) + U.FL 50 Ω, chọn đường bằng R 0 Ω | Chốt | U.FL cho ăng-ten gập theo PRD. Đường RF 50 Ω, tính lại bề rộng trace theo stackup. |
| Pin | 18650, mặc định 2S1P (6.6–8.4 V); 1S2P (3.8–5 V qua boost) là phương án PRD | Cần xác nhận | Dung lượng và dòng xả: PRD chưa nêu. Đế pin đề xuất Keystone 1048. |
| Sạc | TI BQ25792 (buck-boost 1–4 cell, vào 3.6–24 V, 5 A, I2C) | Theo spec | Sạc 2S trực tiếp từ 5 V/2 A hoặc 9 V/2 A. Chưa đọc datasheet chi tiết. |
| USB-C PD sink | STUSB4500QTR (QFN-24), LCSC C2678061 | Chốt | Còn 5.387 cái ở LCSC khi xem. Phương án khác: CH224K. |
| Bảo vệ ngõ vào | TVS + eFuse/load switch giới hạn dòng khoảng 2.5 A | Theo spec | PRD yêu cầu bảo vệ quá dòng. Chọn linh kiện sau. |
| Bảo vệ pin | IC bảo vệ 2S chính + MOSFET, NTC; BQ29209 chỉ là OVP thứ cấp | Theo spec | Chưa chọn IC bảo vệ chính. |
| Nguồn logic | Buck TPS62933DRLR (3.8–30 V, 3 A) → 3V3_D; ferrite + tụ lọc LC → 3V3_A và 3V3_RF | Đề xuất | Tải đỉnh ước tính khoảng 0.6 A (cần đo). LDO AP2112K bị loại vì chỉ chịu VIN 6 V trong khi VSYS tới 8.4 V. |
| Màn hình | OLED đơn sắc 128×64, SPI, không đèn nền | Chốt | Cỡ 0.96" / 1.3" / 2.42" chốt sau khi có vỏ. Driver kiểu SSD1306/SSD1315. |
| Lưu trữ | microSD push-push (TF-01A), SDIO 4-bit | Theo spec | Cập nhật firmware qua thẻ SD. |
| USB-C | TYPE-C-31-M-12 + ESD TVS | Theo spec | |
| Rung | Motor rung ERM + MOSFET + diode | Theo spec | PRD bắt buộc. |
| Âm thanh | Buzzer từ tính + transistor | Theo spec | PRD bắt buộc. |
| LED công tắc | LED RGB cho SA, SD | Theo spec | Nằm trên board công tắc. |
| Công tắc 5 hướng (trim) | Alps SKRHAAE010 ×2 (4 trim), LCSC C202423 | Chốt | SMD 7.5×7.5 mm, 4 hướng + nhấn giữa, cần đẩy cho nắp. |
| Nắp công tắc 5 hướng | Tự thiết kế, in 3D | Chốt | Không có nắp bán sẵn cho dòng SKRH; cần đo cần đẩy theo datasheet Alps. |
| Nút điều hướng + nút nguồn | Tact 6×6 SMD cao 5 mm ×6 (kinghelm KH-6X6X5H-SMT-FS-D, LCSC C18186509) | Chốt | SYS, RTN, PAGE◄, PAGE►, TELE + nguồn. Phương án khác: SH-6X6X5H-TP (C42416254). |
| Encoder | Alps EC11E15244G1, LCSC C370970 | Cần xác nhận | Cần mở datasheet xác nhận có nút nhấn tích hợp. Núm encoder mua riêng, chưa chọn. |
| Công tắc gạt SA–SD | MTS-103 (ON-OFF-ON, 3 vị trí giữ) ×4 | Chốt (bản mẫu) | Lắp panel lỗ 6 mm, chân hàn dây, nối dây về board công tắc. KHÔNG dùng MTS-123 (nhả về ở hai vị trí ngoài). Bản chính có thể đổi sang toggle mini hàn PCB. |
| Kill Switch | Gán 1 công tắc có sẵn (SA/SD) hoặc công tắc riêng | Cần xác nhận | Chưa chốt. |
| Board phụ | Board nút bấm (≈20 chân) + board công tắc/LED (≈17 chân), nối mainboard bằng FFC/FPC | Đề xuất | Số board (1 hay 2) và FFC hay JST/Molex: cần xác nhận PRD cho phép FFC. |
| Connector nội bộ | JST XH 2.54, JST ZH 1.25, Molex 1.25 (theo PRD) | Theo spec | Không hàn chết gimbal, công tắc, jack pin. |
| RTC | Thạch anh 32.768 kHz + pin dự phòng | Đề xuất | Có thể bỏ. |

## 2. Bộ nút và board phụ

Bộ nút đã chốt: 5 nút điều hướng + 1 encoder có nút nhấn + 2 công tắc 5 hướng (4 trim) + 4 công tắc gạt SA–SD + 1 nút nguồn (soft-latch) + pad BOOT/RESET bên trong. Nút và LED đặt trên board phụ, nối mainboard bằng connector.

- Board nút bấm (≈20 tín hiệu): 5 nút điều hướng, encoder (A, B, SW), 2 công tắc 5 hướng (10 tiếp điểm), nút nguồn, GND chung.
- Board công tắc + LED (≈17 chân): 4 công tắc gạt (8 chân), LED RGB SA và SD, nguồn 3V3 và GND.
- Ước tính GPIO: nút điều hướng 5 + encoder 3 + 5 hướng 10 + nguồn 1 = 19; công tắc gạt 8. Đây là ước tính, kiểm lại khi vẽ schematic. I/O expander không dùng ở v1 vì cần driver riêng trong EdgeTX.
- Nắp, núm: nắp công tắc 5 hướng tự in 3D; nắp nút tact in 3D hoặc cao su; núm encoder mua riêng.

## 3. Tính toán sạc (ước tính, cần đo)

- Nguồn 5 V/2 A = 10 W. Hiệu suất khoảng 93% → ≈9.3 W. Trừ tải hệ thống ≈2 W → ≈7.3 W. Chia cho điện áp pin trung bình ≈7.4 V → **ICHG ≈ 1.0 A**.
- Nguồn 9 V/2 A = 18 W. Hiệu suất khoảng 96% → ≈17 W. Trừ 2 W → ≈15 W → tới khoảng 2 A; **đặt ICHG theo giới hạn của cell**, đề xuất mặc định 1.5 A.
- IINDPM 2.0 A cho cả hai mức; eFuse ≈2.5 A là lớp bảo vệ thứ hai.
- Tải hệ thống 2 W là ước tính từ ESP32 + FEM khi phát, MCU, OLED, motor rung. Phải đo trên mẫu.

## 4. Màn hình và EdgeTX

EdgeTX màu yêu cầu màn tối thiểu 480×272; đơn sắc 128×64 thì nằm trong nhóm EdgeTX hỗ trợ. OLED 128×64 SPI không đèn nền nằm trong lựa chọn của PRD ("OLED SPI đơn sắc 128×64"). Chip điều khiển cụ thể và việc gắn driver SPI vào EdgeTX cần xác nhận với phía firmware (chưa đọc mã nguồn).

## 5. Lựa chọn MCU: STM32F407VGT6

- Yêu cầu của EdgeTX: radio đơn sắc dùng STM32F2/F4, flash tối thiểu 512 KB; thiết kế mới chỉ dùng F4 từ 1 MB flash. F407VGT6 có 1 MB.
- EdgeTX ghi từ v3.0 không nhận thêm radio mới dựa trên MCU dòng STM32F. Vì vậy thiết kế này chạy firmware riêng, khó vào nhánh chính thức. Nếu cần nhánh chính thức hoặc dùng lâu dài thì xét STM32H750 (cần tự port, chưa có target đơn sắc H7).
- LCSC C12345 (LQFP-100): giá 1 cái khoảng 2.8–4.4 USD tùy thời điểm xem, tồn kho từ vài nghìn tới hơn 11.000 cái. Dự phòng: STM32F407ZGT6 (LQFP-144, C19156).
- STM32F429BI của PRD thuộc diện NRND (LQFP-208); F407VGT6 không có LTDC/SDRAM nhưng OLED SPI không cần.

## 6. Quyết định cần chốt
1. RF gộp lên mainboard hay board rời.
2. Pin 2S1P hay 1S2P; dung lượng và dòng xả cell.
3. Vị trí Kill Switch.
4. Có PA hay không (13 dBm hay 20 dBm).
5. Pinout, điện áp, kích thước gimbal X5 (đo mẫu).
6. Cỡ OLED sau khi có kích thước vỏ.
7. Số board phụ (1 hay 2), FFC hay JST/Molex; công tắc gạt cho bản chính.
8. IC bảo vệ pin chính + MOSFET; encoder có nút nhấn tích hợp hay không.
9. Hướng firmware: bản riêng trên STM32F4 hay chuyển H7 nếu muốn vào nhánh chính thức EdgeTX.

## Nguồn
- TI BQ25792: https://www.ti.com/product/BQ25792
- EdgeTX hardware requirements: https://edgetx.org/Radio-hardware-specifications-for-EdgeTX/
- LCSC STM32F407VGT6 (C12345): https://www.lcsc.com/product-detail/microcontrollers-mcu-mpu-soc_stmicroelectronics-stm32f407vgt6_C12345.html
- LCSC STUSB4500QTR (C2678061): https://www.lcsc.com/product-detail/C2678061.html
- LCSC Alps SKRHAAE010 (C202423): https://www.lcsc.com/product-detail/C202423.html
- Tinytronics MTS-123 (kích thước dòng MTS): https://www.tinytronics.nl/en/switches/manual-switches/toggle-switches/standard-built-in-flip-switch-mts-123
