# TODO — Chạy đồng loạt 10 mã sản phẩm Shopee (Phương án 1)

## Bước 1: Chuẩn bị đầu vào (Chủ shop)
- [ ] Copy `.env.example` thành `.env` và điền `GEMINI_API_KEY` (từ Google AI Studio).
- [ ] Điền thông tin 10 mã sản phẩm vào `templates/MAU-NHAP-10-MA.md` (hoặc trực tiếp vào `products.json` theo mẫu `products.example.json`).
- [ ] Chép ảnh gốc từng mã vào `input/<ma-sp>/`.

## Bước 2: Chạy Batch Pipeline v2
- [ ] Chạy test thử 1 mã đầu tiên:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1 -OnlyId "ma-01-..."
  ```
- [ ] Kiểm tra kỹ ảnh xuất ra (`output/<ma-sp>/01-anh-bia.png`): đúng nền ref `mau-bia-chuan-dk.jpg`, đúng chi tiết & chiều dài quần, chữ rõ nét.
- [ ] Chạy toàn bộ 10 mã:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1
  ```
- [ ] *(Mẹo chỉnh nhanh chữ/size/vị trí không tốn API)*: Dùng cờ `-ComposeOnly`.

## Bước 3: Kiểm tra & Đồng bộ GitHub
- [ ] Duyệt đủ 10 ảnh bìa `2000 × 2000 px`.
- [ ] Chạy `git add .`, `git commit`, `git push` để đồng bộ lên `mktcitoagency/thiet-ke-anh-shopee`.
