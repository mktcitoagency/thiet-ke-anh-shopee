# Prompt 04: Dựng Product Reference Sheet đa góc (BẮT BUỘC làm trước khi cho mẫu mặc)

- **Ảnh đầu vào đính kèm:**
  1. `output/<ten-san-pham>/ghost-<mau>.jpg` (nếu đã tách riêng từng màu)
  2. `input/<anh-goc>`
- **File lưu kết quả:** `output/<ten-san-pham>/product-sheet-<mau>.jpg`

> Luôn xác nhận **chi tiết mặt sau** và **chiều dài thật (cm)** từ chủ shop trước khi chạy prompt này.

## Prompt mẫu (thay phần `[...]` theo từng mã)

```text
Create a clean, ultra-consistent multi-angle fashion Product Reference Sheet (3 vertical panels side-by-side on a solid #FAF7F3 light cream studio background: Front View | 3/4 Side View | Back View) for ONLY the [TÊN MÀU] [TÊN SẢN PHẨM] shown in the attached product image(s).

STRICT SPECIFICATIONS FOR ALL 3 ANGLES:
- Exact Length & Proportion: [CHIỀU DÀI THẬT, VD: 91 cm full-length wide-leg baggy fit, NOT cropped or short], roomy through hips and thighs, clean straight hem.
- Front View (Left panel): Preserve 100% of real front details — [CHI TIẾT MẶT TRƯỚC, VD: elastic gathered waistband, cream/beige drawstring, two crisp vertical front pintuck seams, side pockets].
- 3/4 Side View (Center panel): Shows the generous wide volume, clean side seam, and structured [CHẤT LIỆU, VD: matte kaki cotton] drape.
- Back View (Right panel): [CHI TIẾT MẶT SAU THẬT, VD: COMPLETELY NO BACK POCKETS (smooth pocketless back), neat gathered elastic waistband, smooth crisp structured fabric falling cleanly with NO ugly wrinkles or messy bunching].
- Identical color and woven fabric texture across all 3 views.
- Clean ghost-mannequin / flat studio presentation, NO human model, NO text labels, NO borders or boxes.
```
