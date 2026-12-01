# Đồ đội đầu theo vai trò trong Rừng Bờ Suối

[Ảnh cận cảnh](can-canh.png) · [Ảnh ở kích thước chơi](trong-game.png). Từ trái sang phải là Nón Vải chàm lần trước, khăn vấn, nón lá và mũ trụ. Ba hàng lần lượt cho thấy đứng, chạy trái và chém phải.

[So sánh vị trí trước và sau khi căn](can-chinh.png). Cột trái là vị trí cũ, cột phải là vị trí đã chỉnh. Ba hàng từ trên xuống là khăn vấn, nón lá và mũ trụ. Mỗi món được dịch về phía trán và hạ nhẹ theo hệ tọa độ của đầu. Độ dịch đi theo hướng nhìn khi sprite quay trái.

| Mẫu | Hoàn cảnh dùng | Xử lý tóc |
| --- | --- | --- |
| **Khăn vấn chàm** | Đồ nhẹ cho học viên hoặc người luyện võ. Vải gấp thành nhiều nếp, có điểm buộc nhỏ ở sau. | Búi tóc lớn được giấu trong lớp khăn. Tóc mai vẫn lộ ở thái dương. |
| **Nón lá đi đường** | Đồ đi rừng và đi đường của lữ khách. Lá ngả màu rơm, vành tạo bóng và có quai dưới cằm. | Búi tóc được giấu dưới nón. Tóc mai và gáy vẫn nhìn thấy dưới vành. |
| **Mũ trụ gác cổng** | Đồ phòng hộ cho nhân vật canh gác. Thân thép xỉn, đai sẫm và mảnh che bên tai. | Tóc đỉnh và búi được giấu. Mảnh bên che phần tóc sát tai, chừa mắt và mặt. |

Khăn vấn và nón lá lấy cảm hứng từ trang phục Việt. Thiết kế đã giản lược cho góc nhìn đi ngang và bối cảnh giả tưởng. Mũ trụ là mẫu hư cấu cho lính gác. Tông chàm, rơm ngả rêu và thép xám lấy từ bảng màu áo, lá và đá của Rừng Bờ Suối. [Khăn lương và khăn xếp](https://www.dulichvn.org.vn/index.php/item/10878) · [Nghề làm nón lá Huế](https://nongthon.vietnamtourism.gov.vn/non-la-hue-nghe-truyen-thong-luu-giu-net-duyen-co-do/) · [Ảnh rừng đã duyệt](../../../art/forest_reference.png)

Mặt nạ tóc cắt lớp búi trên atlas trước khi vẽ mũ. Mặt nạ và mũ dùng chung mốc đầu, kể cả lúc lật hướng. Bản mẫu thử ba tư thế. Các tư thế nhảy, cúi, đỡ và leo vách cần kiểm tra thêm sau khi duyệt thiết kế.

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_period_headwear.gd -- docs/reviews/period-headwear
```
