# Thân nền và trang bị theo lớp

[Ảnh cận cảnh](can-canh.png) đặt thân nền và nhân vật mặc đủ trang bị cạnh nhau. Hai mẫu dùng cùng tỷ lệ và tư thế. [Ảnh trong game](so-sanh.png) đặt Ninja hiện tại bên trái và bản mẫu bên phải trong Rừng Bờ Suối.

| Ảnh động | Chuyển động |
| --- | --- |
| [Đứng yên](dung-yen.png) | Một nhịp thở dài 2,5 giây. Vai và ngực nâng nhẹ, đầu và tay chuyển theo, vạt vải đung đưa. Gót giữ nguyên vị trí. |
| [Chạy](chay.png) | Hai bước đổi chân, với khung trung gian cho chân chống và chân co. Giáp chân bám theo từng chân. |
| [Chém](chem.png) | Lấy đà, chém và thu kiếm về tư thế nghỉ. Mũ, giáp ngực và tay cầm kiếm đi cùng bộ phận tương ứng. |

## Thử hoạt ảnh

Chạy từ thư mục repo với Godot 4.7.2 có bộ dựng hình:

```powershell
& ".\dist\tools\Godot-4.7.2\Godot_v4.7.2-stable_win64.exe" --path . --script res://tests/capture_layered_ninja.gd -- --live
```

Giữ **A/D** để xem hoạt ảnh chạy và đổi hướng, giữ **J** để xem nhịp lấy đà, chém và thu tay. Dùng **1** cho thân nền, **2** thêm giáp, **3** thêm mũ, **4** thêm giáp chân. Nhấn **Esc** để thoát.

Ảnh động được dựng từ các khung hình Godot có cùng góc nhìn. Để dựng lại, chạy `tests/capture_layered_ninja_studio.gd` với một thư mục xuất khung hình, rồi chạy `node tests/pack_layered_ninja_preview.mjs <thư-mục-khung-hình> docs/reviews/layered-ninja` bằng Node 22 trở lên. [Đặc tả PNG động](https://www.w3.org/TR/png-3/#apng-frame-based-animation)

## Thiết kế từ thân nền

Thân mặc định gồm đầu, thân, tay, chân, khố vải và dây quấn. Bản mẫu tái dùng đầu Ninja từ atlas đã duyệt để giữ nhận diện. Thân và trang bị mới dùng nét vẽ pixel đơn giản để thử cấu trúc. Bộ dữ liệu hoạt ảnh xác định vị trí hông, ngực, khuỷu, bàn tay, gối và gót. Từng điểm được nội suy một lần mỗi khung rồi cả thân lẫn các lớp đồ dùng chung kết quả.

| Lớp | Mốc hoạt ảnh |
| --- | --- |
| Khố và đai | Hông, xoay theo thân. Mép vải dài có thể có mốc phụ. |
| Giáp ngực | Hông và ngực. Vẽ giáp dưới tay trước để tay che đúng lúc đưa kiếm. |
| Mũ | Đầu. Chừa lớp tóc hoặc búi tóc theo kiểu mũ. |
| Giáp chân | Bắp chân và bàn chân của từng bên. Thứ tự vẽ đổi nếu một chân đi qua phía trước. |
| Vũ khí | Tay cầm và góc cổ tay. Vẽ lại bàn tay phía trước cán. |

Điểm gắn có thể điều khiển đồ cứng như mũ và vũ khí. Áo choàng hoặc vạt áo dài cần lớp riêng chia sẻ khung xương, có điểm điều khiển phụ hoặc ảnh riêng theo khung nếu cần giữ nét pixel. Khi lật trái hoặc phải, cả thân và trang bị cùng lật quanh mốc chân. Khi triển khai, cảnh chơi và ô xem nhân vật cần dùng cùng bộ vẽ. [Thiết kế sprite theo lớp của dự án](../../adr/0003-layered-actor-sprites.md)

Bản mẫu cần duyệt về dáng và tỷ lệ trước khi làm đủ hoạt ảnh. Tư thế còn thiếu gồm nhảy, cúi, đỡ, bơi và leo. Kiểm tra khi thay đồ giữa động tác, trong lúc đổi hướng, và khi tay hoặc tóc đi qua mép giáp.
