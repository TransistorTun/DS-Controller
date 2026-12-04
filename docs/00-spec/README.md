# Spec (PRD)

File gốc: `../../../Bản yêu cầu kỹ thuật - Controller - 1.docx` (không sửa; muốn sửa thì tạo bản `PRD-v2` ở đây).

## Mâu thuẫn / thiếu sót đã phát hiện trong PRD v1
1. Màn hình: phần đặc trưng ghi "LCD đơn sắc có đèn nền", bảng thông số ghi "TFT SPI 240×240 hoặc OLED SPI 128×64".
2. MCU STM32F429BI thường đi kèm màn hình màu; nếu dùng màn đơn sắc nên xem lại.
3. Điện áp: "3.8–5V (Boost với 1S2P)" nên ghi rõ là điện áp sau boost; cách sạc 2S chưa có.
4. Điều kiện tới hạn (nhiệt độ thấp/cao) chưa có số liệu.
5. Chưa có: thời lượng pin, cấp bảo vệ IP, EMC/ESD, số lượng công tắc và nút trim, công suất thực đo.
6. Cần kiểm chứng: Thông tư 39/2025/TT-BQP, Nghị định 288/2025, tên dấu hợp quy trên tem nhãn.

## Điểm thiết kế hiện khác PRD (cập nhật 2026-11-25)
1. MCU: dùng STM32F407VGT6 thay STM32F429BI (bạn đã chốt; F429BI thuộc diện NRND và không cần cho màn đơn sắc).
2. Màn hình: OLED đơn sắc 128×64 SPI không đèn nền (nằm trong lựa chọn của PRD, không phải TFT 240×240).
3. Nút và LED đặt trên board phụ nối bằng connector; cần xác nhận PRD cho phép FFC/FPC.
