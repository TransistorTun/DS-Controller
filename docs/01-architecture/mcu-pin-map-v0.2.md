# Gán chân STM32F407VGT6 — bản nháp v0.2 (2026-12-01)

**Thay đổi v0.2:** bỏ STUSB4500 (khóa sạc 5 V) nên PD7 không còn là PD_ALERT; thêm CC1_SENSE (PA6), CC2_SENSE (PC3), CHG_CE (PD7), EFUSE_FLT (PB12). File `.ioc` trong `firmware/edgetx-target/` chưa cập nhật theo bản này.

**Đề xuất của tôi, không phải PRD.** File `DS-Controller.ioc` (cùng thư mục `firmware/edgetx-target/`) tạo cho STM32CubeIDE 1.19.0 (CubeMX 6.15.0).

## Mức tin cậy (đọc trước)
- Tôi **không mở được dữ liệu chân của CubeMX** trên máy bạn (quyền đọc thư mục bị từ chối) và mạng của tôi chặn GitHub raw. Việc kiểm tra chức năng thay thế (AF) dựa trên **kiến thức datasheet DS8626 của tôi**, chưa đối chiếu với cơ sở dữ liệu của CubeMX.
- Định dạng .ioc viết tay theo mẫu công khai (CubeMX 6.2.1) và chỉnh cho 6.15.0. **Chưa mở thử trong CubeIDE.** Bạn mở file, nếu CubeMX báo lỗi hoặc đổi chân, gửi lại tôi.
- Chưa cấu hình ngoại vi sâu: ADC (4 gimbal + 3 kênh nguồn + 2 kênh CC, quét + DMA), SDIO, USB (Device/DFU), SPI, UART6 CRSF, I2C1, DMA, ngắt đều phải đặt trong CubeMX. Xung nhịp có sẵn: HSE 8 MHz, PLL 168 MHz, APB1 42 MHz, APB2 84 MHz, USB 48 MHz.

## Kết luận về MCU
F407VGT6 đủ: dùng **73 chân GPIO** (kể cả SWD, thạch anh), còn **7 chân trống** (PA8, PA10, PA15, PB2, PB3, PB13, PE15). PB2 là BOOT1, nên tránh dùng. Không có xung đột chức năng nào trong bảng dưới. Rủi ro chính: PA0 (WKUP) dùng làm ADC gimbal, PC13 chỉ chịu dòng yếu nên chỉ làm đầu vào nút nguồn.

## Quy ước
- Nút, công tắc: đầu vào kéo lên (pull-up), nối nút xuống GND.
- Số lượng khớp sơ đồ: board nút bấm GPIO ×10 (5 hướng) + ×5 (điều hướng) + encoder A·B + nguồn; board công tắc GPIO ×8; LED RGB SA, SD.
- Nút bấm trong EdgeTX thường quét ma trận; ở đây đọc trực tiếp từng nút nên sửa lại driver nếu cần.

## Bảng gán chân
| Chân | Tín hiệu CubeMX | Nhãn | Chế độ |
|---|---|---|---|
| PA0 | ADC1_IN0 | GIM_LX |  |
| PA1 | ADC1_IN1 | GIM_LY |  |
| PA2 | ADC1_IN2 | GIM_RX |  |
| PA3 | ADC1_IN3 | GIM_RY |  |
| PA4 | GPIO_Output | OLED_CS |  |
| PA5 | SPI1_SCK |  | Transmit_Only_Master |
| PA6 | ADC1_IN6 | CC1_SENSE | đọc mức Rp USB-C |
| PA7 | SPI1_MOSI |  | Transmit_Only_Master |
| PA9 | GPIO_Input | USB_VBUS_SENSE |  |
| PA11 | USB_OTG_FS_DM |  | Device_Only |
| PA12 | USB_OTG_FS_DP |  | Device_Only |
| PA13 | SYS_JTMS-SWDIO |  | Serial_Wire |
| PA14 | SYS_JTCK-SWCLK |  | Serial_Wire |
| PB0 | GPIO_Input | SC_UP |  |
| PB1 | GPIO_Input | SC_DN |  |
| PB4 | S_TIM3_CH1 | ENC_A |  |
| PB5 | S_TIM3_CH2 | ENC_B |  |
| PB6 | I2C1_SCL | I2C_SCL | I2C |
| PB7 | I2C1_SDA | I2C_SDA | I2C |
| PB8 | S_TIM10_CH1 | HAPTIC_PWM |  |
| PB9 | S_TIM11_CH1 | BUZZER_PWM |  |
| PB10 | GPIO_Input | SD_UP |  |
| PB11 | GPIO_Input | SD_DN |  |
| PB12 | GPIO_Input | EFUSE_FLT | kéo lên, mức thấp = lỗi |
| PB14 | S_TIM12_CH1 | LED_SD_G |  |
| PB15 | S_TIM12_CH2 | LED_SD_B |  |
| PC0 | ADC1_IN10 | VBAT_ADC |  |
| PC1 | ADC1_IN11 | VSYS_ADC |  |
| PC2 | ADC1_IN12 | NTC_ADC |  |
| PC3 | ADC1_IN13 | CC2_SENSE | đọc mức Rp USB-C |
| PC4 | GPIO_Output | OLED_DC |  |
| PC5 | GPIO_Output | OLED_RST |  |
| PC6 | USART6_TX | ELRS_TX | Asynchronous |
| PC7 | USART6_RX | ELRS_RX | Asynchronous |
| PC8 | SDIO_D0 |  | SD_4_bits_Wide |
| PC9 | SDIO_D1 |  | SD_4_bits_Wide |
| PC10 | SDIO_D2 |  | SD_4_bits_Wide |
| PC11 | SDIO_D3 |  | SD_4_bits_Wide |
| PC12 | SDIO_CK |  | SD_4_bits_Wide |
| PC13 | GPIO_Input | PWR_BTN |  |
| PC14 | RCC_OSC32_IN |  | LSE-External-Oscillator |
| PC15 | RCC_OSC32_OUT |  | LSE-External-Oscillator |
| PD0 | GPIO_Output | PWR_HOLD |  |
| PD1 | GPIO_Input | ENC_SW |  |
| PD2 | SDIO_CMD |  | SD_4_bits_Wide |
| PD3 | GPIO_Input | CHG_INT |  |
| PD4 | GPIO_Input | SD_CD |  |
| PD5 | GPIO_Output | ELRS_EN |  |
| PD6 | GPIO_Output | ELRS_BOOT |  |
| PD7 | GPIO_Output | CHG_CE | mức thấp = cho sạc (100 k kéo xuống trên board) |
| PD8 | GPIO_Input | SA_UP |  |
| PD9 | GPIO_Input | SA_DN |  |
| PD10 | GPIO_Input | SB_UP |  |
| PD11 | GPIO_Input | SB_DN |  |
| PD12 | S_TIM4_CH1 | LED_SA_R |  |
| PD13 | S_TIM4_CH2 | LED_SA_G |  |
| PD14 | S_TIM4_CH3 | LED_SA_B |  |
| PD15 | S_TIM4_CH4 | LED_SD_R |  |
| PE0 | GPIO_Input | BTN_SYS |  |
| PE1 | GPIO_Input | BTN_RTN |  |
| PE2 | GPIO_Input | BTN_PAGE_PREV |  |
| PE3 | GPIO_Input | BTN_PAGE_NEXT |  |
| PE4 | GPIO_Input | BTN_TELE |  |
| PE5 | GPIO_Input | TRIM1_U |  |
| PE6 | GPIO_Input | TRIM1_D |  |
| PE7 | GPIO_Input | TRIM1_L |  |
| PE8 | GPIO_Input | TRIM1_R |  |
| PE9 | GPIO_Input | TRIM1_C |  |
| PE10 | GPIO_Input | TRIM2_U |  |
| PE11 | GPIO_Input | TRIM2_D |  |
| PE12 | GPIO_Input | TRIM2_L |  |
| PE13 | GPIO_Input | TRIM2_R |  |
| PE14 | GPIO_Input | TRIM2_C |  |
| PH0 | RCC_OSC_IN |  | HSE-External-Oscillator |
| PH1 | RCC_OSC_OUT |  | HSE-External-Oscillator |

## Chưa gán / lưu ý
- Vin ADC các kênh PC0 (VBAT), PC1 (VSYS), PC2 (NTC): phải qua chia áp, tối đa 3.3 V. CC1/CC2_SENSE (PA6, PC3) nối qua 1 kΩ, điện áp tối đa khoảng 2.04 V, không cần chia áp.
- PA6 cũng là SPI1_MISO; SPI1 chỉ phát (OLED) nên không xung đột.
- ELRS_EN, ELRS_BOOT: điều khiển ESP32. CHG_INT (BQ25792), EFUSE_FLT (TPS25947): ngắt kéo lên.
- Còi dùng TIM11, rung dùng TIM10: kiểm tra tần số PWM theo linh kiện thật.
- Encoder dùng TIM3 chế độ encoder (PB4, PB5). PB4 mặc định là NJTRST; chỉ dùng SWD nên dùng được.
- Nếu EdgeTX cần thêm chân (kill switch riêng, 2 biến trở S1/S2, trainer), dùng 7 chân trống trên.
