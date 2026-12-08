# TODO — Lô 10 mã sản phẩm Shopee (ĐK Fashion)

## Đã hoàn thiện 10/10 ảnh bìa (`2000 × 2000 px`, đã duyệt trực quan)
- [x] `DK001` — Quần tây nam Side tab (`output/DK001/01-anh-bia.png`)
- [x] `DK045` — Chân váy dài chấm bi (`output/DK045/01-anh-bia.png`)
- [x] `DK012` — Quần short nữ cạp cao (`output/DK012/01-anh-bia.png`)
- [x] `DK042` — Quần baggy nữ thu đông (`output/DK042/01-anh-bia.png`)
- [x] `DK020` — Quần suông nữ cạp chun (`output/DK020/01-anh-bia.png`)
- [x] `DK008` — Quần nỉ 2 da cạp chun (`output/DK008/01-anh-bia.png`)
- [x] `DK004` — Quần ống rộng kẻ sọc (`output/DK004/01-anh-bia.png`)
- [x] `DK027` — Quần ống rộng vải đũi (`output/DK027/01-anh-bia.png`)
- [x] `DK028` — Chân váy thô kaki (`output/DK028/01-anh-bia.png`)
- [x] `DK015` — Quần Kaki ống suông (`output/DK015/01-anh-bia.png`)

## Sẵn sàng cho đợt hàng tiếp theo
- Điền mã mới vào `products.json`, bỏ ảnh vào `input/<MA>/source.webp`, chạy Codex CLI tạo `scene-model.png` + `ghost-*.png`, rồi chạy:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1 -ComposeOnly
  ```
