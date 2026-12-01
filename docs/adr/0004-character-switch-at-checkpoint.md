# ADR-0004: Đổi nhân vật tại đèn hồi sinh / làng

- **Trạng thái:** Đề xuất, chờ chủ dự án chốt 3 câu hỏi
- **Ngày:** 2026-12-01
- **Liên quan:** [design/characters-equipment.md](../design/characters-equipment.md) mục 3.5, ADR-0007

## Bối cảnh

"Nhân vật" chưa phải dữ liệu: chỉ số gốc nằm trong `CharacterStats`, kỹ năng trong `Ninja.SKILLS`, sprite trong `ActorArt`.

## Quyết định đề xuất

- `CharacterData` (`Resource`): chỉ số gốc, kỹ năng, loại vũ khí dùng được, `ActorSkin`, kích thước va chạm. `CharacterDB` tra theo ID.
- `Ninja` thành người chơi chung, nhận `apply_character(data)`.
- Chỉ đổi khi đứng ở đèn hồi sinh hoặc ở làng, không đổi trong trận.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Đổi tại đèn / làng** | Rủi ro thấp, không cân lại chuyển cảnh | Ít linh hoạt |
| Đổi tức thì trong trận | Lối chơi đội hình | Máu/mana riêng, khung bất tử, HUD cả đội, cân lại mọi đòn |
| Chỉ đổi ngoại hình | Rẻ nhất | Không có lối chơi mới |

## Câu hỏi mở

1. Trang bị dùng chung hay riêng? Đề xuất: túi chung, ô trang bị riêng.
2. Cấp và kỹ năng chung hay riêng? Đề xuất: cấp chung, cấp kỹ năng riêng.
3. Mở nhân vật mới bằng gì: nhiệm vụ khu hay NPC ở làng?

## Hệ quả

Cần lưu game v2 (ADR-0007).
