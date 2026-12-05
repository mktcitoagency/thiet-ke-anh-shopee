# Ngữ cảnh dự án — ĐK Fashion Shopee Image Studio

Tài liệu này lưu toàn bộ ngữ cảnh, quy chuẩn và trạng thái công việc để bất kỳ ai (hoặc AI agent trên máy khác) mở thư mục lên đều có thể bàn giao và làm tiếp ngay.

---

## 1. Nhận diện thương hiệu & Tài nguyên chuẩn

- **Tên shop:** `ĐK Fashion` (slogan trên logo: `MẶC LÀ ĐẸP — CHỌN LÀ CHUẨN`)
- **Logo chính thức:** `references/logo-dk-fashion.png`
- **Mẫu nữ tham chiếu chính:** `references/mau-nu-ref-01.jpg` (dáng cao thanh thoát, tóc dài, tỷ lệ quần chạm mu bàn chân tự nhiên)
- **Ảnh ref bố cục bìa Shopee:** `references/mau-shopee-02-iris.jpg`
  - Chia 2 vùng trên khung vuông `1:1` (`2000 × 2000 px`):
    - **Cột trái (~35–40%):** Logo tròn `ĐK FASHION` → Tiêu đề ngắn gọn in đậm nổi bật (3–4 từ, **KHÔNG** dùng cụm 3 icon nổi bật) → Dòng `SIZE: S M L XL` → Khung trắng bo góc chứa ảnh ghost các màu bán thật + chấm tròn màu bên dưới.
    - **Cột phải (~60%):** Nền studio sáng tươi có họa tiết (phào chỉ / vòm màu / vệt nắng / gương / cây xanh) + 2 góc pose tự nhiên (**đằng trước + đằng sau**) phối phụ kiện phong cách (kính, mũ, túi xách, cầm điện thoại, tóc dài).

---

## 2. Quy trình 4 bước chuẩn (tránh sai form & nhăn mặt sau)

1. **Thu thập Brief thật (không tự bịa, không cào link Shopee bị CAPTCHA):**
   - Chủ shop copy mô tả/thông số từ Shopee theo mẫu `templates/MAU-YEU-CAU.md`: ảnh gốc, tên ngắn 3–4 từ, bảng size + chiều dài thật (cm), danh sách màu bán thực tế, **chi tiết mặt sau thật** (có túi hay trơn, cạp chun hay khóa).
2. **Tách ảnh Ghost từng màu (`prompts/03-agent-ghost-flatlay.md`):**
   - Mỗi màu bán thật tạo 1 ảnh phẳng thẳng thớm trên nền `#FAF7F3`.
3. **Dựng `Product Sheet` đa góc (`prompts/04-product-sheet.md`) — BẮT BUỘC trước khi cho mẫu mặc:**
   - Gồm 3 góc (`Front | 3/4 Side | Back`) khớp 100% chất liệu, màu sắc, tỷ lệ chiều dài (VD: `91 cm`) và mặt sau (VD: trơn không túi, cạp chun phẳng mịn không nhăn).
4. **Dựng cảnh mẫu nữ + Dàn chữ cuối `2000 × 2000 px`:**
   - Dùng `Product Sheet` + `references/mau-nu-ref-01.jpg` để tạo cảnh nền sáng + mẫu pose trước/sau (`prompts/02-agent-model-pose.md`, không để AI tự vẽ chữ).
   - Chạy `scripts/compose-cover.ps1` (Windows PowerShell + .NET `System.Drawing`, không cần cài thêm phần mềm) để ghép logo `ĐK FASHION`, tiêu đề tiếng Việt sắc nét, pill size, khung biến thể và chấm màu thành ảnh `2000 × 2000 px`.

---

## 3. Trạng thái sản phẩm đang làm (`quan-baggy-kaki`)

- **Ảnh gốc:** `input/quan-baggy-kaki-01.jpg`
- **Thông số đã xác nhận:**
  - Tiêu đề: `QUẦN BAGGY KAKI` (bỏ 3 icon nổi bật)
  - Size: `S, M, L, XL` — **chiều dài quần: 91 cm**
  - Màu sắc bán: **`Đen`** và **`Nâu`** (**đã bỏ màu trắng/kem**)
  - Chi tiết thật: cạp chun co giãn, dây rút kem mặt trước, đường may ly dọc giữa 2 ống trước, **mặt sau trơn không túi**, chất kaki đứng form không nhăn xấu.
- **Các file đã xuất tại `output/quan-baggy-kaki/`:**
  - Ghost từng màu: `ghost-den.jpg`, `ghost-nau.jpg`
  - Product Sheet chuẩn 91 cm: `product-sheet-den.jpg`, `product-sheet-nau.jpg`
  - 2 option ảnh bìa mới nhất dùng Product Sheet + `mau-nu-ref-01.jpg`:
    - `01-anh-bia-v2-opt1.png` (studio vòm cam đất + nắng xiên)
    - `01-anh-bia-v2-opt2.png` (studio phào chỉ Hàn Quốc + gương & cây xanh — mặt sau Nâu sạch 100%)
  - Các bản thử trước đó (giữ để đối chiếu): `01-anh-bia.png`, `01-anh-bia-opt2.png`, `01-anh-bia-opt3.png`
