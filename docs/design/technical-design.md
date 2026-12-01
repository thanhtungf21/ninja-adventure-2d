# Thiết kế kỹ thuật

Trạng thái bản nháp v0.1 · Phạm vi bản chơi đơn

## Nền tảng và cấu trúc

Một project Godot 4 dùng GDScript và renderer Compatibility cho cả ba nhóm nền tảng. Phiên bản Godot cụ thể sẽ được chốt khi bắt đầu triển khai và ghi cùng phiên bản export templates. Web cần trình duyệt hỗ trợ WebAssembly và WebGL 2.0. Bản web được phục vụ qua hosting tĩnh. [Tài liệu xuất bản web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

| Thành phần | Trách nhiệm |
| --- | --- |
| Scene khởi động | Tạo phiên chơi tại Làng Đồi Gió hoặc tải checkpoint đã lưu |
| Scene bản đồ | TileMapLayer, va chạm địa hình, điểm xuất hiện, cổng chuyển khu, NPC và điểm sinh quái |
| Scene nhân vật | CharacterBody2D, di chuyển, nhảy, hoạt ảnh, máu, đòn đánh và lướt |
| Scene quái | Hành vi tuần tra, báo đòn, tấn công, nhận sát thương và sinh vật phẩm |
| HUD và menu | Đọc trạng thái đang chơi, hiển thị thông tin và gửi hành động từ nút cảm ứng |
| Trạng thái phiên chơi | Giữ tiến độ giữa các scene, ghi và đọc bản lưu |
| Tài nguyên cấu hình | Định nghĩa thông số quái và kỹ năng bằng Godot Resource để chỉnh trong editor |

Dự kiến đặt project ở thư mục gốc khi triển khai, tổ chức scene và mã theo nhân vật, quái, bản đồ, nhiệm vụ và giao diện. Bàn phím và nút cảm ứng cùng kích hoạt một tập hành động qua Input Map. Vòng đời của mỗi bản đồ quản lý quái và vật phẩm rơi trong khu vực đó.

## Một phiên chơi cho hub và bản đồ nhiều phòng

Scene khởi động `res://world/adventure/adventure.tscn` mở lượt mới tại Làng Đồi Gió. Demo Rừng Bờ Suối là chuẩn cho HUD, menu, điều khiển, hoạt ảnh, chiến đấu và quy tắc nhận đồ. Từ hub, người chơi đi qua các vùng và quay lại qua hệ thống cổng trong cùng phiên. Rừng Bờ Suối có 8 phòng liên thông. [Bản mẫu và ảnh so sánh](../reviews/shared-adventure/README.md)

| Thành phần | Nguồn dùng chung và vòng đời |
| --- | --- |
| Nhân vật | Một `Ninja` tồn tại trong suốt phiên. HP, mana, hồi chiêu, túi, trang bị, cấp và kỹ năng đi theo nhân vật qua cửa. Khi hồi sinh, chỉ phục hồi các chỉ số theo quy tắc checkpoint. |
| Hoạt ảnh và điều khiển | `Ninja` và `ActorArt` của demo quyết định đứng thở, chạy, nhảy, đỡ, chém và lướt. Phòng cung cấp điểm bám và môi trường. Tư thế leo và hiệu ứng ở điểm bám dùng bộ đồ họa leo đã duyệt. |
| HUD và menu | Một HUD và một menu của demo gắn vào `Ninja` suốt phiên. Tên phòng, mục tiêu, gợi ý tương tác và dữ liệu bản đồ đến từ phòng hiện tại. HUD đọc trực tiếp giá trị trong phiên. |
| Các phòng | Atlas sở hữu địa hình, cổng, checkpoint, trạm, đường tắt và vùng đã khám phá. Phòng tải khi người chơi đi qua cửa. Quái, vật phẩm rơi và cờ nhiệm vụ có ID phòng để khôi phục đúng khi quay lại. |
| Lưu tiến trình | Một hồ sơ có phiên bản ghi cả nhân vật và thế giới. Thế giới lưu phòng và điểm hồi sinh, khám phá, trạm, lối tắt và trạng thái nhiệm vụ. Nhân vật lưu chỉ số, túi, trang bị, cấp và kỹ năng. Hồ sơ phiên chơi ghi vào file tạm rồi thay file đích sau khi ghi thành công. |

Khi chuyển cảnh, tải phòng đích, đặt nhân vật tại điểm vào và cập nhật tên phòng, dữ liệu bản đồ cùng mục tiêu. Khi quay lại hub, HUD vẫn đọc cùng phiên chơi. Game lưu vào `adventure.json`. Lần đầu, game đọc túi đồ, trang bị, cấp, kỹ năng và trạng thái Bọ Vỏ Cây từ `save.json`, cùng checkpoint, khám phá, trạm và lối tắt từ `map_prototype.cfg`. Nếu chỉ có bản lưu demo hoặc checkpoint cũ không hợp lệ, game đưa nhân vật về Làng Đồi Gió với tiến trình đã chuyển. Nếu đã hạ Bọ Vỏ Cây mà chưa học Lướt Gió, mảnh nhiệm vụ chờ ở Hốc Bọ. Cả hai file nguồn vẫn dùng được khi mở scene thử riêng. Các đồ rơi khác và trạng thái hoàn thành màn ngắn thuộc demo.

## Nhiệm vụ và bản lưu

| Trạng thái | Điều kiện hoặc chuyển đổi |
| --- | --- |
| Chưa nhận | NPC cho nhận nhiệm vụ |
| Đang thu thập | Nhặt mảnh sau khi nhận nhiệm vụ, tăng bộ đếm tới 3 |
| Đủ nguyên liệu | Có đúng 3 mảnh, NPC cho trả nhiệm vụ |
| Đã hoàn thành | NPC thu 3 mảnh thật sự và đánh dấu mở kỹ năng trong cùng lần cập nhật trạng thái |

Bản lưu cục bộ dưới `user://` có phiên bản định dạng, trạng thái nhiệm vụ, số mảnh và trạng thái mở khóa kỹ năng. Lượt mới bắt đầu ở làng với đầy máu. Khi mở lại, phiên chơi đưa người chơi về checkpoint đã lưu. Tự lưu khi nhận nhiệm vụ, nhặt mảnh hoặc trả nhiệm vụ. Ghi các cuộc chạm trán đã hoàn thành và phần thưởng đang chờ nhặt theo phòng. Quái đang giao chiến được dựng lại từ dữ liệu phòng. Âm lượng lưu trong cấu hình riêng của thiết bị.

Bản lưu cần được kiểm tra trước khi dùng. Giữ bản hợp lệ gần nhất nếu ghi hỏng, và thông báo nếu lần lưu mới thất bại. Nếu file thiếu hoặc hỏng, menu vẫn mở bình thường và cho phép bắt đầu lại sau xác nhận. Bản web lưu theo trình duyệt và địa chỉ trang. Xóa dữ liệu trang có thể làm mất tiến trình. [Godot về cách lưu game](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html)

## Khả năng mở rộng

Bản chơi đơn chạy toàn bộ mô phỏng và lưu tiến trình trên thiết bị. Nếu có yêu cầu chơi chung, làm thử nghiệm hai người trong một bản đồ trước khi mở rộng. Khi đó, máy chủ cần xử lý kết quả chiến đấu, rơi đồ và quyền sở hữu vật phẩm. Trình duyệt có thể kết nối qua WebSocket hoặc WebRTC. Phạm vi lưu tài khoản và đồng bộ thiết bị sẽ được thiết kế khi tính năng đó được duyệt. [Multiplayer trong Godot](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)
