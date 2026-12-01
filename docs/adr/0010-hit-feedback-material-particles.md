# ADR-0010: Hiệu ứng trúng đòn: tia, hạt theo vật liệu, số sát thương

- **Trạng thái:** Đã làm (chủ dự án chọn phương án B, 2026-12-01)
- **Ngày:** 2026-12-01
- **Liên quan:** [design/combat-feel.md](../design/combat-feel.md) mục 4 và 7

## Bối cảnh

Trúng đòn chỉ có nháy sáng quái. Người chơi không thấy sát thương, khó thấy trúng trên màn nhỏ. Được yêu cầu hiệu ứng "bắn máu" kiểu game ninja 2D.

## Quyết định đề xuất

- `combat/impact_fx.gd` vẽ bằng `_draw()`: tia trúng 0.10s, hạt văng có trọng lực 0.35–0.5s, số sát thương bay lên 0.5s. Tối đa 96 hạt.
- Màu hạt theo vật liệu của quái (`EnemyData.hit_colors`): nấm đỏ cam/kem, bọ nâu/hổ phách. Người chơi bị trúng: giọt đỏ sẫm.
- Tùy chọn: màu vật liệu (mặc định) / máu đỏ / tắt hạt; bật/tắt số sát thương (`GameFeel`).
- Không dùng `GPUParticles2D` (bản web dùng renderer Compatibility).

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| A. Tia + số | Rẻ | Thiếu cảm giác "tóe" |
| **B. A + hạt theo vật liệu + tùy chọn** | Đọc được vật liệu quái; hợp phong cách rừng; có máu đỏ cho ai muốn | ~1–1.5 ngày |
| C. Máu đỏ mọi quái, vết đọng | Giống phong cách game ninja cũ | Nấm/bọ chảy máu lạ; độ tuổi; che địa hình |

## Ghi chú triển khai

- `combat/impact_fx.gd` (`ImpactFx`), tạo trong `forest.gd`, nhận tín hiệu `Ninja.struck` và `Ninja.hurt`. Phi Tiêu cũng báo trúng (khựng quái, không khựng người ném).
- Khác thiết kế sau khi chụp trong bản chạy: hạt 3–4 px và tia 12–20 px (bản 2–3 px gần như không thấy ở zoom 1.5); số của người chơi cũng bay **lên**, đặt trên đầu (bay xuống thì đè mặt Ninja); số mới xếp chồng lên trên số cũ đang hiện; đòn kết dùng màu `Palette.XP`, số kỹ năng dùng `Palette.MANA`.
- F3 đưa `GameFeel.particles`, `damage_numbers` và `blood_style` vào tab Cài đặt cùng rung và khựng.

## Hệ quả

Hạt và số vẫn chạy trong lúc hitstop. Lớp vẽ trên quái, dưới HUD, không che dấu báo đòn.
