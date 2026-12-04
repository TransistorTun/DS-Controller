# Datasheet cho các linh kiện cần symbol: danh sách link v0.1 (2026-11-25)

**Chưa tải được file PDF về máy.** Mạng của môi trường tôi chặn st.com, ti.com, espressif.com... nên tôi chỉ đọc được nội dung qua công cụ web (đủ để lấy bảng chân, như đã làm với STM32F407), không lưu được PDF. Muốn có PDF trong thư mục dự án, cách khả thi là dùng trình duyệt trên máy bạn tải về; xem phần cuối.

| Linh kiện | Datasheet | Ghi chú |
|---|---|---|
| STM32F407VGT6 | https://www.st.com/resource/en/datasheet/stm32f407vg.pdf | DS8626. Bảng chân LQFP100 đã trích và dùng cho symbol. |
| BQ25792RQMR | https://ti.com/lit/gpn/BQ25792 | SLUSDG1C. Gói QFN 29 chân, 4.0×4.0 mm. |
| STUSB4500QTR | https://www.farnell.com/datasheets/2710898.pdf (DS12499 Rev 2); trang hãng: https://www.st.com/en/interfaces-and-transceivers/stusb4500.html | Bản Farnell là rev 2018, nên so lại với trang hãng. |
| TPS62933DRLR | https://ti.com/document-viewer/TPS62933/datasheet | SLUSEA4D, gói SOT-583. |
| BQ29209DRBR | https://ti.com/lit/gpn/BQ29209 | SLUSA52C, VSON-8 (DRB) 3×3. |
| FM7021DB | https://wmsc.lcsc.com/wmsc/upload/file/pdf/v2/lcsc/2306121443_Shenzhen-Fuman-Elec-FM7021DB_C7420386.pdf | LCSC C7420386, SOT-23-6. Datasheet tiếng Trung. |
| 8205A (TECH PUBLIC) | https://lcsc.com/datasheet/lcsc_datasheet_2306011005_TECH-PUBLIC-8205A_C7419210.pdf | LCSC C7419210, TSSOP-8. |
| SX1281IMLTRT | https://www.semtech.com/products/wireless-rf/24-ghz-transceivers/SX1281 | Bản mới nhất ghi ngày 2023-10-27. QFN 24 chân. |
| ESP8285H16 | https://www.espressif.com/sites/default/files/documentation/0a-esp8285_datasheet_en.pdf | v2.6. Espressif ghi **không khuyến nghị cho thiết kế mới**, đề nghị ESP8684. Cần cân nhắc cho phần Backpack. |
| SE2431L-R | https://www.skyworksinc.com/-/media/SkyWorks/Documents/Products/1801-1900/SE2431L_202410L.pdf | LCSC C2649471, **QFN-24-EP 3×4 mm**. |
| ESP32-WROOM-32E-N4 | https://www.espressif.com/sites/default/files/documentation/esp32-wroom-32e_esp32-wroom-32ue_datasheet_en.pdf | Module 18.0×25.5 mm. |
| EC11E15244G1 | LCSC C370970 (còn 2.772 cái khi xem); bản tóm tắt: https://dtsheet.com/model/1522880 | DigiKey ghi có công tắc nhấn tích hợp (Built in Switch: Yes), trục dẹt. |
| SKRHAAE010 | https://static.chipdip.ru/lib/467/DOC013467406.pdf | Trang Alps SKRHAAE010, LCSC C202423, SMD-8P 7.5×7.5. |
| Keystone 1048 | https://octopart.com/part/keystone/1048 ; DigiKey 36-1048-ND | Đế 2 pin 18650 SMD, cao 14.86 mm. Chưa lấy được PDF hãng. |

**Chưa tìm:** TCXO OW7EL89CENUNFAYLC-52M (YXC), MTS-103, nút tact KH-6X6X5H-SMT-FS-D, buzzer, motor rung. Đã có symbol và footprint sẵn: TYPE-C-31-M-12, TF-01A (cần đối chiếu).

**Lấy PDF về thư mục dự án:** nếu bạn muốn, tôi dùng trình duyệt tích hợp của ứng dụng desktop mở từng link và tải về, rồi bạn chuyển vào `datasheet\`. Cách này phụ thuộc thư mục tải xuống của trình duyệt, tôi chưa kiểm tra được trước.
