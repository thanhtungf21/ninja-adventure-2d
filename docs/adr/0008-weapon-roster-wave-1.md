# ADR-0008: Sáu loại vũ khí, mỗi loại một bộ đòn

- **Trạng thái:** Chấp nhận (mô hình bản 2 duyệt 2026-12-01; câu hỏi 2–4 còn mở)
- **Ngày:** 2026-12-01 (sửa theo góp ý mô hình bản 1)
- **Liên quan:** [design/weapons.md](../design/weapons.md) mục 3–4 và 6.1, [design/weapon-quality.md](../design/weapon-quality.md), ADR-0011

## Bối cảnh

Bản đề xuất đầu có Côn, Song đoản, Đại đao, Quạt sắt. Chủ dự án duyệt mô hình bản 1 và yêu cầu: Song đoản thành Song đao, thêm Thương và Liềm, bỏ Quạt sắt. Kiếm Gỗ và Kiếm Tre cùng là "kiếm", Côn Tre và Côn Lim cùng là "côn": cùng loại thì cùng bộ đòn.

## Quyết định

- Sáu loại: **Kiếm, Côn, Song đao, Thương, Đại đao, Liềm**. Mỗi loại một `WeaponProfile` (chuỗi đòn, vùng đánh, hình vệt, `skill_scale`).
- Mỗi loại có ít nhất ba món: Thường, Tốt, Hiếm. Món chỉ khác công, màu vệt, bảng màu ảnh và hiệu ứng đặc biệt (ADR-0011).
- Thứ tự làm: Côn (W2), Song đao (W3), Thương (W5), Liềm (W6), Đại đao (W7). Côn trước vì chỉ đổi số và một ảnh.
- Bỏ: Quạt sắt, Liềm xích, cung làm đòn thường.
- Luật cân bằng ở design/weapons.md mục 4.3 phải giữ cho mọi loại mới.

## Ghi chú triển khai

- W2 (Côn) xong 2026-12-01: `items/data/profiles/staff.tres`, Côn Tre (Nấm thứ hai rơi), Côn Lim (Bọ gác cổng rơi). Nơi rơi là mặc định tạm, đổi được khi chốt câu hỏi 3.
- Vũ khí không phải kiếm dùng ảnh rời của `art/weapon_art.gd`, đặt tại `ActorArt.GRIPS` (idle, jump, wind, slash, guard); các pose khác ẩn vũ khí như kiếm trong atlas. Ảnh đè lên tay cho tới khi có lớp "tay trước" (ADR-0003).
- Luật cân bằng mục 4.3 được kiểm trong smoke test (`check_balance`) cho từng profile.

## Câu hỏi mở

1. Duyệt hình dáng trong mô hình bản 2 (bảng ở weapons.md mục 6.1).
2. Liềm cầm một hay hai?
3. Nơi lấy vũ khí: quái rơi, rương, hay rèn ở làng?
4. Có giới hạn loại vũ khí theo nhân vật không (ADR-0004)?

## Hệ quả

Mỗi món mới thêm vào `ItemDB`, trỏ tới profile của loại, có check cân bằng trong smoke test. Cần pose thân `thrust` cho Thương.
