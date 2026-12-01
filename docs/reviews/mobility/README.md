# Chạy trên nước, bơi và chạy lên vách

[Scene chơi thử](../../../art/concepts/mobility/course.tscn). Mở trong Godot và nhấn **F6**. Từ đèn bên trái, chạy qua suối đến vách đá. Qua được vách, có thể quay lại từ mặt bên kia. **R** đưa Ninja về đèn để thử lại.

| Động tác | Cách thử |
| --- | --- |
| Chạy trên mặt nước | Giữ **A/D** hoặc **←/→** và lấy đà từ bờ. Ninja chạy tối đa 1 giây trên mặt nước và tự nhảy lên bờ nếu tới mép. Thả hướng, đổi hướng, giữ **S/↓** hoặc hết thời gian thì chuyển sang bơi. |
| Bơi và lặn | **A/D** bơi ngang, **S/↓** lặn, **W/↑** nổi. Khi ở gần mặt nước, giữ hướng vào bờ và bấm **Space** để leo lên. |
| Chạy lên vách | Giữ **W/↑** và phím hướng vào vách đá có dấu mũi tên. Ninja có thể bước qua gờ hoặc bấm **Space** để bật ngược khỏi vách. |

## Ảnh đối chiếu

Trái dùng bộ điều khiển Ninja của demo hiện tại và luật ngã xuống suối rồi hồi sinh. Phải dùng bộ điều khiển thử. Hai bên dùng cùng bố cục, điểm xuất phát và khung 960 × 540. Đoạn suối và vách được dựng riêng để thử động tác.

- [Chạy trên mặt nước](chay-nuoc.png)
- [Bơi](boi.png)
- [Chạy lên vách](chay-tuong.png)

Bản mẫu tái dùng dáng Ninja, nền tre, rêu đá và vân nước từ Rừng Bờ Suối. Vệt bọt đánh dấu mặt nước và dấu sáng đánh dấu mặt vách leo được. Tư thế bơi dùng khung lướt; tư thế chạy vách dùng khung chạy xoay theo mặt vách. Cả hai còn cần bộ khung riêng nếu giữ hướng này khi hoàn thiện đồ họa.

## Kiểm thử và phần chờ duyệt

Đã kiểm bằng phím trong Godot 4.7.2. Qua suối theo hai hướng, dừng chạy để chuyển sang bơi, lặn tới đáy rồi nổi, lên bờ, chạy hai mặt vách, bật khỏi vách và đặt lại vị trí đều có trong [script kiểm thử và chụp ảnh](../../../tests/capture_mobility.gd).

## Trong game chính

Chạy game từ scene mặc định. Sau khi học **Lướt Gió**, nhảy và lướt từ bờ trái rồi đáp xuống bờ phải để mở cả ba động tác và **Nhảy Đúp**. Hai vách leo được nằm ở hai bờ suối và có dấu mũi tên sau khi mở khóa. Quay lại suối để thử đi theo hai hướng. Save cũ đã học Lướt Gió sẽ mở các động tác sau lần vượt suối tiếp theo.

**Nhảy Đúp** là kỹ năng thụ động. Bấm **Space** lần nữa khi đang ở trên không để bật thêm một lần. Chạm nền khô sẽ khôi phục lượt nhảy trên không. Kỹ năng không dùng mana và được hiển thị ở tab **Kỹ năng**. Trên bố cục cảm ứng, dùng **Nhảy** hai lần và dùng **Lên** để nổi hoặc chạy lên vách.

Lượt kiểm thử trong game chính xác nhận mở khóa bằng Lướt Gió, giới hạn lượt nhảy trên không, chạy trên mặt nước theo hai hướng, lặn và nổi, thoát nước bằng nhảy hoặc chạy vách, và giữ kỹ năng sau khi tải lại.
