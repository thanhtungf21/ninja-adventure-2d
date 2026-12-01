# ADR-0009: Chuỗi đòn theo lần bấm, cho mọi vũ khí

- **Trạng thái:** Đã làm (chủ dự án chọn phương án A, 2026-12-01)
- **Ngày:** 2026-12-01
- **Liên quan:** [design/combat-feel.md](../design/combat-feel.md) mục 2 và 7

## Bối cảnh

Chém liên tục chỉ lặp một nhát. Song đoản đã cần chuỗi 3 nhát (weapons.md). Nếu làm chuỗi thì nên có một mô hình chung.

## Quyết định đề xuất

- `ComboStep` (`Resource`) cho từng bước; `WeaponProfile.steps` + `combo_window` (0.25s).
- Tiến chuỗi **theo lần bấm**, không theo trúng. Nghe phím từ `active_from` của bước hiện tại, chạy bước kế khi bước hiện tại hết hồi đòn.
- Mọi vũ khí: Kiếm 3, Côn 2, Song đoản 3, Đại đao 1, Quạt 2. DPS chuỗi giữ gần DPS đánh đơn.
- Giữ `stagger_grace` để chuỗi không khóa chết quái.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Mọi vũ khí, theo lần bấm** | Kiếm mặc định có nhịp; một mô hình chung | Phải chuyển thông số profile vào `steps[0]` |
| Chỉ Song đoản | Ít việc | Kiếm vẫn đơn điệu; hai đường mã cho đòn thường |
| Tiến khi trúng | Thưởng đánh chính xác | Khó đoán, phạt người mới |

## Ghi chú triển khai

- `items/combo_step.gd`, `WeaponProfile.steps`, `combo_window`. Thông số đòn cũ của profile chuyển vào `steps[0]`.
- `Ninja`: `combo_index`, `combo_next`, `combo_timer`, `combo_queued`; `_finish_swing()` mở cửa sổ nối, `_break_combo()` khi bị trúng, đỡ, lướt, dùng kỹ năng, hồi sinh.
- Kiếm 3 bước, bước 2 dùng pose `guard` (kiếm dựng) làm đòn hất lên; bước 3 lao 6 px, vệt CHOP.
- Chưa có test "nấm không bị khóa chết": Nấm 20 máu chết sau 2 nhát kiếm nên không thể bị chuỗi giữ choáng. Viết test này khi có quái nhiều máu, poise 0.

## Hệ quả

Smoke test: chuỗi đúng thứ tự, về bước 1 khi bấm muộn, đòn kết đúng hệ số, nấm vẫn ra được đòn khi bị chém 2 chuỗi liền.
