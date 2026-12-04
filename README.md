# DS-Controller — Tay điều khiển RC cho Drone Soccer

Dự án full-stack: phần cứng (PCB), firmware (EdgeTX + ELRS), cơ khí, hợp quy (QCVN 54:2020/BTTTT).
Yêu cầu gốc: `../Bản yêu cầu kỹ thuật - Controller - 1.docx` (giữ nguyên, không sửa).
Tham khảo: `../Ref/QueenB/` (Altium, chỉ đọc, KHÔNG dùng thương mại — xem LICENSE trước khi dùng lại).

## Cấu trúc thư mục

```
DS-Controller/
├── README.md
├── docs/
│   ├── 00-spec/            PRD, danh sách mâu thuẫn/câu hỏi mở của PRD
│   ├── 01-architecture/    Sơ đồ khối, chọn linh kiện, quyết định thiết kế (ADR)
│   ├── 02-compliance/      Checklist QCVN 54, tem nhãn, quy định bay
│   └── 03-test/            Kế hoạch & báo cáo test (bench, RF, môi trường)
├── hardware/
│   ├── mainboard/          PCB chính (KiCad): MCU, nguồn, sạc, IO, màn hình
│   ├── rf-module/          Board RF ELRS rời (ESP32 + SX1281 + FEM), cắm vào mainboard
│   ├── gimbal-adapter/     PCB/dây nối gimbal X5 -> mainboard
│   ├── lib/                Symbol, footprint, 3D dùng chung
│   ├── bom/                BOM theo từng board + file CPL
│   └── manufacturing/      Gerber, drill, pick&place (xuất từ KiCad, không sửa tay)
├── firmware/
│   ├── edgetx-target/      Target phần cứng mới cho EdgeTX (hal, board, cấu hình)
│   ├── elrs-target/        Hardware JSON cho ExpressLRS TX + Backpack
│   ├── bootloader/         Bootloader / cập nhật qua USB-C và thẻ SD
│   └── tools/              Script flash, test fixture, bring-up
├── mechanical/             Vỏ, bản lề ăng-ten, ngăn cất cần gimbal (STEP + bản vẽ)
├── compliance/             Hồ sơ gửi lab đo, báo cáo, giấy chứng nhận, artwork tem nhãn
└── tools/                  Script chung (xuất BOM, kiểm tra DRC/ERC, đóng gói release)
```

## Quy ước
- **Một board = một thư mục** trong `hardware/`; mỗi board có `README.md` ghi revision, trạng thái, người chịu trách nhiệm.
- **EdgeTX và ELRS** nên thêm bằng git submodule (fork) vào `firmware/`, chỉ chứa phần target riêng của dự án trong repo này.
- **File sinh tự động** (Gerber, PDF, BOM xuất ra) nằm trong `manufacturing/` và `bom/`, không chỉnh tay.
- **Quyết định thiết kế** ghi vào `docs/01-architecture/` dạng ADR ngắn (bối cảnh, lựa chọn, lý do) để người ngoài (outsource) đọc được.
- **Đặt tên revision:** `RevA`, `RevB`...; tag git trùng với revision gửi sản xuất.

## Trạng thái
- [x] Khung thư mục
- [x] Danh sách IC/thiết bị chính (bản nháp v0.4): `docs/01-architecture/component-selection.md`
- [x] Sơ đồ hệ thống + sơ đồ nguồn (v0.4 / v0.2): `docs/01-architecture/System-Diagram.drawio`, `Power-Diagram.drawio`
- [x] BOM cơ bản v0.4: `hardware/bom/DS-Controller_BOM_v0.4.xlsx`
- [x] Đã chốt: MCU STM32F407VGT6 (khác PRD), OLED 128×64 SPI, bộ nút, STUSB4500QTR, gimbal X5
- [ ] Chốt các câu hỏi mở (1S2P/2S1P và dung lượng pin, RF gộp hay rời, có PA, Kill Switch, pinout gimbal X5, cỡ OLED, board phụ)
- [ ] Pin-map MCU (bảng gán chân STM32F407VGT6)
- [ ] Schematic mainboard RevA
