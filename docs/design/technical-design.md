# Thiết kế kỹ thuật

Trạng thái bản nháp v0.1 · Phạm vi bản chơi đơn

## Nền tảng và cấu trúc

Một project Godot 4 dùng GDScript và renderer Compatibility cho cả ba nhóm nền tảng. Phiên bản Godot cụ thể sẽ được chốt khi bắt đầu triển khai và ghi cùng phiên bản export templates. Web cần trình duyệt hỗ trợ WebAssembly và WebGL 2.0. Bản web được phục vụ qua hosting tĩnh. [Tài liệu xuất bản web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

| Thành phần | Trách nhiệm |
| --- | --- |
| Scene khởi động | Mở menu, khởi tạo phiên chơi mới hoặc tải phiên đã lưu |
| Scene bản đồ | TileMapLayer, va chạm địa hình, điểm xuất hiện, cổng chuyển khu, NPC và điểm sinh quái |
| Scene nhân vật | CharacterBody2D, di chuyển, nhảy, hoạt ảnh, máu, đòn đánh và lướt |
| Scene quái | Hành vi tuần tra, báo đòn, tấn công, nhận sát thương và sinh vật phẩm |
| HUD và menu | Đọc trạng thái đang chơi, hiển thị thông tin và gửi hành động từ nút cảm ứng |
| Trạng thái phiên chơi | Giữ tiến độ giữa các scene, ghi và đọc bản lưu |
| Tài nguyên cấu hình | Định nghĩa thông số quái và kỹ năng bằng Godot Resource để chỉnh trong editor |

Dự kiến đặt project ở thư mục gốc khi triển khai, tổ chức scene và mã theo nhân vật, quái, bản đồ, nhiệm vụ và giao diện. Bàn phím và nút cảm ứng cùng kích hoạt một tập hành động qua Input Map. Vòng đời của mỗi bản đồ quản lý quái và vật phẩm rơi trong khu vực đó.

## Nhiệm vụ và bản lưu

| Trạng thái | Điều kiện hoặc chuyển đổi |
| --- | --- |
| Chưa nhận | NPC cho nhận nhiệm vụ |
| Đang thu thập | Nhặt mảnh sau khi nhận nhiệm vụ, tăng bộ đếm tới 3 |
| Đủ nguyên liệu | Có đúng 3 mảnh, NPC cho trả nhiệm vụ |
| Đã hoàn thành | NPC thu 3 mảnh thật sự và đánh dấu mở kỹ năng trong cùng lần cập nhật trạng thái |

Bản lưu cục bộ dưới `user://` có phiên bản định dạng, trạng thái nhiệm vụ, số mảnh và trạng thái mở khóa kỹ năng. Bản đầu luôn tiếp tục tại làng với đầy máu. Tự lưu khi nhận nhiệm vụ, nhặt mảnh hoặc trả nhiệm vụ. Không lưu trạng thái quái, vật phẩm đang rơi hay vị trí giữa trận. Âm lượng lưu trong cấu hình riêng của thiết bị.

Bản lưu cần được kiểm tra trước khi dùng. Giữ bản hợp lệ gần nhất nếu ghi hỏng, và thông báo nếu lần lưu mới thất bại. Nếu file thiếu hoặc hỏng, menu vẫn mở bình thường và cho phép bắt đầu lại sau xác nhận. Bản web lưu theo trình duyệt và địa chỉ trang. Xóa dữ liệu trang có thể làm mất tiến trình. [Godot về cách lưu game](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html)

## Khả năng mở rộng

Bản chơi đơn chạy toàn bộ mô phỏng và lưu tiến trình trên thiết bị. Nếu có yêu cầu chơi chung, làm thử nghiệm hai người trong một bản đồ trước khi mở rộng. Khi đó, máy chủ cần xử lý kết quả chiến đấu, rơi đồ và quyền sở hữu vật phẩm. Trình duyệt có thể kết nối qua WebSocket hoặc WebRTC. Phạm vi lưu tài khoản và đồng bộ thiết bị sẽ được thiết kế khi tính năng đó được duyệt. [Multiplayer trong Godot](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)
