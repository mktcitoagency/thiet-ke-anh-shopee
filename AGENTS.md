# Hướng dẫn làm việc trong dự án (ĐK Fashion)

Trước khi bắt đầu phiên mới, luôn đọc [CONTEXT.md](./CONTEXT.md) và [TODO.md](./TODO.md).

## Nguyên tắc bắt buộc

- **Khóa phông nền theo mẫu chuẩn:** Toàn bộ ảnh bìa dùng chung phông nền từ `references/mau-bia-chuan-dk.jpg` (rèm voan kem bên trái + hiên nắng bậc đá, cửa sổ gỗ, hoa hồng & cây xanh bên phải). **Không sáng tạo hay thay đổi phông nền khác.**
- **Giữ trung thực 100% sản phẩm thật:** Bảo toàn đúng kiểu cạp, dây rút/khuy, đường ly, túi trước/sau, chất liệu, màu sắc và chiều dài thật (cm) từ `input/`. Không tự bịa màu, size hoặc thông số.
- **Dựng `Product Sheet` trước khi mặc lên mẫu** (đối với mã có yêu cầu độ dài/chi tiết mặt sau phức tạp) để giữ form chuẩn xác.
- **Bố cục cột trái chuẩn (`scripts/compose-cover.ps1`):** Logo `ĐK FASHION` → Tiêu đề in hoa nghiêng đậm → Ghost không khung hộp có bóng đổ mềm → Dãy pill Size nền nâu chữ trắng (`S`, `M`, `L`, `XL`).
- **Mẫu nữ cột phải:** Linh hoạt đổi tư thế pose và phụ kiện (mũ, kính, túi tote/xách, áo phối, cầm điện thoại...) sao cho tự nhiên, hợp với từng mã quần/áo.
- **Văn bản tiếng Việt:** Luôn render bằng `scripts/compose-cover.ps1` và kiểm tra trực quan file `2000 × 2000 px` cuối cùng trước khi bàn giao.
