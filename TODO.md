# TODO — Tiến độ lô 10 mã sản phẩm Shopee (ĐK Fashion)

## Đã hoàn thiện 100% (`2000 × 2000 px`, đã duyệt trực quan) — 4/10 mã
- [x] `DK001` — Quần tây nam Side tab (`output/DK001/01-anh-bia.png`)
- [x] `DK045` — Chân váy dài chấm bi (`output/DK045/01-anh-bia.png`)
- [x] `DK012` — Quần short nữ cạp cao (`output/DK012/01-anh-bia.png`)
- [x] `DK042` — Quần baggy nữ thu đông (`output/DK042/01-anh-bia.png`)

## Đã xong `scene-model.png` (chỉ còn thiếu ảnh Ghost + chạy `-ComposeOnly`) — 3/10 mã
- [ ] `DK020` — Quần suông nữ cạp chun: đã có `scene-model.png` + `ghost-den.png`, chỉ còn thiếu **`ghost-hong.png`**
- [ ] `DK008` — Quần nỉ 2 da cạp chun: đã có `scene-model.png`, còn thiếu **`ghost-den.png`**, **`ghost-trang.png`**
- [ ] `DK004` — Quần ống rộng kẻ sọc: đã có `scene-model.png`, còn thiếu **`ghost-nau.png`**, **`ghost-hong.png`**

## Chưa tạo ảnh (cần `scene-model.png` + 2 ghost mỗi mã) — 3/10 mã
- [ ] `DK027` — Quần ống rộng vải đũi (`scene-model.png`, `ghost-den.png`, `ghost-nau.png`)
- [ ] `DK028` — Chân váy thô kaki (`scene-model.png`, `ghost-den.png`, `ghost-xanh-than.png`)
- [ ] `DK015` — Quần Kaki ống suông tặng kèm đai lưng (`scene-model.png`, `ghost-den.png`, `ghost-trang-kem.png`)

## Ghi chú mở khóa quota để chạy nốt 6 mã còn lại
- **Codex CLI (ChatGPT Plus):** Hồi hạn mức vào `10/12/2026 14:50` (hoặc đổi sang tài khoản ChatGPT Plus/Pro khác trên máy).
- **Antigravity `image-generator`:** Hồi hạn mức sau ~47 giờ.
- Sau khi tạo đủ các file PNG còn thiếu, chỉ cần chạy 1 lệnh ghép hàng loạt:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1 -ComposeOnly
  ```
