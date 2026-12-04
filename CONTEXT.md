# Ngữ cảnh dự án — DK Fashion Shopee Image Studio

Tài liệu này lưu toàn bộ ngữ cảnh đã thống nhất để phiên làm việc sau có thể đọc và tiếp tục ngay không bị đứt mạch.

---

## 1. Thông tin thương hiệu & Định hướng thị giác

- **Tên shop / Logo trên ảnh:** `DK Fashion`
- **Ảnh tham chiếu chính (vibe & bố cục):** `references/mau-shopee-02-iris.jpg`
  - **Tông nền:** Kem / be ấm tối giản (`#F5EFEA` – `#EDE2D8`), có bóng lá đổ nhẹ ở góc trên trái và vòm cung (arch) + khối đá travertine bên phải.
  - **Cột trái (~42–44%):**
    1. Tên shop `DK Fashion` (màu nhấn cam đất/nâu ấm).
    2. Tiêu đề chính 2 dòng: Dòng 1 in đậm sans-serif + Dòng 2 chữ viết tay (script) mềm mại.
    3. **KHÔNG dùng cụm 3 icon tròn nổi bật** (đã thống nhất bỏ để bố cục thoáng và sạch hơn).
    4. Khung lưới ảnh ghost/trải phẳng các màu sản phẩm + dãy chấm tròn màu tương ứng bên dưới.
  - **Cột phải (~56–58%):** Người mẫu toàn thân mặc sản phẩm đứng nổi bật trên nền studio vòm cung, có bóng đổ chân thật.
- **Ảnh tham chiếu phụ:** `references/mau-shopee-01.jpg` (dùng khi cần biến thể bố cục khung đỏ đô + sọc chéo).

---

## 2. Quy ước Người mẫu cố định & Pose

- **Mẫu cố định của shop:** Tạo mới lưu tại `references/mau-co-dinh-dk.png` dựa theo vibe, vóc dáng, ánh sáng studio của `references/mau-shopee-02-iris.jpg`, có biến tấu nhẹ để tạo nét nhận diện riêng cho `DK Fashion` (ví dụ: đeo kính gọng mảnh thanh lịch, áo tối giản trung tính).
- **Quy tắc Pose cho các mã quần sau này:**
  - Mỗi mã quần tự đề xuất dáng đứng tôn form quần nhất (VD: quần suông ly dọc -> đứng nghiêng nhẹ hông / 1 tay bỏ túi tạo độ rũ ống; bước nhẹ khoe độ rộng gấu).
  - Nếu gặp kiểu dáng mới cần tham khảo pose, có thể dùng trình duyệt (`browser`) xem ảnh tham chiếu công khai rồi chốt pose trước khi chạy tạo ảnh.

---

## 3. Kiến trúc Pipeline 3 vai (Đã thống nhất)

1. **Agent 1 — Model & Pose:**
   - Đầu vào: `references/mau-co-dinh-dk.png` + `input/<ten-anh-goc>` + `references/mau-shopee-02-iris.jpg`.
   - Nhiệm vụ: Mặc **đúng chiếc quần thật** từ ảnh gốc lên người mẫu cố định theo dáng pose đề xuất, giữ nguyên 100% chi tiết (cạp, khuy, ly dọc, chất vải, màu sắc), đặt trong nền studio kem ấm.
2. **Agent 2 — Ghost / Flat-lay:**
   - Đầu vào: `input/<ten-anh-goc>`.
   - Nhiệm vụ: Tạo ảnh quần tách nền / ghost mannequin phẳng, thẳng thớm cho từng biến thể màu để đưa vào khung lưới bên trái dưới.
3. **Coordinator — Kiểm duyệt & Dàn ảnh bìa cuối (`2000 × 2000 px`):**
   - Kiểm tra độ trung thực giữa ảnh do Agent 1 & Agent 2 tạo ra so với `input/<ten-anh-goc>` (không mất khuy, không mất ly, không lệch màu).
   - **Ghép chữ & bố cục bằng code/Canvas** (không để AI vẽ chữ trực tiếp) để chữ `DK Fashion`, tiêu đề tiếng Việt có dấu, khung biến thể và chấm màu nét căng 100%.

---

## 4. Trạng thái sản phẩm đang làm dở (`quan-suong-ly-doc`)

- **Ảnh gốc hiện có:** `input/quan-ong-rong-01.jpg`
  - Mô tả thực tế: Quần dài ống rộng cạp cao, 1 khuy giữa tối màu, 2 đường ly dọc chạy suốt thân trước, màu ghi sáng / xám nhạt.
- **Thông tin đã chốt:**
  - Tên shop: `DK Fashion`
  - Bỏ cụm 3 icon nổi bật
  - Làm `01-anh-bia.png` trước
- **Thông tin còn chờ xác nhận từ anh:**
  1. Danh sách **màu sắc thực tế** của mã quần này (hiện mới có 1 màu ghi sáng; nếu có thêm màu khác cần gửi ảnh hoặc chốt tên màu).
  2. Chữ **tiêu đề chính** chốt cuối (đang đề xuất: `QUẦN SUÔNG TÂY` / `Ly dọc cạp cao`).
  3. Số lượng người mẫu trên cột phải (**1 mẫu** hay **2 mẫu** như ảnh ref).

---

## 5. Vấn đề kỹ thuật ở phiên trước (04/12/2026)

- Tool tạo ảnh tích hợp `image-generator` của Antigravity bị chạm quota (`HTTP 429 ResourceExhausted`, báo reset sau ~3h35m kể từ 17:01).
- Đã cài plugin **Gemini API** (`antigravity-plugins-official/plugin/gemini-api`) để sẵn sàng gọi thẳng `gemini-3-pro-image` (Nano Banana Pro) hoặc `gemini-nano-banana-2.1` khi có `GEMINI_API_KEY` trong `.env`.
