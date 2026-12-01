# Nghiên cứu định hướng đồ họa Ninja Adventure 2D

Đề xuất dựng **Rừng Bờ Suối** theo phong cách pixel art đi ngang. Dùng các mảng màu lớn cho nhân vật và quái, rừng trúc nhiều lớp để tạo chiều sâu, và ánh vàng ấm để dẫn mắt đến điểm nghỉ và lối đi. Hình ảnh chủ đạo là tre nghiêng theo gió, đá ướt ven suối, dây vải và bảng gỗ khắc. Bắt đầu bằng một cảnh ở mép vực và một cảnh giao chiến để chốt phong cách ở đúng kích thước chơi.

## Bài học từ các game tham chiếu

| Game | Quan sát | Áp dụng vào dự án |
| --- | --- | --- |
| **Ninja School Online** | Nhân vật bắt đầu với vai trò học viên, luyện tập, tham gia nhiệm vụ và phát triển theo con đường ninja. [Giới thiệu của Gomobi](https://gomobi.vn/home/game/Ninja-School-2.html) · [Ảnh trong game từ TeaMobi](https://play.google.com/store/apps/details?hl=vi&id=com.team.njonline) | Kể tiến trình bằng hình ảnh. Sân tập và giá kiếm gỗ giới thiệu xuất thân của học viên. Kiếm Tre và các món đồ tìm được trong rừng mang dấu vết của nơi chúng xuất hiện. |
| **Hollow Knight** | Team Cherry dùng đồ họa vẽ tay để tạo các khu vực khác nhau trong một thế giới liên thông. Ảnh Lake of Unn là tham chiếu cho cách đặt nhân vật nhỏ trước một khung cảnh có chiều sâu. [Trang và thư viện ảnh của Team Cherry](https://www.hollowknight.com/) | Tạo chiều sâu bằng nền đồi mờ, tre trung cảnh và mép đá rõ nét ở lớp chơi. Cho vực và cổng rừng hai hình dáng riêng để người chơi nhớ đường. |
| **The Messenger** | Sabotage trình bày cùng một thế giới ninja bằng sprite, hoạt ảnh và phông nền ở hai phong cách 8-bit và 16-bit. [Press kit của Sabotage Studio](https://sabotagestudio.com/presskits/the-messenger/) | Kiểm tra dáng nhân vật ở kích thước thật. Dùng hướng nghiêng thân và tư thế chân tay để phân biệt chạy, nhảy, ngồi, đỡ và tấn công. |
| **Dead Cells** | Họa sĩ Thomas Vasseur mô tả quy trình dựng hoạt ảnh 3D rồi xuất thành pixel art để dễ sửa chuyển động khi chỉnh chiến đấu. [Bài viết của Thomas Vasseur](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-) | Vẽ tay bộ khung đầu tiên, lưu riêng hình thân, vũ khí và hiệu ứng. Khi thử nhịp đòn, chỉnh tư thế chuẩn bị, khung ra đòn và tư thế hồi riêng. |
| **Katana ZERO** | Trailer đặt động tác chém và lướt vào những nhịp thị giác ngắn, dễ nhận ra. [Trailer của Askiisoft](https://www.youtube.com/watch?v=lrL3Qjv2jZI) | Cho vệt chém lóe theo cung kiếm, còn Lướt Gió để lại vệt ngang mỏng. Kiểm tra cả hai trên nền có quái để bảo đảm hiệu ứng vẫn để lộ tư thế báo đòn. |

## Bản đồ và bảng màu

| Lớp hình ảnh | Rừng Bờ Suối | Màu khởi điểm |
| --- | --- | --- |
| Nền xa | Dải đồi và sương. Giảm độ tương phản và chi tiết theo khoảng cách. | Xanh xám `#263C4B`, xanh sương `#6C9090` |
| Trung cảnh | Bụi trúc cong, bóng rễ và suối dưới vực. Gom tre thành cụm để có khoảng trống sau nơi giao chiến. | Xanh trúc `#31564F`, xanh nước `#498383` |
| Lớp chơi | Đá ẩm, đất và rêu. Dùng viền sáng ngắn ở chỗ đặt chân, tách rõ đầu bậc nhảy và hai mép vực. | Đá `#343D47`, rêu `#8CA76D` |
| Tiền cảnh | Vài lá và thân tre sẫm ở rìa khung hình, chừa khoảng trống quanh nhân vật và đích đáp. | Xanh đen `#182832` |
| Điểm tương tác | Đèn hiệu vàng ở điểm hồi sinh. Cổng rừng có dấu khắc vòng tròn màu ngọc. Lá nhỏ bay ngang trên vực gợi hướng lướt. | Vàng `#E7B96D`, ngọc `#7DD8B9` |

Tuyến trong demo đi từ chỗ tập đánh **Nấm Lùn**, qua hai bậc đá, đến **Bọ Vỏ Cây** giữ mảnh mở Lướt Gió. Sau điểm hồi sinh là vực, bọ canh cổng và lối ra. Dùng lá vàng tụ ở điểm hồi sinh, một khoảng trống lớn trên vực và dáng cổng cao để mỗi đoạn có dấu hiệu nhận diện từ xa. Mặt suối nằm dưới tuyến chân và dùng bề mặt gợn ngang để phân biệt với sàn.

**Làng Đồi Gió** trong thiết kế mở rộng dùng đất vàng nhạt, vải chàm và gỗ ấm. Lấy sân tập, giá kiếm và mái nhà của Người Gác Làng làm các mốc. Lặp lại chất liệu gỗ khắc và dây vải giữa làng và rừng để hai khu có chung bản sắc. Trong tab Bản đồ, dùng biểu tượng đèn, cổng và mảnh vỏ cây theo đúng dáng của chúng trong màn. [Thiết kế gameplay](../product/game-design.md) · [Scene và bố trí rừng hiện tại](../../demo/forest.gd)

## Nhân vật, quái và trang bị

| Hạng mục | Thiết kế đề xuất |
| --- | --- |
| **Học viên ninja** | Áo chàm ngắn, dải vải màu đất nung buộc lệch vai, băng cổ tay kem. Khăn đi theo quán tính để lộ hướng chạy. Dáng ngồi hạ rõ phần đầu, đỡ đòn đưa tay lên trước thân, lướt thu người theo phương ngang. Thử bộ `idle`, `run`, `jump`, `fall`, `crouch`, `attack`, `block`, `dash` và `hurt`. |
| **Nấm Lùn** | Mũ nấm bè như mái che, chân ngắn, đốm kem thưa. Khi báo đòn, mũ ép xuống rồi nghiêng tới trước. Nếu bị ngắt, thân bật ngược và mũ lệch ra sau. Demo cho quái chuẩn bị trong khoảng **0,90 giây**, đủ để giữ tư thế co người dễ đọc. |
| **Bọ Vỏ Cây** | Thân thấp, mai dài có vân gỗ, đầu nhô theo hướng lao. Nó cắm chân trước và nén thân khoảng **0,52 giây** trước khi lao. Sau đòn, thân ghì xuống trong khoảng nghỉ. Dùng hình nén dài của bọ và dáng mũ ép xuống của nấm để phân biệt hai tín hiệu khi xem ở thang xám. |
| **Kiếm Gỗ và Kiếm Tre** | Kiếm Gỗ có đầu tù và thân bản rộng màu gỗ. Kiếm Tre thon hơn, có đốt tre và băng quấn ở chuôi. Giữ cùng điểm nắm trên tay. Dùng cùng dấu hiệu hình dáng khi cầm, khi rơi và trong túi đồ. |
| **Phi Tiêu và kỹ năng** | Phi Tiêu có hình thoi với góc khuyết và vệt ngắn theo đường bay. Lướt Gió dùng vệt ngang màu ngọc, Chém Xoáy dùng vòng cung, Hồi Khí dùng hạt sáng đi lên. Mỗi hiệu ứng có một hướng chuyển động riêng để dễ phân biệt ở khung hình nhỏ. |

Các trạng thái và thời gian trên lấy từ bản demo. Kiếm, nón, áo và giày đã có dữ liệu trang bị. Lượt thử hình ảnh đầu có thể dùng hai kiếm để kiểm tra cách gắn vũ khí trên tay. Nón, áo và giày có thể bắt đầu với biểu tượng trong túi và dưới đất. [Trạng thái của ninja](../../demo/ninja.gd) · [Nấm Lùn](../../enemies/data/mushroom.tres) · [Bọ Vỏ Cây](../../enemies/data/beetle.tres) · [Dữ liệu trang bị](../../items/data/)

## Quy cách và thứ tự sản xuất

1. **Dựng hai khung gameplay.** Một khung có Nấm Lùn và các bậc, một khung có điểm hồi sinh và vực. Xem ở viewport **960 × 540** hiện tại và bản thu nhỏ **480 × 270** để đánh giá hình dáng và tương phản. Thử nền, mép sàn và nhân vật cùng lúc vì màu của từng tài nguyên phụ thuộc vào môi trường xung quanh. [Cấu hình viewport](../../project.godot)
2. **Thử hoạt ảnh ngắn.** Dùng PNG nền trong suốt, thử ô **32 × 32 px** ở tỉ lệ **2×**, thân ninja khoảng **20–23 px** ở ảnh nguồn. Cố định điểm gốc tại chân và hướng mẫu sang phải. Thử 4–6 khung chạy và khoảng 3 tư thế cho mỗi đòn gồm chuẩn bị, ra đòn và hồi. Tách lớp kiếm cùng điểm nắm từng khung. Nới ô cho tư thế vượt khung và giữ nguyên điểm gốc.
3. **Đưa bộ thử vào scene.** Dùng `AnimatedSprite2D` và `SpriteFrames` cho các tư thế, `Parallax2D` cho nền xa và trung cảnh. Dùng sprite trang trí theo các đoạn địa hình có kích thước bất quy tắc hiện tại. Với các phần vẽ được theo lưới, dùng `TileMapLayer` cho lớp hiển thị. Bám theo các trạng thái chiến đấu và mốc kích hoạt hitbox trong code khi chọn khung hình tương ứng. [AnimatedSprite2D](https://docs.godotengine.org/en/stable/classes/class_animatedsprite2d.html) · [Parallax2D](https://docs.godotengine.org/en/stable/classes/class_parallax2d.html) · [TileMapLayer](https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html)
4. **Kiểm tra bằng một lượt chơi trọn màn.** Kiểm tra mép đứng và điểm đáp khớp vùng va chạm, hai đòn báo của quái đọc được khi bỏ màu, vệt kiếm khớp hướng và thời điểm của đòn, và hai kiếm nhận ra được qua hình dáng trong túi. Vượt vực bằng Lướt Gió để kiểm tra vệt lướt, độ rõ của điểm đáp và khả năng nhìn thấy quái canh cổng.
