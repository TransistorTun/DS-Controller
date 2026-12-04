# hardware/

Công cụ: KiCad. Mỗi board có thư mục riêng, chứa project, `README.md` (revision, trạng thái) và thư mục `output/`.

- `mainboard/` — PCB chính
- `rf-module/` — board RF ELRS rời, nối mainboard qua UART (CRSF) + nguồn
- `gimbal-adapter/` — nối gimbal X5 với mainboard (chờ đo pinout)
- `lib/` — symbol/footprint/3D dùng chung
- `bom/` — BOM từng board
- `manufacturing/` — Gerber, drill, CPL (sinh tự động)
