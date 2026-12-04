# LabUAV_DS.pretty — thư viện footprint gốc (KiCad) cho DS-Controller

Bản gốc duy nhất của footprint là file `.kicad_mod` trong thư mục này. Altium và Allegro nhận lại từ đây, không vá tay.

Luồng: `tools/fpgen/fpdefs.py` (bảng số liệu datasheet) → `kgen.py` (sinh .kicad_mod + ảnh preview + kiểm tra) → `k2alt.py` (sinh DelphiScript `TUNA_FP_Create_DS.pas`) → chạy script trong Altium trên PcbLib đang mở.

Sửa footprint: sửa `fpdefs.py` → chạy `python kgen.py` → `python k2alt.py <...>/LabUAV_DS.pretty TUNA_FP_Create_DS.pas`. Script bỏ qua footprint đã trùng tên trong PcbLib: xoá footprint cũ trong Altium trước khi chạy lại.

Map lớp sang Altium: F.Cu→Top, F.Fab→M13 ASSEMBLY_TOP, F.SilkS→Top Overlay, mask/paste riêng→Fill Top Solder/Top Paste, keepout→Keep-Out. Script tự thêm M15 PLACE_BOUND (thân ∪ pad), M14 DFA_BOUND, M16 NO_PROBE (+15 mil), M2 'center', M3 PROP, M4 COMP_DIM, M5 REV, Height, DFA_DEV_CLASS, thân 3D đùn (M1).
