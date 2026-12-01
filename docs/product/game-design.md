# Thiết kế gameplay

Trạng thái bản nháp v0.1 · Phạm vi đề xuất cho bản chơi thử

## Trải nghiệm

Người chơi điều khiển một học viên ninja trong thế giới pixel 2D, chơi với màn hình ngang. Trọng tâm là điều khiển phản hồi rõ ràng, đọc được đòn của quái và hoàn thành một nhiệm vụ từ đầu đến cuối trong khoảng 5–10 phút khi chơi lần đầu. Các tên trong tài liệu là tên làm việc.

## Bản đồ và vòng chơi

| Bản đồ | Nội dung |
| --- | --- |
| Làng Đồi Gió | Nơi xuất hiện, điểm hồi sinh và NPC Người Gác Làng. Lối đi sang rừng nằm bên phải. |
| Rừng Bờ Suối | Khu địa hình có bậc nhảy, hai loại quái và biển chỉ đường về làng. Khu đầu rừng đủ rộng để làm quen với điều khiển. |

1. Người chơi nói chuyện với Người Gác Làng và nhận nhiệm vụ thu thập **3 Mảnh Vỏ Cây**.
2. Người chơi sang rừng, đánh quái rồi đi qua vật phẩm để nhặt. Chỉ báo nhiệm vụ cập nhật từ 0/3 đến 3/3.
3. Người chơi quay về làng và nói chuyện với NPC. NPC thu nguyên liệu, hoàn thành nhiệm vụ và mở kỹ năng **Lướt Gió**.
4. Người chơi có thể dùng kỹ năng ngay và quay lại rừng để thử. Màn hình hiển thị nhiệm vụ đã hoàn thành.

## Di chuyển và chiến đấu

- Nhân vật đi trái/phải, nhảy một lần khi đứng trên mặt đất và đánh thường theo hướng đang nhìn.
- Hai loại quái có nhịp khác nhau. Bọ Vỏ Cây đi tuần và lao tới sau khi báo đòn. Chim Rừng bổ nhào rồi quay lại vùng tuần tra. Quái báo đòn bằng chuyển động dễ nhận ra.
- Đòn trúng có phản hồi bằng hoạt ảnh và âm thanh. Đòn thường đánh một lần cho mỗi lần bấm. Lướt Gió đẩy nhân vật một đoạn ngắn theo hướng nhìn, có thời gian hồi và dừng ở vật cản.
- Hết máu đưa nhân vật về làng với đầy máu. Tiến độ nhiệm vụ, nguyên liệu đã nhặt và kỹ năng đã mở được giữ. Vào lại rừng sẽ dựng lại quái và bỏ vật phẩm chưa nhặt.
- Chỉ quái Bọ Vỏ Cây rơi nguyên liệu nhiệm vụ, mỗi con đảm bảo một mảnh khi nhiệm vụ đang diễn ra. Rừng có ít nhất ba con có thể tiếp cận bằng điều khiển cơ bản. Số nguyên liệu nhiệm vụ tối đa là ba.

## Điều khiển và giao diện

| Hành động | Bàn phím đề xuất | Cảm ứng |
| --- | --- | --- |
| Di chuyển | A/D hoặc phím mũi tên | Hai nút trái/phải |
| Nhảy | Space | Nút nhảy |
| Đánh thường | J | Nút đánh |
| Lướt Gió | K | Nút kỹ năng sau khi mở khóa |
| Tương tác | E | Nút tương tác xuất hiện gần NPC |
| Tạm dừng | Escape | Nút tạm dừng |
| Menu nhân vật, túi, kỹ năng, bản đồ | Tab (M mở thẳng bản đồ) | Nút túi trên HUD |
| Ngồi / Đỡ đòn | S hoặc ↓ / L | Nút ngồi / nút đỡ |

Màn hình chơi hiển thị máu, tiến độ nhiệm vụ khi đang thực hiện và trạng thái hồi kỹ năng sau khi mở khóa. Trên điện thoại, người chơi có thể giữ nút di chuyển và bấm nhảy hoặc đánh bằng ngón còn lại. Vùng nút tránh mép an toàn của thiết bị. Menu có Chơi mới, Tiếp tục khi có bản lưu và điều chỉnh âm lượng. Chơi mới yêu cầu xác nhận nếu đã có tiến trình.

Phạm vi mở rộng sau bản đầu gồm nhiều nhiệm vụ, trang bị, nhiều kỹ năng, kinh tế và chơi mạng. Giá trị sát thương, máu và thời gian hồi được cân chỉnh khi có bản chơi thử.
