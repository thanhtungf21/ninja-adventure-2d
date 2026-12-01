# Chạy theo từng tư thế

Đòn đánh trong [combo_step.gd](../../../items/combo_step.gd) giữ tư thế chuẩn bị đến mốc ra đòn, giữ tư thế ra đòn trong khoảng đánh trúng, rồi chuyển sang tư thế hồi. Bản mẫu lấy cách định nhịp đó cho mỗi bước chạy.

| Tư thế | Thời lượng trong ảnh mẫu |
| --- | --- |
| Đặt chân và hạ người | Khoảng 67 ms |
| Đạp đất | 100 ms |
| Đổi chân | Khoảng 33 ms |

Sau ba tư thế, hai chân đổi vai và lặp lại. Mỗi tư thế giữ nguyên hình chân, tay, thân và trang bị trong thời lượng của nó. Các tư thế nối trực tiếp, không nội suy góc gập chân.

- [Ảnh động so sánh](so-sanh-chay.png). Bên trái là vòng chạy hiện tại, bên phải là bản mẫu. Hàng trên là trang phục gốc, hàng dưới có nón lá, áo và giày. Nếu trình xem chỉ hiện khung đầu, mở ảnh PNG trong trình duyệt.
- [Ba tư thế của một bước](ba-tu-the.png). Từ trái qua phải là đặt chân, đạp đất và đổi chân.
- [Khung hình đúng tỉ lệ chơi](trong-game.png).

Mẫu đã được tích hợp cho chạy trên đất ở Rừng Bờ Suối. Game giữ sáu tư thế và lấy nhịp từ quãng đường di chuyển thực tế, với 76 px cho một vòng. [Ảnh chụp khi chạy trong game](da-tich-hop.png) cho thấy trang phục gốc ở bên trái và bộ nón lá, áo, giày ở bên phải.
