# ĐK Fashion — Shopee Image Studio

Bộ dự án đóng gói đầy đủ tài nguyên, ngữ cảnh, prompt chuẩn và script dàn ảnh tự động để làm ảnh bán hàng Shopee (`1:1`, `2000 × 2000 px`) cho shop **ĐK Fashion**.

---

## Cấu trúc thư mục

- `CONTEXT.md`: Ngữ cảnh thương hiệu, quy trình 4 bước (`Product Sheet` → `Mẫu nữ` → `Dàn ảnh`), và trạng thái mã hàng đang làm.
- `TODO.md`: Danh sách việc tiếp theo cho người nhận bàn giao.
- `AGENTS.md`: Quy tắc bắt buộc cho AI agent khi tiếp nhận dự án.
- `references/`:
  - `logo-dk-fashion.png`: Logo tròn chính thức của shop `ĐK FASHION`.
  - `mau-nu-ref-01.jpg`: Ảnh mẫu nữ tham chiếu vóc dáng, gương mặt & tỷ lệ độ dài.
  - `mau-shopee-02-iris.jpg`, `mau-shopee-01.jpg`: Ảnh tham chiếu bố cục ảnh bìa Shopee.
- `input/`: Ảnh gốc sản phẩm thật (`quan-baggy-kaki-01.jpg`, ...).
- `prompts/`: Bộ prompt chuẩn cho từng bước (`Product Sheet`, `Model & Pose`, `Ghost / Flat-lay`).
- `scripts/compose-cover.ps1`: Script PowerShell (.NET `System.Drawing`, chạy sẵn trên Windows không cần cài thêm app) để ghép logo, tiêu đề tiếng Việt nét căng, size, khung biến thể và chấm màu thành ảnh `2000 × 2000 px`.
- `templates/`: Mẫu brief điền thông tin sản phẩm (`MAU-YEU-CAU.md`) và quy chuẩn thiết kế (`QUY-CHUAN-THIET-KE.md`).
- `output/`: Thành phẩm chia theo từng mã sản phẩm (`output/quan-baggy-kaki/...`).

---

## Cách dùng nhanh trên máy mới (sau khi nhận bàn giao)

### 1. Chạy script dàn ảnh bìa `2000 × 2000 px` (Windows)
Mở PowerShell trong thư mục dự án và chạy:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\compose-cover.ps1 `
  -ScenePath .\output\quan-baggy-kaki\scene-v2-opt2.jpg `
  -OutPath .\output\quan-baggy-kaki\01-anh-bia-final.png `
  -Title "QUẦN BAGGY KAKI" `
  -Sizes @("S","M","L","XL") `
  -VariantLabels @("Đen","Nâu") `
  -DotColorsHex @("#1A1A1C","#5E4D3C")
```

### 2. Làm tiếp với AI Agent (Antigravity / Claude / Codex...)
Mở thư mục `shopee-image-studio` trong công cụ AI trên máy mới và nhắn:
> *"Đọc `CONTEXT.md`, `AGENTS.md` và `TODO.md` rồi làm tiếp theo checklist."*

### 3. Đưa dự án lên GitHub để chia sẻ
1. Tạo 1 repository trống trên [github.com/new](https://github.com/new) (chọn **Private** nếu không muốn lộ ảnh nội bộ, không tích README/gitignore).
2. Chạy 2 lệnh sau trong thư mục `shopee-image-studio`:
   ```sh
   git remote add origin https://github.com/<USERNAME>/<TEN-REPO>.git
   git push -u origin main
   ```
3. Người nhận trên máy khác chỉ cần chạy `git clone https://github.com/<USERNAME>/<TEN-REPO>.git` là có đủ 100% file và lịch sử làm việc.
