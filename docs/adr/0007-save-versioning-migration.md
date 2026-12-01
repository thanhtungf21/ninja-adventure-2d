# ADR-0007: Lưu game có phiên bản và hàm chuyển đổi

- **Trạng thái:** Đề xuất
- **Ngày:** 2026-12-01
- **Liên quan:** [design/characters-equipment.md](../design/characters-equipment.md) mục 3.6, `save/save_game.gd`

## Bối cảnh

`SaveGame.read()` bỏ cả file khi `version` khác `VERSION`. Mọi đổi cấu trúc save (nhân vật, roster, ngoại hình) sẽ xóa tiến trình người chơi.

## Quyết định đề xuất

- Tăng `VERSION` mỗi lần đổi cấu trúc. `read()` gọi lần lượt `migrate_v1()`, `migrate_v2()`… tới bản hiện tại thay vì bỏ file.
- Chỉ bỏ file khi phiên bản **mới hơn** bản game biết đọc.
- Mỗi hàm chuyển đổi có smoke test với một file save mẫu của phiên bản cũ.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Chuyển đổi tuần tự** | Không mất tiến trình | Mỗi bản cần một hàm và một mẫu test |
| Bỏ save khi khác bản (hiện tại) | Không tốn công | Mất tiến trình mỗi lần cập nhật |
| Đọc lỏng, thiếu trường thì dùng mặc định | Ít mã | Đổi tên hoặc gộp trường thì đọc sai mà không báo |

## Hệ quả

Làm trước hoặc cùng lúc với `CharacterData` (ADR-0004).
