# ADR-0011: Phẩm chất và hiệu ứng đặc biệt cố định theo món

- **Trạng thái:** Chấp nhận — phương án A (2026-12-01)
- **Ngày:** 2026-12-01
- **Liên quan:** [design/weapon-quality.md](../design/weapon-quality.md), ADR-0008, ADR-0010

## Bối cảnh

Chủ dự án muốn: món cùng loại (Kiếm Gỗ, Kiếm Tre) cùng cách đánh và cùng hiệu ứng chém, nhưng món phẩm chất cao có hiệu ứng đặc biệt (chảy máu mạnh khi chuỗi, khống chế) hoặc chỉ sát thương cao hơn và vệt chém màu khác.

## Quyết định

- Bộ đòn và hình vệt thuộc về loại (`WeaponProfile`). Món (`ItemData`) chỉ mang: công, phẩm chất, màu vệt, bảng màu ảnh, 0–1 `WeaponEffect` (Truyền thuyết sau: 1–2).
- Phẩm chất: Thường, Tốt, Hiếm (Truyền thuyết để sau). `ItemData.Rarity` đổi thành `{ COMMON, GOOD, RARE, LEGENDARY }`.
- Hiệu ứng: chảy máu, choáng, làm chậm/trói, hất tung, độc. Mỗi món Hiếm cố định một hiệu ứng hợp với bộ đòn của loại.
- Hiệu ứng trên quái do `StatusEffects` (con của `Enemy`) xử lý. Sát thương theo thời gian không hitstop, không ngắt đòn.
- Luật: hiệu ứng tăng DPS hiệu quả ≤ 15% so với món Tốt cùng loại.

## Phương án đã cân nhắc

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **A. Cố định theo món** | Dễ nhớ, dễ cân, save không đổi | Ít bất ngờ khi nhặt |
| B. Ngẫu nhiên khi rơi | Muốn nhặt lại | Save lưu hiệu ứng, khó cân, khó đọc |
| C. A + rèn ở làng | Có mục tiêu thu thập nguyên liệu | Cần làng, NPC, màn rèn |

## Câu hỏi mở

1. Chọn A, B hay C?
2. Danh sách hiệu ứng và món Hiếm (weapon-quality.md mục 3) có cần đổi không?
3. Máu đỏ của hiệu ứng chảy máu theo tùy chọn `blood_style` hay luôn đỏ?

## Hệ quả

Sửa `game_menu.gd` phần màu phẩm chất. Thêm biểu tượng trạng thái và số sát thương nhỏ cho hiệu ứng theo thời gian vào `ImpactFx`.
