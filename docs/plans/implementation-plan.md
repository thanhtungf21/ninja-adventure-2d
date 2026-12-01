# Kế hoạch triển khai

Trạng thái v0.2 · Đã có demo web và desktop, thiết kế bản chơi thử mở rộng còn chờ phản hồi

## Tiến độ

- **Bước đầu của M1:** đã dựng màn Rừng Bờ Suối trong Godot 4.7.2 với di chuyển, nhảy, đánh một con quái, nhặt mảnh, mở Lướt Gió và vượt vực tới đích. Có bản xuất web và Linux x86_64. Hướng dẫn chạy nằm trong [README](../../README.md).
- **Chiến đấu mở rộng (2026-12-01):** thêm ngồi, đỡ và phản đòn, Hitbox/Hurtbox/Health, Bọ Vỏ Cây thành scene riêng, mana và 4 ô kỹ năng có hồi chiêu. Xem [rà soát chiến đấu](../reviews/review-combat.md).
- **Kho đồ, kỹ năng và quái (2026-12-01):** túi 24 ô, 4 ô trang bị, chỉ số và giáp, kinh nghiệm và 5 cấp kỹ năng, Nấm Lùn có cơ chế ngắt đòn, bản đồ khu, menu tạm dừng 4 tab. Tự lưu tiến trình vào `user://save.json`. Xem [phân tích và kết quả](../design/inventory-skills-enemies.md).
- **Vũ khí và cảm giác đánh (2026-12-01):** `WeaponProfile`, hitstop, rung màn. Lộ trình chi tiết ở [roadmap-characters-weapons.md](roadmap-characters-weapons.md).
- **Phần còn lại của M1:** lấy phản hồi về điều khiển và nhịp chiến đấu, thêm nút cảm ứng và kiểm tra bản web trên điện thoại. Sau đó cân nhắc các nội dung M2 theo kết quả chơi thử.

## Trước khi viết mã

| Quyết định cần duyệt | Đề xuất hiện tại | Ảnh hưởng |
| --- | --- | --- |
| Chế độ chơi bản đầu | Chơi đơn, tiến trình cục bộ | Nếu chơi chung là mục tiêu thiết yếu, cần sửa thiết kế và thử đồng bộ hai người trước |
| Nền tảng nghiệm thu | Web PC/mobile, Windows, Android và iOS | Bản iOS cần Mac có Xcode cùng thiết bị thử |
| Điều khiển | Màn hình ngang, có bàn phím và cảm ứng từ bản đầu | Tác động lên kích thước HUD và bố trí địa hình |
| Mỹ thuật và tài nguyên | Pixel 2D, dùng tài nguyên tự tạo hoặc có giấy phép phù hợp | Ghi lại nguồn và giấy phép trước khi đưa tài nguyên vào bản phát hành |
| Giấy phép repo | Chờ chủ dự án quyết định | Cần chốt trước khi công bố mã hoặc phân phối theo điều khoản cụ thể |

Tên game, tên nhân vật và thiết lập thế giới trong tài liệu là tên làm việc. Khi phạm vi được duyệt, ghi ngày và quyết định tại đây để người triển khai có cùng điểm xuất phát.

## Thứ tự thực hiện sau khi duyệt

| Mốc | Công việc | Kết quả để chuyển mốc |
| --- | --- | --- |
| M1. Điều khiển | Tạo project Godot, một khu thử, chuyển động, va chạm, đòn thường và nút cảm ứng | Chạy, nhảy và đánh trên PC và điện thoại, kiểm tra bản web sớm |
| M2. Vòng chơi | Hai bản đồ, hai quái, vật phẩm, NPC, nhiệm vụ và phần thưởng kỹ năng | Chơi trọn vòng nhận nhiệm vụ đến dùng Lướt Gió |
| M3. Tiến trình và hoàn thiện | Lưu cục bộ, hồi sinh, menu, phản hồi hình ảnh và âm thanh | Tiếp tục đúng tiến độ sau khi thoát và mở lại |
| M4. Xuất bản thử | Xuất bản web và ứng dụng, chạy ma trận kiểm tra | Ghi kết quả theo tiêu chí nghiệm thu và liệt kê các lỗi còn mở |

Tài liệu phạm vi và tiêu chí nghiệm thu được cập nhật khi có quyết định thay đổi. Mỗi mốc kết thúc bằng một bản chơi được để kiểm tra trước khi bổ sung nội dung.
