# Mở rộng bản mẫu Godot

## Thêm vùng, phòng và lối đi

1. Mỗi phòng là một scene trong [maps/](../../../../world/prototype/maps/), root dùng [map_section.gd](../../../../world/prototype/map_section.gd). Đặt `title`, `biome` và các `Rect2` trong `terrain`. Cùng hình học này tạo sàn va chạm lẫn hình bản đồ khu. `ice`, `wall_jump_zone`, `weather_zone` và `water_zone` (+ `water_rise`) là dữ liệu cho các cơ chế đã có.
2. Vùng một phòng (Làng, Hang…) để `region` trống: ID scene là ID vùng. Vùng nhiều phòng (xem [maps/forest/](../../../../world/prototype/maps/forest/)) đặt cùng `region`, `region_title`, rồi `cell` (vị trí trong vùng, đơn vị màn 960 × 540) và `room_size` (bội số của màn). Hai phòng chạm cạnh nhau trên lưới thì nối qua mép: đi ngang qua mép trái/phải, rơi qua mép dưới, leo thang qua mép trên. Cao độ sàn ở hai bên mép phải bằng nhau; thang vượt mép trên phải có thang tiếp ở phòng trên. Muốn chặn một cạnh, đặt slab phủ hết chiều cao ở cả hai phía.
3. Đặt mỗi đạo cụ tương tác bằng một node con dùng [map_marker.gd](../../../../world/prototype/map_marker.gd), với gốc ở chân đạo cụ. `Kind.EXIT` dùng `target` là ID **phòng** đích và chỉ dùng cho lối sang vùng khác. Nhân vật xuất hiện cạnh marker EXIT của phòng đích có `target` trỏ ngược về phòng xuất phát, nên mỗi cổng cần đủ hai đầu. Kiểm tra điểm đặt nhân vật sau khi cộng độ lệch ngang vào marker.
4. Lối một chiều mở từ phía trong: đặt `requires` cho marker chỉ hiện khi có cờ, và khai báo `arrival_flags` ở phòng nhận (`{&"phòng_đến_từ": &"cờ"}`). Ví dụ rơi từ Cầu Rễ xuống Đèn Bờ Suối bật `forest_rope`, làm hiện thang dây ở cả hai phòng.
5. Khai báo scene trong `MAPS` của [map_atlas.gd](../../../../world/prototype/map_atlas.gd). Với vùng mới, đặt tọa độ, màu và tuyến nối vào `REGIONS`, `PALETTES` và `LINKS` của [map_view.gd](../../../../world/prototype/map_view.gd) theo ID vùng. Kiểm tra nhãn vùng còn đọc được khi thu nhỏ. Với đường tắt, dùng cùng cờ tiến trình cho điều kiện đi qua và trạng thái hiển thị trên sơ đồ.
6. Tách môi trường thành phần tác động đến di chuyển và dấu hiệu nhìn thấy. `water_zone` là nguồn chung cho mực nước vẽ ra, thử ngã nước và chỗ đứng an toàn (`is_safe_ground()`). Dùng một nguồn trạng thái cho cả hai khi thêm cơ chế tương tự.
7. Chạy `godot --headless --path . --script res://tests/prototype_rooms.gd`. Test kiểm tra thang nối mép, sàn khớp ở mép, đi qua lại giữa phòng, rơi, lối tắt, nước dâng, cổng vùng và bản lưu cũ.

## Bản đồ và tiến trình

| Việc sửa | Điểm vào | Điều cần giữ |
| --- | --- | --- |
| Phạm vi đã khám phá | [AreaMap](../../../../world/area_map.gd) và `_discover()` | Dữ liệu khám phá dùng tọa độ trong vùng (`room_offset()` + vị trí trong phòng). Mỗi vùng một `AreaMap` ghép terrain của mọi phòng. Mở bản đồ chỉ đọc dữ liệu đã đi qua. Nếu đổi kích thước lưới, xác định cách chuyển dữ liệu cũ trước khi lưu lại. |
| Biểu tượng và lối nối | `_map_landmarks()`, `_draw_region()` | Dùng vị trí marker trong scene và trạng thái thật để vẽ. Giữ điểm bí mật ẩn cho tới khi thỏa điều kiện trong game. |
| Kéo và thu phóng | `_screen()`, `_world()` và `_zoom_at()` | Dùng cặp đổi tọa độ cho cả vẽ và bắt điểm nhấp. Wheel zoom neo vào con trỏ, nút cộng/trừ neo vào giữa, khung xem được ghi theo từng vùng. |
| Checkpoint | `_interact()`, `_damage()`, `_enter()` | Đèn đổi điểm hồi sinh, lưu theo ID phòng. Giữ ID phòng và tên marker qua các lần chỉnh scene hoặc chuyển dữ liệu nếu cần đổi chúng. |
| Dịch chuyển | `_at_station()`, `_travel_to()` | Trạm dùng node tên `Station` theo cấu trúc hiện tại. Xác thực cả trạm nguồn đang đứng cạnh lẫn trạm đích đã mở khi thực hiện. |
| Tiến trình và ghim | `_save()`, `_load()` | Bản mẫu dùng `user://map_prototype.cfg`, phiên bản 2. Ghim lưu theo ID vùng và tọa độ vùng. Khi tách một vùng thành phòng, thêm ID cũ vào `LEGACY_ROOMS`/`LEGACY_CACHES` để bản lưu cũ vẫn mở được. |
| Góc trong màn chơi | `_follow_camera()` của `map_atlas.gd` và `backdrop_bounds()` của `map_section.gd` | Camera dùng 90% hoặc 100% qua F2, bám ngang trong phòng rộng hơn khung nhìn. Khi đổi phạm vi hiển thị, phủ nền tới hết khung mở rộng và kiểm tra va chạm bằng chính scene. |

Nếu nhiều vùng chuyển sang phòng và dữ liệu bắt đầu lặp, có thể chuyển đồ thị vùng – phòng – cổng vào tài nguyên chung. Giữ quy tắc mỗi cổng có đích cụ thể và dùng cùng dữ liệu để đi qua lẫn hiển thị.
