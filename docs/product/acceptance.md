# Tiêu chí nghiệm thu bản chơi thử

Trạng thái bản nháp v0.1 · Các mục dưới đây là tiêu chí cần đạt khi có bản chạy

| Mã | Tình huống | Kết quả mong đợi |
| --- | --- | --- |
| AC-01 | Tạo lượt chơi mới rồi nói chuyện với NPC | Xuất hiện tại làng, nhận nhiệm vụ một lần và thấy tiến độ 0/3 |
| AC-02 | Di chuyển, nhảy và đánh bằng bàn phím trên PC | Ba hành động hoạt động, nhân vật dừng ở vật cản, đòn đánh quay đúng hướng |
| AC-03 | Giữ nút di chuyển rồi nhảy hoặc đánh trên điện thoại | Hai thao tác dùng được đồng thời, nút không bị che hoặc cắt trên màn hình ngang |
| AC-04 | Sang rừng và gặp hai loại quái | Chuyển bản đồ đúng điểm vào, quái có thể báo đòn, tấn công và bị đánh bại |
| AC-05 | Nhặt ba mảnh từ Bọ Vỏ Cây | HUD tăng đúng từng mảnh, cùng một mảnh chỉ tính một lần, tiến độ dừng ở 3/3 |
| AC-06 | Trả nhiệm vụ sau khi đủ mảnh | NPC thu ba mảnh, mở Lướt Gió một lần và hiện trạng thái hoàn thành |
| AC-07 | Dùng Lướt Gió liên tiếp hoặc hướng vào tường | Kỹ năng tuân thủ thời gian hồi và nhân vật không xuyên qua vật cản |
| AC-08 | Hết máu khi đang giữ 1/3 mảnh | Hồi sinh đầy máu tại làng, vẫn giữ 1/3, có thể quay lại để làm tiếp |
| AC-09 | Đóng rồi mở lại sau khi nhận, nhặt hoặc trả nhiệm vụ | Tiếp tục tại làng và khôi phục đúng nhiệm vụ, số mảnh và kỹ năng |
| AC-10 | Mở với bản lưu hỏng hoặc chọn Chơi mới khi đã lưu | Menu vẫn hoạt động, có thông báo hoặc xác nhận phù hợp trước khi ghi đè |
| AC-11 | Chơi hết vòng nhiệm vụ trên từng nhóm nền tảng | Hoàn thành được từ lần mở đầu đến lúc dùng Lướt Gió. Điều khiển, chữ và HUD đọc được |
| AC-12 | Tạm dừng giữa trận rồi tiếp tục | Thế giới và hồi chiêu tạm dừng. Khi tiếp tục, điều khiển trở lại bình thường |

## Ma trận kiểm tra

| Nền tảng | Môi trường kiểm tra dự kiến |
| --- | --- |
| Web desktop | Chrome hoặc Edge trên Windows, dùng bàn phím |
| Web mobile | Chrome trên Android và Safari trên iPhone, dùng cảm ứng |
| PC bản cài | Windows, chạy bản export độc lập |
| Mobile bản cài | Ít nhất một thiết bị Android và một iPhone |

Ghi lại phiên bản hệ điều hành, trình duyệt hoặc bản export, kết quả mỗi tiêu chí và bước tái hiện nếu có lỗi. Mục tiêu thời lượng 5–10 phút là chỉ số cân chỉnh. Với tiêu chí AC-11, cần ghi riêng nền tảng chưa được kiểm tra nếu thiếu thiết bị.
