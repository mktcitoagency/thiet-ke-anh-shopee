# TODO — Việc cần làm tiếp theo khi nhận bàn giao

## 1. Hoàn thiện bộ ảnh cho mã `quan-baggy-kaki`
- [ ] Chốt 1 trong 2 option ảnh bìa mới (`output/quan-baggy-kaki/01-anh-bia-v2-opt1.png` hoặc `01-anh-bia-v2-opt2.png`).
  - *Nếu chọn `opt1`:* xóa nốt vết kẻ túi mờ rất nhẹ ở quần đen góc sau để trơn hoàn toàn.
- [ ] Đổi tên bản chốt cuối thành `output/quan-baggy-kaki/01-anh-bia-final.png` (hoặc ghi đè `01-anh-bia.png`).
- [ ] Làm tiếp các ảnh phụ trong bộ Shopee `1:1` (`2000 × 2000 px`):
  - [ ] `02-bien-the.png` (2 màu `Đen` & `Nâu` rõ từng dáng)
  - [ ] `03-chi-tiet.png` (cận cảnh cạp chun dây rút kem, đường ly dọc trước, mặt vải kaki, mặt sau trơn không túi)
  - [ ] `04-bang-size.png` (bảng size `S, M, L, XL` kèm chiều dài `91 cm` và số đo thật từ chủ shop)

## 2. Quy trình chạy cho sản phẩm mới tiếp theo
- [ ] Điền thông tin vào `templates/MAU-YEU-CAU.md` và bỏ ảnh gốc vào `input/<ten-san-pham>.jpg`.
- [ ] Tạo `ghost` từng màu (`prompts/03-agent-ghost-flatlay.md`).
- [ ] Tạo `Product Sheet` 3 góc (`prompts/04-product-sheet.md`) và duyệt mặt sau + độ dài trước.
- [ ] Tạo cảnh nền sáng + 2 dáng pose trước/sau (`prompts/02-agent-model-pose.md`).
- [ ] Chạy `scripts/compose-cover.ps1` để xuất ảnh bìa `2000 × 2000 px` nét căng.
