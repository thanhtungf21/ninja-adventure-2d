# Mở rộng bản mẫu Godot

## Thêm vùng và lối đi

1. Tạo scene trong [maps/](../../../../world/prototype/maps/). Root dùng [map_section.gd](../../../../world/prototype/map_section.gd). Đặt `title`, `biome` và các `Rect2` trong `terrain`. Cùng hình học này tạo sàn va chạm lẫn hình bản đồ khu. `ice`, `wall_jump_zone` và `weather_zone` là dữ liệu cho các cơ chế đã có.
2. Đặt mỗi đạo cụ tương tác bằng một node con dùng [map_marker.gd](../../../../world/prototype/map_marker.gd), với gốc ở chân đạo cụ. `Kind.EXIT` dùng `target` là ID vùng đích. Luồng chuyển vùng hiện tìm marker đến theo tên ID của vùng xuất phát viết hoa chữ đầu. Ví dụ rời `forest` vào hang sẽ xuất hiện tại node `Forest` của hang. Với cặp cổng mới, tạo hai đầu và thử lần lượt từng hướng. Kiểm tra điểm đặt nhân vật sau khi cộng độ lệch ngang vào marker.
3. Khai báo scene với cùng ID vùng trong `MAPS` của [map_atlas.gd](../../../../world/prototype/map_atlas.gd). Đặt tọa độ, màu và tuyến nối vào `REGIONS`, `PALETTES` và `LINKS` của [map_view.gd](../../../../world/prototype/map_view.gd). Kiểm tra nhãn vùng còn đọc được khi thu nhỏ. Với đường tắt, dùng cùng cờ tiến trình cho điều kiện đi qua và trạng thái hiển thị trên sơ đồ.
4. Tách môi trường thành phần tác động đến di chuyển và dấu hiệu nhìn thấy. Ví dụ `water_is_high()` là nhịp chung cho mực nước và thử ngã ở rừng. Dùng một nguồn trạng thái cho cả hai khi thêm cơ chế tương tự.

## Bản đồ và tiến trình

| Việc sửa | Điểm vào | Điều cần giữ |
| --- | --- | --- |
| Phạm vi đã khám phá | [AreaMap](../../../../world/area_map.gd) và `_discover()` | Dữ liệu khám phá dùng tọa độ trong khu. Mở bản đồ chỉ đọc dữ liệu đã đi qua. Nếu đổi kích thước lưới, xác định cách chuyển dữ liệu cũ trước khi lưu lại. |
| Biểu tượng và lối nối | `_map_landmarks()`, `_draw_region()` | Dùng vị trí marker trong scene và trạng thái thật để vẽ. Giữ điểm bí mật ẩn cho tới khi thỏa điều kiện trong game. |
| Kéo và thu phóng | `_screen()`, `_world()` và `_zoom_at()` | Dùng cặp đổi tọa độ cho cả vẽ và bắt điểm nhấp. Wheel zoom neo vào con trỏ, nút cộng/trừ neo vào giữa, khung xem được ghi theo từng vùng. |
| Checkpoint | `_interact()`, `_damage()`, `_enter()` | Đèn đổi điểm hồi sinh. Giữ ID vùng và tên marker qua các lần chỉnh scene hoặc chuyển dữ liệu nếu cần đổi chúng. |
| Dịch chuyển | `_at_station()`, `_travel_to()` | Trạm dùng node tên `Station` theo cấu trúc hiện tại. Xác thực cả trạm nguồn đang đứng cạnh lẫn trạm đích đã mở khi thực hiện. |
| Tiến trình và ghim | `_save()`, `_load()` | Bản mẫu dùng `user://map_prototype.cfg`. Ghim lưu theo ID vùng và tọa độ khu. Đọc được bản lưu từ trước khi có mục khám phá và ghim. |
| Góc trong màn chơi | Camera của `map_atlas.gd` và `BACKDROP_BOUNDS` của `map_section.gd` | Camera hiện dùng 90% hoặc 100% qua F2. Khi đổi phạm vi hiển thị, phủ nền tới hết khung mở rộng và kiểm tra va chạm bằng chính scene. |

Nếu mở rộng nhiều vùng cùng lúc và dữ liệu bắt đầu lặp, có thể chuyển tên marker đến và đồ thị vùng vào tài nguyên chung. Giữ quy tắc mỗi cổng có đích cụ thể và dùng cùng dữ liệu để đi qua lẫn hiển thị.
