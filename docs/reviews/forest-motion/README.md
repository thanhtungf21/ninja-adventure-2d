# Đứng thở và chạy trong Rừng Bờ Suối

## Trong game chính

[Ảnh trong màn chơi](da-tich-hop.png) có ba khung từ trên xuống: đứng yên chưa mặc trang bị, đứng yên đủ nón áo giày và chạy đủ trang bị. [Cận cảnh tám tư thế](trang-bi-theo-tu-the.png) cho thấy áo và giày kết hợp với bốn loại mũ, từ trái sang phải là để đầu trần, nón vải, khăn vấn, nón lá và mũ trụ.

## Bản mẫu đã duyệt

[Đứng yên](dung-yen.png) · [Chạy](chay.png) · [Ảnh so sánh trong khung chơi](trong-game.png). Hai ảnh động đặt khăn vấn, nón lá và mũ trụ cạnh nhau theo thứ tự trái sang phải. Ảnh trong khung chơi dùng nón lá, với cột trái là cách vẽ cũ và cột phải là hoạt ảnh mới.

- **Đứng yên** có nhịp thở 2,5 giây. Vai và đầu nhấc nhẹ, chân giữ nguyên chỗ tiếp đất. Mũ và phần tóc được che biến đổi cùng đầu.
- **Chạy** dùng hai chân luân phiên chạm đất và co lên. Thân nhún nhẹ, vạt khăn phía sau vẫy theo bước. Ảnh động chạy chậm hơn lúc điều khiển để dễ xem từng bước.

Bản mẫu giữ phần đầu, áo, khăn, quần và giày từ atlas Rừng Bờ Suối. Các phần chân được tách ra cho vòng chạy. Nhịp chạy khi thử trực tiếp lấy theo quãng đường nhân vật đi trong game. [Atlas nhân vật](../../../art/forest_actors.png)

## Thử trên map

Chạy lệnh sau từ thư mục repo, giữ **A/D** để chạy, nhả phím để xem nhịp thở. Nhấn **1**, **2**, **3** để đổi mũ và **Esc** để thoát.

```powershell
& ".\dist\tools\Godot-4.7.2\Godot_v4.7.2-stable_win64.exe" --path . --script res://tests/capture_forest_motion.gd -- --live
```

Bản thử áp dụng hoạt ảnh mới ở hai trạng thái trên mặt đất. Game chính dùng vòng chạy cả khi chạy trên nước và leo vách, đồng thời gắn lớp trang bị vào các tư thế nhảy, đánh và bơi.
