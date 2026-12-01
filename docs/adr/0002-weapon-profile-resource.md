# ADR-0002: Lối đánh của vũ khí là `WeaponProfile`

- **Trạng thái:** Đã làm (commit `d192c8e`)
- **Ngày:** 2026-12-01
- **Liên quan:** [design/weapons.md](../design/weapons.md), [design/characters-equipment.md](../design/characters-equipment.md) mục 3.1

## Bối cảnh

Thời gian đòn, vùng đánh, tầm và đẩy lùi là hằng `ATTACK_*` trong `Ninja`. Mọi vũ khí đánh giống nhau, chỉ khác số công. Không thể làm côn, dao hay đại đao.

## Quyết định

- `items/weapon_profile.gd` (`WeaponProfile`, `Resource`) giữ mọi thông số của đòn thường. Tài nguyên ở `items/data/profiles/`.
- `ItemData.weapon` trỏ tới profile. Nhiều món cùng loại dùng chung một profile (Kiếm Gỗ và Kiếm Tre dùng `sword.tres`). Bậc vũ khí chỉ đổi `attack` và màu.
- Ô vũ khí trống hoặc món không có profile dùng `unarmed.tres`.
- `Ninja.swing` chốt profile lúc bắt đầu đòn. Đổi vũ khí giữa chừng không đổi nhát chém đang dở.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Resource riêng, nhiều món dùng chung** | Thêm món cùng loại không cần mã; chỉnh số trong editor | Thêm một loại file |
| Trường thời gian/tầm đặt thẳng trong `ItemData` | Ít file | Lặp số ở mọi món cùng loại; `ItemData` phình với trường chỉ dùng cho vũ khí |
| Lớp con GDScript cho từng loại vũ khí | Hành vi tùy ý | Khó chỉnh số, khó kiểm thử, dễ trùng mã |

## Hệ quả

- Thêm trường mới vào profile phải điền vào **mọi** file `.tres` nếu mặc định không đúng.
- Smoke test kiểm thông số kiếm không đổi (`test_weapon_profile`).
