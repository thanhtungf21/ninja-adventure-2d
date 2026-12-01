# ADR-0006: Hitstop theo từng đối tượng, không dừng cả game

- **Trạng thái:** Đã làm
- **Ngày:** 2026-12-01
- **Liên quan:** [design/combat-feel.md](../design/combat-feel.md) mục 3

## Bối cảnh

Đòn trúng thiếu cảm giác nặng. Hitstop (khựng hình vài khung khi trúng) là kỹ thuật chuẩn của game hành động.

## Quyết định

- `Ninja.hitstop` và `Enemy.hitstop` đếm ngược; còn đếm thì bỏ qua cập nhật vật lý. Chỉ người đánh và quái bị trúng khựng; quái khác, HUD, camera vẫn chạy.
- Thời lượng lấy từ `WeaponProfile.hitstop` (kiếm 0.04s). Đòn hạ quái ×1.75 và rung màn 2 px. Kỹ năng chém 0.03s.
- Phím nhảy và chém bấm trong lúc khựng được giữ lại (`attack_buffer`, `jump_buffer`).
- `GameFeel.hitstop` và `GameFeel.screen_shake` (`combat/game_feel.gd`) tắt được, chuẩn bị cho mục cài đặt.
- Rung màn dùng `Camera2D.offset` với bộ sinh số ngẫu nhiên riêng để không làm lệch tỉ lệ rơi đồ đã gieo hạt.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **Đếm theo đối tượng** | Không dừng HUD, âm thanh, quái khác; kiểm thử được | Mỗi đối tượng cần biến đếm |
| `Engine.time_scale = 0` | Một dòng | Dừng cả game, cả bộ đếm thời gian; dễ kẹt nếu quên trả lại |
| Chỉ làm chậm hoạt ảnh | Nhẹ nhàng | Hình vẽ bằng mã không có hoạt ảnh để làm chậm |

## Hệ quả

Hitbox của người chơi vẫn bật trong lúc khựng (`Hitbox` chạy riêng) nên quái khác đi vào vẫn trúng; `_struck` chặn đánh trúng hai lần. Smoke test `test_game_feel` kiểm khựng, hết khựng, khựng dài khi hạ quái, rung khi hạ quái, tắt được.
