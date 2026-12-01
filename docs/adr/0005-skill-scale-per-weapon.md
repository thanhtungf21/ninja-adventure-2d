# ADR-0005: Hệ số kỹ năng theo vũ khí

- **Trạng thái:** Đã làm
- **Ngày:** 2026-12-01
- **Liên quan:** [design/weapons.md](../design/weapons.md) mục 4.2

## Bối cảnh

Sát thương kỹ năng = `công × multiplier + flat`. Vũ khí nhanh có công thấp, vũ khí nặng có công cao. Không chỉnh thì Chém Xoáy của Đại đao gây 30, của Song đoản 12: vũ khí quyết định sức mạnh kỹ năng.

## Quyết định

`WeaponProfile.skill_scale` nhân vào công khi tính sát thương kỹ năng (`Ninja.skill_damage`). Kiếm 1.0. Đề xuất: Côn 0.95, Song đoản 1.4, Đại đao 0.5, Quạt sắt 1.2, để Chém Xoáy cấp 1 nằm trong 13–18.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Hệ số theo profile** | Một trường, chỉnh trong editor | Người chơi không thấy trực tiếp; cần ghi trong mô tả món |
| Kỹ năng dùng công gốc, bỏ qua vũ khí | Đơn giản | Đổi vũ khí tốt không làm kỹ năng mạnh hơn, trái với thiết kế cũ |
| Kỹ năng theo DPS của vũ khí | Chính xác | Khó hiểu, khó chỉnh |

## Hệ quả

Smoke test kiểm `skill_scale` 1.0 giữ nguyên sát thương và 1.4 nhân đúng.
