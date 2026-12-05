# Prompt 02: Agent Model & Pose — Mặc sản phẩm từ Product Sheet lên mẫu nữ

- **Ảnh đầu vào đính kèm:**
  1. `references/mau-nu-ref-01.jpg` (tham chiếu vóc dáng, gương mặt & tỷ lệ độ dài)
  2. `output/<ten-san-pham>/product-sheet-<mau-1>.jpg` (Product Sheet đã duyệt)
  3. `output/<ten-san-pham>/product-sheet-<mau-2>.jpg` (nếu có 2 màu)
- **File lưu kết quả:** `output/<ten-san-pham>/scene-<option>.jpg`

## Prompt mẫu

```text
Generate a bright, fresh 1:1 studio fashion lookbook photograph featuring TWO natural poses (Front View + Smooth Back View) inspired by the female model look and full-length proportions in the first reference image (mau-nu-ref-01.jpg).

She MUST wear the exact wide trousers defined in the attached Product Reference Sheet(s):

CRITICAL FIT & PRODUCT FIDELITY RULES:
1. Exact Length Proportion: Match the real garment length ([VD: 91 cm full-length]) — trouser hems must fall down cleanly to cover ankles and graze/rest lightly on top of the shoes (NOT short or mid-calf).
2. Back View Fidelity: Follow the back panel of the Product Sheet strictly — [VD: NO back pockets, neat gathered elastic waistband, smooth crisp structured kaki fabric with NO ugly wrinkles behind thighs/knees].
3. Front View Fidelity: Exact waistband, drawstring/button, front pintucks/seams, and fabric texture.
4. Natural Stylish Poses & Accessories (on the right ~58%):
   - Pose A (Front view, color 1): Long flowing hair, stylish accessories (sunglasses or thin eyeglasses, trendy cap/bucket hat, chic handbag, casually holding a smartphone), relaxed natural stance.
   - Pose B (3/4-back view looking gracefully over shoulder, color 2): Long dark hair, trendy sunglasses/cap, minimalist shoulder bag, tall natural posture showing clean back drape.
5. Bright Patterned Studio Background: [MÔ TẢ PHÔNG NỀN SÁNG TƯƠI, VD: sunlit Korean boutique wall with warm cream/butter molding, fluted texture, indoor mirror & greenery, sunlight streaks on wood floor]. Leave clean open space on the LEFT ~40% for logo, title, size pills, and variant box.
6. STRICTLY NO text, NO logos, NO arrows, NO collage frames, NO UI overlays.
```
