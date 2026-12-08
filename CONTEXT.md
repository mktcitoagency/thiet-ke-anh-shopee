# Ngữ cảnh dự án — ĐK Fashion Shopee Image Studio (Batch Pipeline v2)

## 1. Master Reference BẮT BUỘC GIỮ NGUYÊN PHÔNG NỀN

- **Mẫu chuẩn duy nhất (`masterRef`):** `references/mau-bia-chuan-dk.jpg`
  - **Quy tắc khóa phông nền:** KHÔNG sáng tạo hoặc đổi phông nền khác. Toàn bộ 10 mã sản phẩm (và các đợt hàng sau) giữ nguyên bối cảnh:
    - Nửa trái (~48%): Rèm vải voan kem rủ mềm mại (`#FAF4EC`–`#F3E7D8`).
    - Nửa phải (~52%): Hiên nắng ấm, bậc đá sáng, khung cửa sổ gỗ, chậu hoa hồng nhỏ và cây xanh.
  - **Cấu trúc cột trái (dàn bằng code `2000 × 2000 px`):**
    1. Logo tròn `ĐK FASHION` (`references/logo-dk-fashion.png`)
    2. Tiêu đề in hoa nghiêng đậm (`QUẦN BAGGY KAKI`, ...)
    3. Ảnh ghost các màu bán thật xếp trực tiếp không khung hộp + bóng đổ mềm dưới gấu
    4. Dãy pill Size **nền nâu chữ trắng** (`S`, `M`, `L`, `XL`, ...)
  - **Cột phải:** 1 mẫu nữ toàn thân mặc đúng sản phẩm thật (giữ chuẩn độ dài cm & chi tiết cạp/dây/ly/túi), linh hoạt đổi dáng pose & phụ kiện (mũ, kính, túi tote/xách, áo phối, cầm điện thoại...).

---

## 2. Techstack & Pipeline chạy hàng loạt (Phương án 1)

- **Gọi AI tạo ảnh hàng loạt:** `scripts/generate-batch.ps1` gọi trực tiếp Gemini Interactions API (`Api-Revision: 2026-05-20`, model `gemini-3-pro-image` hoặc `gemini-nano-banana-2.1`) bằng `GEMINI_API_KEY` trong `.env`.
- **Dàn layout `2000 × 2000 px` không cần cài thêm app:** `scripts/compose-cover.ps1` (PowerShell + .NET `System.Drawing`).
- **Tệp nhập liệu đầu vào:** `products.json` (copy từ `products.example.json`) hoặc điền bảng `templates/MAU-NHAP-10-MA.md`.

---

## 3. Trạng thái hiện tại (08/12/2026)

- Đã cài đặt xong toàn bộ **Batch Pipeline v2** (`scripts/generate-batch.ps1`, `scripts/compose-cover.ps1`, `products.example.json`, `templates/MAU-NHAP-10-MA.md`).
- Đang chờ chủ shop cung cấp:
  1. `GEMINI_API_KEY` điền vào `.env` (hoặc chạy theo đợt nếu dùng Antigravity).
  2. Ảnh gốc + bảng thông tin 10 mã sản phẩm để chạy xuất đồng loạt `output/<ma-sp>/01-anh-bia.png`.
