# ADR-0003: Sprite nhân vật theo lớp, vũ khí rời có điểm nắm

- **Trạng thái:** Đề xuất
- **Ngày:** 2026-12-01
- **Liên quan:** [design/characters-equipment.md](../design/characters-equipment.md) mục 3.2–3.3 và 4, [skill ninja-art-production](../skills/ninja-art-production/SKILL.md)

## Bối cảnh

`art/forest_actors.png` vẽ thân, áo và kiếm gỗ liền một khối. Tháo kiếm phải cắt bằng đa giác, Kiếm Tre là vùng kiếm gỗ nhuộm màu, áo chỉ là một khóa áo 12×7 px. Không thể có vũ khí khác hình dáng.

## Quyết định

- Atlas thân **không cầm vũ khí**, thêm lớp "tay trước" cho pose có cầm.
- Mỗi khung có `FrameData`: `region`, `pivot`, `grip`, `grip_angle`, `weapon_behind`, `head`, `head_angle`, `front_hand`. Tập hợp thành `ActorSkin`.
- Mỗi vũ khí là **1 ảnh** quay sang phải có điểm nắm. Pose quyết định vị trí và góc.
- Thứ tự vẽ: vũ khí sau → thân → áo → nón → vũ khí trước → tay trước.
- Áo đổi bằng shader thay bảng màu trước; ảnh phủ theo pose chỉ dùng cho áo khác hình.
- Giữ cách vẽ `_draw()` hiện tại cho tới khi mỗi pose cần nhiều khung.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Lớp + điểm nắm** | Thêm vũ khí rẻ (1 ảnh); dùng chung vũ khí giữa nhân vật | Phải vẽ lại atlas thân; đo điểm nắm từng khung |
| Vẽ mỗi vũ khí trong mọi pose | Đẹp nhất | 8 khung × mỗi vũ khí × mỗi nhân vật |
| Giữ khối phẳng, cắt/nhuộm | Không vẽ lại | Không có vũ khí khác hình |

## Hệ quả

Rủi ro chính là atlas mới lệch dáng ảnh duyệt. Làm `idle` + `slash` trước, so với `art/forest_reference.png` rồi mới làm tiếp.
