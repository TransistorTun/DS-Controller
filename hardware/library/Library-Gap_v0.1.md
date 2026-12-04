# Thư viện Altium (TUNA_Altium_Lib): linh kiện còn thiếu cho DS-Controller — bản nháp v0.1 (2026-11-25)

Nguồn đối chiếu: BOM v0.4 cộng 3 quyết định mới (RF gộp mainboard, pin 2S1P, IC bảo vệ FM7021DB + MOSFET 8205A). Việc đối chiếu footprint dựa vào **tên** footprint trong PcbLib, chưa đo kích thước, nên mục "cần kiểm tra" phải xem lại bản vẽ cơ khí trong datasheet.

## 1. Hiện trạng thư viện
- SchLib: 41 file, mỗi file là 1 họ linh kiện (RES_0603, CAP_0603, CONN có 28 symbol, DIODE_SMD có 9, LED_SMD có 10...) hoặc 1 IC (IC_<hãng>_<mã>.SchLib).
- PcbLib: TUNA_Altium_Lib (196 footprint, gồm PKG_*, CONN_*, IC_*, SW_*, RES/CAP/IND/FB/LED...), TUNA_AL-CAP_Lib (133), TUNA_TAN-CAP_Lib (4). Thư mục 3D có 514 file .step.
- README gần như trống, không có tài liệu quy tắc. Các quy tắc dưới đây do tôi **suy ra từ file**, cần bạn xác nhận.

## 2. Quy tắc suy ra (đề xuất làm chuẩn cho tool)
Thư viện có hai kiểu: IC cũ nhập từ SnapEDA/Ultra Librarian (tham số lộn xộn: MF, MP, Copyright...) và kiểu chuẩn riêng của bạn (file RES/CAP/FB/FUSE/IC_PWR mới hơn). Tôi đề xuất kiểu thứ hai:
- Tên file và tên component: `IC_<HÃNG>_<MÃ>` (ví dụ IC_TI_TPS25910RSAR); IC nhiều chức năng có thể thêm nhóm (IC_ST_MCU_..., IC_MC_MCU_...).
- Designator `U?` (vị trí -5, 5), Comment ở (-5, -15), `Comment` = mã linh kiện hoặc `*`.
- Thân hình chữ nhật đặc (RECORD 14), viền màu 128, nền 11599871. Đơn vị tọa độ 10 mil, lưới 10.
- Chân IC dài 20 (điện trở/tụ/LED 10, header 30), cách nhau 10. Chân vào bên trái, ra bên phải; nguồn lên trên, GND xuống dưới (ví dụ USBLC6, TUSB321) hoặc dồn sang một cạnh (IC lớn).
- IC nhiều chân (MCU) chia nhiều part: part 1 là I/O xếp theo cổng, part 2 là nguồn.
- Kiểu điện: PWR cho nguồn/GND, IO/IN/OUT/OC cho tín hiệu, PASS cho thụ động.
- Tham số ẩn kiểu chuẩn: Packaging, Supplier, Supplier Part Number, Supplier URL, Manufacturer, Manufacturer Part Number, ComponentLink1Description (=Datasheet), ComponentLink1URL, Mount, Operating Temperature Max/Min. Thụ động có thêm tham số hiển thị (Package / Case, Tolerance...).
- Model footprint ghi `ModelName` = tên footprint trong PcbLib (PKG_* cho gói chung, IC_* cho gói riêng của một IC).

## 3. Symbol còn thiếu
IC (tool tạo được, cần bảng chân từ datasheet):
1. STM32F407VGT6 (LQFP-100, nhiều part)
2. BQ25792RQMR
3. STUSB4500QTR
4. TPS62933DRLR
5. BQ29209DRBR
6. FM7021DB (SOT-23-6)
7. MOSFET kép 8205A (TSSOP-8, 2 NMOS drain chung)
8. SX1281IMLTRT
9. ESP8285H16
10. SE2431L-R
11. ESP32-WROOM-32E-N4 (module; thư viện chỉ có footprint ESP32-S3-WROOM-1)

Linh kiện đơn giản (ít chân): TCXO 52 MHz 4 chân (symbol dao động, không dùng symbol thạch anh), encoder EC11E15244G1 (A, B, C + công tắc), công tắc 5 hướng SKRHAAE010, công tắc gạt 3 vị trí MTS-103, đế pin 18650, buzzer, motor rung.

Đã có, dùng lại: RES/CAP/FB/IND/LED/XTAL, diode (TVS, Schottky), FUSE, test point, mounting hole, BUTTON_2PIN (nút tact), USBLC6-2SC6, CONN_USB_TYPEC_16PIN, CONN_MicroSD_SOCKET, CONN_1xN / 2xN (cho gimbal, OLED, FFC), eFuse TPS25910RSAR (nếu dùng cho bảo vệ ngõ vào).

## 4. Footprint còn thiếu
Chắc chắn chưa có:
- PKG_LQFP-100 (STM32F407VGT6). Hiện có LQFP-48/64/128/144.
- QFN-24 3×4 mm có pad (SE2431L-R). Bản trước ghi nhầm là QFN-16 3×3; trang LCSC C2649471 ghi QFN-24-EP(3x4).
- ESP32-WROOM-32E (khác ESP32-S3-WROOM-1).
- Đế pin Keystone 1048 (18650).
- JST ZH 1.25 / XH 2.54 cho gimbal và board phụ.
- Đầu nối FFC/FPC 17 và 20 chân (chỉ có FPC 15 chân, bước 1 mm).
- Encoder EC11E15244G1.
- Alps SKRHAAE010 (thư viện có SW_SKRPANE010, khác mã).
- Nút tact 6×6×5 SMD KH-6X6X5H-SMT-FS-D.
- Công tắc gạt MTS-103 (hoặc pad hàn dây).
- Buzzer, motor rung (chưa chốt mã).
- Header 1×7 thẳng 2.54 mm cho OLED (hiện có 6 chân, 7 chân dạng cong).

Có thể dùng lại, **cần đo lại theo datasheet**:
- STUSB4500QTR QFN-24 4×4 → PKG_VFQFPN24_4X4X1 hoặc PKG_QFN-24.
- SX1281 QFN-24 4×4 → PKG_QFN-24 / PKG_QFN-24-0MM5.
- ESP8285 QFN-32 5×5 → PKG_QFN-32-5X5.
- FM7021 SOT-23-6 → PKG_SOT-23-6; 8205A TSSOP-8 → PKG_TSSOP-8.
- TCXO 2.0×1.6 → XTAL_2016.
- U.FL → CONN_ANT_PCB_U.FL-R-SMT-1(60) (BOM ghi mã (10)).
- TF-01A → CONN_MicroSD_SOCKET (chưa chắc cùng mã).
- BQ25792RQMR, TPS62933DRLR (SOT-583), BQ29209DRBR (VSON-8 3×3): chưa thấy footprint khớp rõ, coi như thiếu cho đến khi đối chiếu.
- Footprint antenna PCB (ANT_PCB) và USB-C TYPE-C-31-M-12 đã có.

## 5. Tool tạo symbol: tính khả thi
- SchLib là file OLE (compound file) chứa các bản ghi văn bản `|KEY=VALUE|` và bản ghi chân dạng nhị phân. Tôi đã viết bộ đọc và đọc được toàn bộ 41 file (tên component, tham số, chân, kiểu điện, tọa độ).
- Còn phải viết: bộ ghi OLE và bộ mã hóa bản ghi. Khả thi. Rủi ro: Altium khá khắt khe với file sinh tự động, nên tôi sẽ kiểm tra bằng cách đọc lại và đối chiếu với file gốc, nhưng **bạn phải mở thử trong Altium** để xác nhận.
- Đầu vào của tool: file CSV/YAML cho mỗi linh kiện (số chân, tên, kiểu điện, cạnh, nhóm part, tham số). Bảng chân lấy từ datasheet, tôi sẽ đối chiếu khi nhập.
- Footprint khó hơn (PcbLib nhị phân, pad/track/arc, 3D). Ba hướng: (A) đảo ngược định dạng nhị phân, (B) sinh script DelphiScript để Altium tự vẽ, (C) vẽ tay bằng IPC Wizard cho khoảng 15 footprint. Đề xuất làm symbol trước, footprint chọn B hoặc C sau.
