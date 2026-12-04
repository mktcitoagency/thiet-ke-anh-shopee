# DK Fashion — Shopee Image Studio

Không gian làm việc chuẩn hóa để sản xuất bộ ảnh sản phẩm Shopee (`1:1`, `2000 × 2000 px`) cho **DK Fashion** từ ảnh chụp sản phẩm gốc.

## Cấu trúc thư mục

- `CONTEXT.md`: Ngữ cảnh thương hiệu, định hướng bố cục, pipeline 3 vai và trạng thái sản phẩm hiện tại.
- `TODO.md`: Danh sách việc cần làm tiếp theo để nối lại phiên làm việc tức thì.
- `AGENTS.md`: Quy tắc bắt buộc cho AI agent khi xử lý ảnh sản phẩm.
- `input/`: Ảnh gốc sản phẩm thực tế do anh cung cấp (`quan-ong-rong-01.jpg`, ...).
- `references/`: Ảnh ref bố cục (`mau-shopee-02-iris.jpg`, `mau-shopee-01.jpg`) và ảnh người mẫu cố định (`mau-co-dinh-dk.png`).
- `prompts/`: Bộ prompt chuẩn dùng cho Nano Banana / Gemini API / Gemini Web để tạo mẫu cố định, try-on và ghost flat-lay.
- `templates/`: Mẫu brief yêu cầu (`MAU-YEU-CAU.md`) và quy chuẩn thiết kế (`QUY-CHUAN-THIET-KE.md`).
- `output/`: Ảnh hoàn thiện chia theo từng mã sản phẩm (`output/<ten-san-pham>/01-anh-bia.png`, ...).

## Cách tiếp tục nhanh ở phiên sau

1. Mở dự án và nhắc agent đọc `CONTEXT.md` + `TODO.md`.
2. Nếu dùng Gemini API trực tiếp (`gemini-3-pro-image` / `gemini-nano-banana-2.1`), sao chép `.env.example` thành `.env` và điền `GEMINI_API_KEY`.
3. Xác nhận danh sách màu thực tế và tiêu đề để xuất `output/quan-suong-ly-doc/01-anh-bia.png`.
