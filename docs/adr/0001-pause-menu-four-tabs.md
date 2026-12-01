# ADR-0001: Menu tạm dừng 4 tab

- **Trạng thái:** Đã làm
- **Ngày:** 2026-12-01
- **Liên quan:** [design/inventory-skills-enemies.md](../design/inventory-skills-enemies.md) mục 6–7

## Bối cảnh

Cần chỗ xem túi, trang bị, kỹ năng và bản đồ. Game chơi đơn, có bàn phím và cảm ứng.

## Quyết định

Một màn tạm dừng với Nhân vật (ô trang bị + túi), Túi, Kỹ năng và Bản đồ. F3 bổ sung tab Cài đặt vào cùng màn. Tab mở, game dừng.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **A. Màn tạm dừng 4 tab** | Dễ điều hướng bằng bàn phím, không bị đánh khi mở túi | Ngắt nhịp chơi |
| B. Cửa sổ nổi, game vẫn chạy | Không ngắt nhịp | Phím điều khiển và menu tranh nhau, khó trên điện thoại |
| C. Tối giản | Ít việc | Thiếu so sánh trang bị |

## Hệ quả

Đổi trang bị luôn diễn ra khi game dừng, nên không cần xử lý đổi vũ khí giữa đòn (xem ADR-0002 về `swing`).
