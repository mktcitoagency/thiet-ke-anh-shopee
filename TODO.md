# TODO — Tiếp tục làm ảnh Shopee DK Fashion

## Bước 0: Mở khóa tạo ảnh (chọn 1 trong 3 cách)
- [ ] **Cách A (Khuyên dùng):** Lấy `GEMINI_API_KEY` tại Google AI Studio và điền vào `.env` (copy từ `.env.example`) để gọi thẳng `gemini-3-pro-image` (Nano Banana Pro) hoặc `gemini-nano-banana-2.1`.
- [ ] **Cách B:** Chạy lại `image-generator` tích hợp của Antigravity sau khi quota hết hạn chờ 3h35m (sau ~20:37 ngày 04/12/2026).
- [ ] **Cách C:** Tự chạy các prompt trong thư mục `prompts/` trên Gemini Web (`gemini.google.com`) và lưu ảnh thô vào `references/` và `output/quan-suong-ly-doc/`.

---

## Bước 1: Chốt dữ liệu thật của mã quần `quan-suong-ly-doc`
- [ ] Xác nhận danh sách **biến thể màu sắc thực tế** (chỉ 1 màu Ghi sáng, hay có thêm Đen / Kem / Nâu...?).
- [ ] Gửi thêm ảnh các màu khác (nếu có).
- [ ] Chốt **tiêu đề chính** trên ảnh bìa (đề xuất: `QUẦN SUÔNG TÂY` + chữ viết tay `Ly dọc cạp cao`).
- [ ] Chốt số lượng người mẫu bên cột phải (**1 mẫu** hay **2 mẫu**).

---

## Bước 2: Tạo bộ tài nguyên nền tảng (Agent 1 & Agent 2)
- [ ] Tạo & duyệt **mẫu cố định DK Fashion** -> lưu tại `references/mau-co-dinh-dk.png` (dùng prompt `prompts/01-mau-co-dinh-dk.md`).
- [ ] Chạy **Agent 1 (Model & Pose)**: Mặc quần `input/quan-ong-rong-01.jpg` lên `references/mau-co-dinh-dk.png` -> lưu `output/quan-suong-ly-doc/model-pose-01.png` (dùng prompt `prompts/02-agent-model-pose.md`).
- [ ] Chạy **Agent 2 (Ghost / Flat-lay)**: Tạo ảnh quần ghost cho từng màu đã chốt -> lưu `output/quan-suong-ly-doc/ghost-<ten-mau>.png` (dùng prompt `prompts/03-agent-ghost-flatlay.md`).
- [ ] Đối chiếu 100% chi tiết thật: cạp cao 1 khuy giữa, 2 đường ly dọc trước, dáng suông rộng, tông màu đồng nhất giữa mẫu và ảnh ghost.

---

## Bước 3: Dàn ảnh bìa & bộ ảnh hoàn chỉnh (`2000 × 2000 px`)
- [ ] Dàn `output/quan-suong-ly-doc/01-anh-bia.png` (chữ `DK Fashion`, tiêu đề 2 dòng, khung biến thể + chấm màu, mẫu cột phải; **không** có 3 icon nổi bật).
- [ ] Kiểm tra hiển thị thu nhỏ trên màn hình điện thoại (Shopee mobile feed).
- [ ] Làm tiếp các ảnh còn lại nếu cần: `02-bien-the.png`, `03-chi-tiet.png`, `04-bang-size.png`, `noi-dung-da-dung.md`.

---

## Bước 4: Đẩy dự án lên GitHub
- [ ] Tạo repo trống trên GitHub (ví dụ `dk-fashion-shopee-studio`).
- [ ] Kết nối remote và đẩy nhánh `main`:
  ```sh
  git remote add origin <URL_REPO_GITHUB>
  git push -u origin main
  ```
