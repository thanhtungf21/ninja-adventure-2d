---
name: ninja-map-design
description: Thiết kế và mở rộng vùng chơi Godot cho Ninja Adventure 2D. Dùng khi dựng địa hình, nối map, chỉnh camera hoặc phát triển bản đồ tương tác, điểm hồi sinh và dịch chuyển.
---

# Thiết kế bản đồ Ninja Adventure 2D

[Bản đồ sáu vùng](../../../world/prototype/README.md) là điểm xuất phát cho bố cục và tương tác. Dùng F5 để kiểm tra từ Làng Đồi Gió qua luồng chính `res://world/adventure/adventure.tscn`. Chạy `res://world/prototype/atlas.tscn` bằng F6 khi cần thử hình học và cổng riêng. Phòng mới phải dùng chung nhân vật, HUD, menu và tiến trình với hub theo quy tắc trong [AGENTS.md](../../../AGENTS.md). Khi sửa ảnh, đạo cụ hoặc camera, đọc thêm [ninja-art-production](../ninja-art-production/SKILL.md).

## Dựng và thử một vùng

1. Vẽ tuyến đi lần đầu, điểm quay về và nhánh tùy chọn. Xác định chỗ đứng an toàn trước khi gặp động tác hoặc môi trường mới. Mỗi hiệu ứng môi trường nên làm thay đổi một lựa chọn có thể quan sát, như chờ nước rút hay leo lên cao.
2. Dựng một đoạn bằng `terrain` và marker. Thử động tác với điều khiển mặc định, từ điểm lấy đà tới vị trí đáp. Chỉ thêm thử thách kết hợp sau khi đoạn dạy riêng đã đi được. Mọi cổng, checkpoint và trạm phải đặt trên nền ổn định.
3. Nối cảnh và bản đồ tương tác theo [quy ước dữ liệu](references/atlas.md). Mở bản đồ thế giới để kiểm tra tuyến nối, rồi mở bản đồ khu và đối chiếu với địa hình trong game.
4. Chạy luồng liên quan bằng điều khiển thật. Với vùng mới, thử đi và về, rơi hoặc hết máu, trở lại checkpoint, lưu rồi mở lại. Với bản đồ, thử khám phá vùng còn tối, chọn lối đi, zoom quanh con trỏ, kéo, định vị, ghim và dịch chuyển khi có trạm. Khi đổi camera, chụp đoạn cần đọc cả điểm lấy đà lẫn điểm đáp và đối chiếu với chuẩn đồ họa. Chạy `godot --headless --path . --script res://tests/smoke.gd` sau thay đổi hành vi, và `res://tests/prototype_rooms.gd` khi sửa phòng hoặc luồng chuyển của bản mẫu.

## Các mốc tham chiếu

- Đọc [Rừng Bờ Suối](../../../world/prototype/maps/forest/) cho vùng nhiều phòng: tuyến lần đầu, điểm quay về, vòng lặp, rơi sang phòng dưới và lối tắt mở từ phía trong. Dùng [Hang Rễ Cổ](../../../world/prototype/maps/cave.tscn) khi thiết kế giếng leo, vách bật, cổng tắt hoặc trạm.
- Xem [các PNG concept và scene đạo cụ](../../../world/prototype/README.md) khi cần giữ chất liệu, tỉ lệ và dấu hiệu tương tác nhất quán giữa các vùng.
