# Khởi động tại Cửa Rừng

**Bản mẫu chờ duyệt.** Rừng Bờ Suối đã có 8 cảnh nối được trong bản mẫu atlas. Màn mặc định đang là demo ngắn. Bản thử này cho ninja của game chính xuất hiện trên nền phẳng tại Cửa Rừng, bên phải cổng về Làng Đồi Gió. Người chơi có khoảng trống để thử điều khiển trước khi chạm trán Nấm Lùn.

## Ảnh trong khung chơi

- [Màn hiện tại bên trái, khởi động tại Cửa Rừng bên phải](so-sanh-khoi-dong.png). Hai bên cùng viewport 960 × 540. Bản thử dùng lại cổng gỗ từ atlas đạo cụ đã duyệt, địa hình Cửa Rừng, ninja, quái và HUD hiện có.
- [Góc nhìn gần bên trái, góc nhìn rộng bên phải](so-sanh-goc-nhin.png). Đề xuất góc gần 130% khi vào Cửa Rừng để thấy rõ nhân vật và quái, giữ góc rộng 90% để quan sát toàn phòng. Phím **F2** đổi góc trong bản thử.
- [Tám cảnh trong bản chạy](tam-canh-trong-game.png). Hàng trên gồm Cửa Rừng, Bậc Đá Rêu, Tán Cây Cổ và Đèn Bờ Suối. Hàng dưới gồm Hốc Bọ, Vực Lướt Gió, Bậc Suối Ngập và Cầu Rễ. Ô Cửa Rừng là bản thử mới. Bảy ô còn lại chụp từ atlas hiện có.

## Chơi thử

Mở [preview.tscn](../../../art/concepts/forest-start/preview.tscn) trong Godot và bấm **F6**. Dùng **A/D** để di chuyển, **Space** để nhảy, **J** để chém, **L** để đỡ và **F2** để đổi góc. Mở [atlas.tscn](../../../world/prototype/atlas.tscn) bằng **F6** để thử các tuyến nối của cả vùng.

Bản thử mới tập trung vào Cửa Rừng. Công việc sau khi duyệt gồm đưa ninja và HUD qua các cảnh liền kề, nối cơ chế leo và vượt vực với điều khiển của ninja, gắn quái và phần thưởng vào tuyến chơi, rồi kiểm tra checkpoint và lưu tiến trình xuyên phòng.

## Chụp lại

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_forest_start.gd -- res://docs/reviews/forest-start
```

Ảnh trong thư mục này chụp bằng Godot 4.7.2 trên desktop ẩn của Windows. Máy hiện tại thiếu Xvfb và Xephyr. Script chụp cũng kiểm tra ninja đứng trên mặt đất đúng điểm xuất hiện và chạy được bằng điều khiển thật.
