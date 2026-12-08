# ĐK Fashion — Shopee Image Studio (Batch Pipeline v2)

Hệ thống sản xuất đồng loạt ảnh bìa Shopee `1:1` (`2000 × 2000 px`) cho **ĐK Fashion**, chuẩn hóa theo mẫu `references/mau-bia-chuan-dk.jpg`.

## Điểm nổi bật của Batch Pipeline v2

- **Khóa chặt phông nền chuẩn:** Giữ nguyên nền rèm voan kem + hiên nắng từ `references/mau-bia-chuan-dk.jpg`, không tự ý đổi background giữa các mã.
- **Chạy hàng loạt từ 1 file `products.json`:** Đọc danh sách nhiều mã sản phẩm, gọi Gemini API (`gemini-3-pro-image` / `gemini-nano-banana-2.1`) tạo ghost + `Product Sheet` + mẫu nữ đổi pose/phụ kiện, rồi tự dàn trang `2000 × 2000 px`.
- **Không cần cài Python hay Node.js trên Windows:** Chạy thuần bằng PowerShell + .NET `System.Drawing`.

## Cách chạy nhanh cho 10 mã (hoặc đợt hàng mới)

1. Copy `.env.example` thành `.env` và điền `GEMINI_API_KEY`.
2. Copy `products.example.json` thành `products.json`, điền danh sách các mã sản phẩm và đặt ảnh gốc vào `input/`.
3. Chạy thử 1 mã hoặc chạy cả lô:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1 -OnlyId "ma-01-quan-baggy-kaki"
   powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1
   ```
4. Nếu chỉ cần sửa tiêu đề, size hoặc ghép lại ảnh từ tài nguyên đã tạo (0 tốn API):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\generate-batch.ps1 -ComposeOnly
   ```
