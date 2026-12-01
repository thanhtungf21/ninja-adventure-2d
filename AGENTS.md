# Ninja Adventure 2D

Khi thêm hoặc thay đổi hình ảnh nhân vật, trang bị nhìn thấy trên người, quái, bản đồ hoặc UI trong màn chơi, đọc [skill ninja-art-production](docs/skills/ninja-art-production/SKILL.md) trước khi thiết kế hay chỉnh scene. Skill dùng ảnh Rừng Bờ Suối đã duyệt làm chuẩn và ghi cách kiểm tra đồ họa trong bản chạy.

Khi thêm vùng chơi, nối đường giữa các vùng hoặc sửa bản đồ tương tác, checkpoint, trạm dịch chuyển hay camera của bản mẫu, dùng [skill ninja-map-design](docs/skills/ninja-map-design/SKILL.md).

## Hub mặc định và phiên chơi dùng chung

- Giữ `res://world/adventure/adventure.tscn` làm scene khởi động của game. Mọi lượt mới bắt đầu tại **Làng Đồi Gió**. Khi mở lại, tiếp tục từ checkpoint của hồ sơ hiện có. Các vùng mới phải nối vào cùng thế giới và giữ đường quay về hub.
- Làng và mọi vùng dùng chung một `Ninja`, HUD, menu, điều khiển và hoạt ảnh, lấy triển khai trong `demo/` làm chuẩn. Chuyển vùng phải giữ máu, mana, túi đồ, trang bị, kỹ năng và tiến trình trong cùng phiên và cùng hồ sơ `user://adventure.json`.
- Kiểm tra luồng tích hợp từ F5 hoặc bản xuất của project và chạy `godot --headless --path . --script res://tests/capture_shared_adventure.gd`.

## Duyệt bản mẫu trước khi đưa vào game

Mọi thay đổi có thể nhìn thấy (map, nền đất, đá, thang, đạo cụ, vật phẩm, nhân vật, quái, UI trong màn chơi) phải qua bước **bản mẫu chờ duyệt** trước khi sửa scene hoặc tài nguyên thật:

1. Dựng bản mẫu tách riêng, không đụng scene đang chạy: mã và ảnh thử đặt trong `art/concepts/<chủ-đề>/`, script chụp trong `tests/capture_<chủ-đề>.gd`.
2. Chụp trên màn hình ảo (`tools/godot_offscreen.sh`) cặp ảnh **hiện tại | bản mẫu** ở đúng khung chơi, ghép cạnh nhau và lưu vào `docs/reviews/<chủ-đề>/` kèm README nêu vấn đề, hướng xử lý, phương án và phần còn thiếu.
3. Gửi người dùng đường dẫn ảnh và **dừng chờ duyệt**. Chỉ tích hợp vào scene, đổi tài nguyên dùng thật hoặc xóa cách vẽ cũ sau khi người dùng đồng ý rõ ràng. Sửa theo góp ý thì chụp lại và hỏi lại.
