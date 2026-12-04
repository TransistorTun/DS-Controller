# Bảng gán lớp footprint Allegro ↔ Altium — bản nháp v0.1 (2026-11-28)

Nguồn convention: NORMAL PCB FOOTPRINT CONVENTIONS v0.2 (Viettel, 10/01/2013), mục 2.4–2.14. Bảng gán lớp Altium là **đề xuất** của tôi, chưa được bạn duyệt.

| Allegro (PACKAGE GEOMETRY / ...) | Altium | Trạng thái trong TUNA_Altium_Lib |
|---|---|---|
| ASSEMBLY_TOP | Mechanical 13 | Có sẵn (185/196) |
| SILKSCREEN_TOP | Top Overlay | Có 170/196 |
| PLACE_BOUND_TOP | Mechanical 15 | Có 90/196 |
| DFA_BOUND_TOP | Mechanical 14 | Chưa có |
| NO_PROBE_TOP | Mechanical 16 | Chưa có |
| BODY_CENTER (text "center" tại 0,0) | Mechanical 2 | Chưa có |
| PROP (tên công ty) | Mechanical 3 | Chưa có |
| COMP_DIM (SYMBOL, COMP HEIGHT) | Mechanical 4 | Chưa có |
| REV (MODIFIED BY, MANUFACTURE, P/N) | Mechanical 5 | Chưa có |
| ROUTE KEEPOUT/TOP (chip ≤ 0805) | Keep-Out Layer | Chưa có |
| Ref des RD* (silk + assembly) | Top Overlay + Mechanical 13, chuỗi `.Designator` | Assembly 165/196, silk 26/196 |
| Height | Thuộc tính Height của footprint | 65/196 có giá trị |
| DFA_DEV_CLASS | Ghi vào Description: `DFA_DEV_CLASS=<lớp>` | Chưa có |
| 3D body | Mechanical 1 | Giữ nguyên |
| Press-fit: NO_PROBE_BOTTOM / DFA_BOUND_BOTTOM / PLACE_BOUND_BOTTOM | Mechanical 9 / 11 / 12 | Chỉ đặt tên lớp, chưa vẽ |

Đơn giản hóa so với convention: NO_PROBE mở rộng đều 15 mil (convention: 10 mil theo hướng hàn, 15 mil còn lại); DFA/PLACE_BOUND là chữ nhật bao pad ∪ thân (convention: biên dạng theo thân thật); độ rộng nét 4 mil (convention ghi 0 mil, Altium không đặt được).
