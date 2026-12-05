# Hướng dẫn làm việc trong dự án (ĐK Fashion)

Mục tiêu của dự án là tạo bộ ảnh bán hàng Shopee (`1:1`, `2000 × 2000 px`) cho **ĐK Fashion** từ ảnh sản phẩm thật.

Trước khi bắt đầu phiên mới, luôn đọc:
- [CONTEXT.md](./CONTEXT.md) để nắm nhận diện thương hiệu, mẫu nữ tham chiếu và quy trình 4 bước.
- [TODO.md](./TODO.md) để biết công việc đang làm dở.

## Nguyên tắc bắt buộc

- Xem ảnh tham chiếu (`references/mau-shopee-02-iris.jpg`, `references/mau-nu-ref-01.jpg`) như gợi ý bố cục và thần thái; không tự bịa chi tiết sản phẩm, màu sắc, size, giá hoặc thông số từ ảnh mẫu.
- Luôn xác nhận **chiều dài thật (cm)**, **danh sách màu bán**, **bảng size**, và **chi tiết mặt sau thật** (có túi sau hay trơn, cạp chun hay khóa) trước khi dựng `Product Sheet`.
- **Luôn dựng `Product Sheet` 3 góc (`prompts/04-product-sheet.md`) trước khi cho mẫu nữ mặc**, đảm bảo mặt trước, mặt sau và chất liệu khớp nhau ở mọi góc, không bị nhăn xấu hay lệch độ dài.
- Không cào link Shopee khi bị chặn đăng nhập/CAPTCHA; yêu cầu chủ shop dán trực tiếp thông tin sản phẩm theo `templates/MAU-YEU-CAU.md`.
- **Bố cục bìa chuẩn ĐK Fashion:**
  - Dùng logo `references/logo-dk-fashion.png`.
  - Tiêu đề ngắn gọn 3–4 từ in đậm nổi bật (**không** chèn cụm 3 icon nổi bật).
  - Cột phải là mẫu nữ phối đồ thời trang (kính, mũ, túi xách, tóc dài, cầm điện thoại) đứng trên nền studio sáng tươi có họa tiết, đủ góc trước + sau khi cần.
- **Văn bản tiếng Việt:** Dùng `scripts/compose-cover.ps1` (hoặc công cụ dựng chữ vector/Canvas tương đương) để ghép logo, tiêu đề, size và chấm màu lên ảnh nền cuối; luôn mở ảnh đã xuất để kiểm tra chính tả, dấu tiếng Việt và tỷ lệ trước khi bàn giao.

## Bàn giao

- Lưu ảnh vào `output/<ten-san-pham>/01-anh-bia*.png`, `02-bien-the.png`, `03-chi-tiet.png`, `04-bang-size.png`.
- Kèm tệp `noi-dung-da-dung.md` ghi rõ các thông số và tài nguyên đã dùng.
