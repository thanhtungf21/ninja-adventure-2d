# Hoạt ảnh chạy trên đất

| Tham chiếu | Quan sát và cách áp dụng |
| --- | --- |
| **Hollow Knight** | Khi nhân vật nhỏ trên màn hình, hướng nhìn và dáng thân vẫn dễ đọc. Hai chân đổi rõ dưới thân, trong khi áo choàng chuyển động riêng. Bản thử giữ đầu ổn định, làm rõ chân trụ và chân vung, cho đuôi khăn trễ dần từ gốc đến ngọn. [Gameplay của Team Cherry](https://www.teamcherry.com.au/blog/watch-ari-die-repeatedly-in-this-new-hollow-knight-gameplay-video) |
| **Ori and the Blind Forest** | Dáng chạy có sức bật khi thân hạ sau lúc chạm đất rồi nâng ở nhịp kế tiếp. Bản thử dùng cùng nguyên lý cho hông, với pha hai chân cùng rời sàn và quỹ đạo vung chân liền mạch. [Trailer của Xbox](https://news.xbox.com/en-us/2016/03/09/ori-blind-forest-definitive-edition-launch-trailer/) · [James Benson tại GDC](https://gdcvault.com/play/1021791/Animation-Bootcamp-The-Animation-Process) |
| **Ninja School Online** | Tham chiếu cho độ dễ đọc của ninja pixel art ở tỉ lệ nhỏ. Bản thử ưu tiên dáng nghiêng tới trước, bước gọn và nhận diện trang bị qua hình dáng nón. Video công khai không đủ để xác định số khung hay cách TeaMobi ghép sprite. [Video chính thức của TeaMobi](https://www.youtube.com/watch?v=9Bz6Y1qEDJI) |

Các nhận xét về dáng dựa trên hình ảnh công khai. Bản thử dùng atlas và trang bị của Rừng Bờ Suối.

## So sánh

- [Ảnh động phóng to](so-sanh-chay.png). Bên trái là bản hiện tại, bên phải là bản thử. Hàng trên là trang phục gốc chạy sang phải. Hàng dưới là nón lá, áo và giày khi chạy sang trái. Ảnh chạy chậm để dễ nhìn vị trí từng chân.
- [Khung hình trong game](trong-game.png). Hai cột cùng camera, cùng vị trí và cùng pha bước.

Bản hiện tại đã lấy nhịp theo quãng đường. Mỗi chân trụ khoảng 51% vòng chạy, nên hai chân có một khoảng chạm đất đồng thời. Bản thử dùng 43% và đặt đế bàn chân theo mặt sàn. Trong pha trụ, bàn chân lùi theo đúng quãng đường thân tiến tới để điểm chạm đứng yên tương đối với mặt đất. Bản thử cũng tăng nhẹ độ nghiêng thân và độ hạ hông theo tốc độ. Nón và áo đi cùng phép biến đổi thân trên, giày đi cùng bàn chân.

## Chơi thử trong Godot

Tại thư mục gốc, chạy trên PowerShell với bản Godot đi kèm dự án.

```powershell
& ".\dist\tools\Godot-4.7.2\Godot_v4.7.2-stable_win64.exe" --path . --script res://tests/capture_ground_run.gd -- --live
```

Dùng **A/D** hoặc **←/→** để chạy, **1** xem bản hiện tại, **2** xem bản thử, **3** mặc bộ nón lá, áo và giày, **4** trở về trang phục gốc, **Esc** để thoát.

Bản thử dành cho vòng chạy trên đất. Chuyển từ đứng sang chạy và đổi hướng vẫn dùng thời điểm chuyển pose của game. Hoạt ảnh riêng cho bước lấy đà, phanh và xoay người còn để ngỏ. Bản mẫu đang chờ duyệt để tích hợp vào cảnh chính.
