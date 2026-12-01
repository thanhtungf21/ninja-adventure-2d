# ADR: bản ghi quyết định kiến trúc

Mỗi ADR ghi **một** quyết định: bối cảnh, lựa chọn, hệ quả. ADR không sửa nội dung sau khi đã `Chấp nhận`. Khi đổi ý, viết ADR mới và đổi trạng thái ADR cũ thành `Thay bởi ADR-xxxx`.

## Trạng thái

| Trạng thái | Nghĩa |
| --- | --- |
| Đề xuất | Đã phân tích, chờ chủ dự án chốt. Chưa được dựa vào để viết mã lớn |
| Chấp nhận | Đã chốt, mã mới phải theo |
| Đã làm | Chấp nhận và đã có trong mã |
| Thay bởi ADR-xxxx | Không còn hiệu lực |
| Bỏ | Đã cân nhắc và không làm |

## Danh sách

| Số | Tiêu đề | Trạng thái |
| --- | --- | --- |
| [0001](0001-pause-menu-four-tabs.md) | Menu tạm dừng 4 tab | Đã làm |
| [0002](0002-weapon-profile-resource.md) | Lối đánh của vũ khí là `WeaponProfile` | Đã làm |
| [0003](0003-layered-actor-sprites.md) | Sprite nhân vật theo lớp, vũ khí rời có điểm nắm | Đề xuất |
| [0004](0004-character-switch-at-checkpoint.md) | Đổi nhân vật tại đèn hồi sinh / làng | Đề xuất |
| [0005](0005-skill-scale-per-weapon.md) | Hệ số kỹ năng theo vũ khí | Đã làm |
| [0006](0006-per-entity-hitstop.md) | Hitstop theo từng đối tượng, không dừng cả game | Đã làm |
| [0007](0007-save-versioning-migration.md) | Lưu game có phiên bản và hàm chuyển đổi | Đề xuất |
| [0008](0008-weapon-roster-wave-1.md) | Sáu loại vũ khí, mỗi loại một bộ đòn | Chấp nhận |
| [0011](0011-weapon-quality-and-effects.md) | Phẩm chất và hiệu ứng đặc biệt cố định theo món | Chấp nhận (A) |
| [0009](0009-combo-chains.md) | Chuỗi đòn theo lần bấm, cho mọi vũ khí | Đã làm |
| [0010](0010-hit-feedback-material-particles.md) | Hiệu ứng trúng đòn: tia, hạt theo vật liệu, số sát thương | Đã làm |

## Mẫu

Chép [0000-template.md](0000-template.md), đặt số tiếp theo, thêm một dòng vào bảng trên.
