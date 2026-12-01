# ADR-0008: Vũ khí đợt 1: Côn và Song đoản

- **Trạng thái:** Đề xuất, chờ chủ dự án chốt
- **Ngày:** 2026-12-01
- **Liên quan:** [design/weapons.md](../design/weapons.md) mục 3–4

## Bối cảnh

Kiếm là mốc cân bằng. Cần thêm vũ khí có cảm giác đánh khác rõ mà không tốn nhiều công vẽ.

## Quyết định đề xuất

- Đợt 1: **Côn** (tầm xa, đẩy lùi, chậm) và **Song đoản** (nhanh, tầm ngắn, chuỗi 3 nhát).
- Đợt 2: Đại đao (phá giáp) và Quạt sắt (phản đòn) khi map có quái giáp hoặc quái đánh nhanh nhiều hơn.
- Bỏ: Thương (trùng Côn), Liềm xích (khó diễn bằng 1 ảnh), cung làm đòn thường (trùng Phi Tiêu).
- Luật cân bằng ở design/weapons.md mục 4.3 phải giữ cho mọi vũ khí mới.

## Câu hỏi mở

1. Đổi Côn thành Thương (đâm thay vì quét)?
2. Có giới hạn loại vũ khí theo nhân vật không?
3. Nơi lấy vũ khí: quái rơi, rương, hay rèn ở làng?

## Hệ quả

Mỗi món mới thêm vào `ItemDB`, có profile riêng và check cân bằng trong smoke test.
