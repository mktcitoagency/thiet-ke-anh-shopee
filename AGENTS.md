# Hướng dẫn làm việc trong dự án

Mục tiêu của dự án là tạo bộ ảnh bán hàng Shopee cho shop **DK Fashion** từ ảnh sản phẩm thật do người dùng cung cấp.

Trước khi bắt đầu phiên mới, luôn đọc thêm:
- [CONTEXT.md](./CONTEXT.md) để nắm ngữ cảnh thương hiệu, mẫu cố định và pipeline đã chốt.
- [TODO.md](./TODO.md) để biết bước tiếp theo đang làm dở.

## Nguyên tắc bắt buộc

- Xem ảnh tham chiếu (`references/mau-shopee-02-iris.jpg`, `references/mau-shopee-01.jpg`) như gợi ý thị giác, không sao chép nội dung sản phẩm/giá/size từ ảnh mẫu.
- Giữ đúng hình dáng, màu sắc, chất liệu, khuy, đường ly, logo, nhãn và chi tiết thật của sản phẩm từ `input/`. Không tự bịa màu sắc, tính năng, chứng nhận, giá, ưu đãi hoặc thông số.
- Nếu thiếu dữ kiện có thể làm ảnh sai (như danh sách màu, size, tên sản phẩm), hỏi ngắn gọn trước khi xuất bản cuối.
- Ưu tiên bố cục rõ trên màn hình điện thoại: sản phẩm là điểm nhìn chính, chữ ngắn, tương phản cao, khoảng thở tốt.
- Mặc định thiết kế ảnh vuông `1:1` (`2000 × 2000 px`); chỉ đổi tỷ lệ khi người dùng yêu cầu.
- **Bố cục bìa chuẩn DK Fashion:** Theo vibe `references/mau-shopee-02-iris.jpg` nhưng **không** chèn cụm 3 icon điểm nổi bật; dùng mẫu cố định tại `references/mau-co-dinh-dk.png` (khi đã tạo) và tự đề xuất pose phù hợp với từng dáng quần.
- **Văn bản tiếng Việt:** Không để AI tạo chữ trực tiếp lên ảnh cuối nếu dễ sai dấu/nhòe; dàn chữ cuối (`DK Fashion`, tiêu đề, thông số) bằng công cụ render chính xác và kiểm tra dấu trước khi bàn giao.

## Quy trình 3 vai (khi tạo ảnh mới)

1. **Agent 1 (Model & Pose):** Mặc sản phẩm từ `input/` lên mẫu cố định `references/mau-co-dinh-dk.png` trong studio kem ấm.
2. **Agent 2 (Ghost / Flat-lay):** Tách/dựng ảnh sản phẩm phẳng cho từng biến thể màu đã xác nhận.
3. **Coordinator (QA & Compositor):** Kiểm tra độ chuẩn xác chi tiết + đồng nhất màu giữa Agent 1 & Agent 2, sau đó dàn bản cuối `2000 × 2000 px`.

## Bàn giao

- Lưu ảnh theo `output/<ten-san-pham>/01-anh-bia.png`, `02-bien-the.png`, `03-chi-tiet.png`, `04-bang-size.png`, ...
- Kèm một tệp `noi-dung-da-dung.md` nếu bộ ảnh có nhiều thông tin hoặc nhiều phiên bản.
