# firmware/

- `edgetx-target/` — target phần cứng mới cho EdgeTX. Tham khảo target Pocket/Zorro trong mã nguồn EdgeTX khi chọn driver màn hình và pin-map. Thêm EdgeTX làm git submodule (fork).
- `elrs-target/` — hardware JSON cho ExpressLRS TX (build LBT 100mW) và Backpack.
- `bootloader/` — cập nhật firmware qua USB-C và thẻ SD (theo PRD).
- `tools/` — script flash, bring-up, test fixture.

Chưa bắt đầu. MCU đã chốt STM32F407VGT6 (LQFP-100), khác PRD (F429BI). EdgeTX ghi từ v3.0 không nhận thiết kế dòng STM32F mới, nên dùng fork riêng. Nếu muốn vào nhánh chính thức thì xét STM32H750 (phải tự port, chưa có target đơn sắc H7). Tham chiếu mã nguồn radio đơn sắc F4 (Pocket) khi viết target.
