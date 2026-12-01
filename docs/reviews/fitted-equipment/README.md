# Trang bị bám theo tư thế Ninja

[Ảnh so sánh](so-sanh.png) chụp trong Rừng Bờ Suối ở khung 960 × 540. Cột trái là cách vẽ đang dùng. Cột phải là bản mẫu. Từ trên xuống lần lượt là đứng nhìn phải, chạy nhìn trái và chém nhìn phải.

## Vì sao bị lệch

Atlas hiện có một ảnh riêng cho mỗi tư thế. Khi Ninja lao tới hoặc cúi đầu, vị trí đầu, ngực và từng bàn chân thay đổi. Nón hiện neo theo mép trên vùng ảnh, khóa áo theo một tỷ lệ chiều cao vùng, còn giày dùng một dải ngang dưới cùng. Những mốc đó xê dịch theo khung và có thể phủ lên phần cơ thể khác hoặc để trang bị lơ lửng. [Mã vẽ hiện tại](../../../art/actor_art.gd)

## Hướng đề xuất

- Giữ atlas pixel art đang dùng. Mỗi khung đặt mốc đầu và góc nón, cùng mặt nạ thân áo và từng chiếc giày. Áo vải và giày đổi màu trong mặt nạ, nên vẫn dùng nét, bóng và hình dáng của khung gốc. Bản mẫu dùng cách này trên ba tư thế. [Mã bản mẫu](../../../art/concepts/fitted-equipment/outfit.gd)
- Với áo choàng, giáp vai hoặc đồ làm đổi đường viền nhân vật, vẽ lớp riêng cho từng khung. Tách phần đi sau thân và phần nằm trước thân nếu tư thế cần che khuất. Vẽ thân và mọi lớp trang bị trong cùng hệ tọa độ, dùng chung gốc chân, hướng lật, tỷ lệ và góc xoay. Dùng chung bộ vẽ cho cảnh chơi và ô Nhân vật. [Thiết kế Sprite2D của Godot](https://docs.godotengine.org/en/stable/classes/class_sprite2d.html) · [ADR sprite theo lớp](../../adr/0003-layered-actor-sprites.md)
- Nếu về sau cần nhiều hoạt ảnh mượt và nhiều bộ đồ cùng cấu trúc, có thể thử bộ xương 2D với các điểm gắn. Cách này có lợi khi thay nhiều lớp dùng chung chuyển động, nhưng cần tách lại phần thân và kiểm tra mép pixel khi xoay. Với atlas đang có, mặt nạ theo từng khung là bước triển khai nhỏ hơn. [Tài liệu về điểm gắn trong Spine](https://us.esotericsoftware.com/spine-skins)

Sau khi duyệt, cần vẽ đủ các tư thế còn lại, thử hai hướng ở tốc độ chơi thật và kiểm tra tháo từng món trong menu. Cần chú ý tay có che đúng vạt áo khi chém, tóc có che đúng mép nón khi cúi, và hai chân có đổi lớp đúng khi nhảy hoặc leo vách.
