# Ninja Adventure 2D

Tên làm việc của một game nhập vai hành động 2D đi ngang, lấy cảm hứng từ vòng chơi nhận nhiệm vụ, đánh quái và học kỹ năng của Ninja School. Nhân vật, thế giới, bản đồ và tài nguyên của game sẽ được thiết kế riêng.

**Trạng thái hiện tại:** có demo điều khiển và chiến đấu cho trình duyệt desktop và Linux x86_64. Bộ tài liệu bên dưới vẫn mô tả bản chơi thử mở rộng.

## Chơi demo trên web

Tại thư mục gốc, chạy lệnh sau rồi mở [http://127.0.0.1:8060/](http://127.0.0.1:8060/) trên trình duyệt máy tính.

```sh
python3 -m http.server 8060 --bind 127.0.0.1 --directory dist/web
```

Demo dùng bàn phím. Nếu phím chưa nhận, bấm vào khung game trước khi chơi.

## Chơi demo trên Linux

Mở `dist/ninja-adventure.x86_64` từ thư mục dự án, hoặc chạy lệnh sau trong terminal tại thư mục gốc. Bản đóng gói đã gồm bộ chạy Godot.

```sh
./dist/ninja-adventure.x86_64
```

- **A/D** hoặc **←/→** để di chuyển, **Space** để nhảy, **J** để đánh.
- Đánh bại Bọ Vỏ Cây, đi qua mảnh nó rơi để mở **Lướt Gió**.
- Chạy đến mép vực, nhảy rồi bấm **K** giữa không trung. Đi tới cổng để hoàn thành màn.
- Nếu rơi sau khi nhặt mảnh, bạn trở lại trước vực và vẫn có kỹ năng. Nhấn **R** để bắt đầu lại.

Demo có một màn, hình vẽ tạm và hỗ trợ bàn phím. Để mở mã nguồn, nhập `project.godot` vào Godot 4.7.2 và chạy dự án. Thư mục `dist/` chứa bản xuất cục bộ và được Git bỏ qua. Dùng preset **Linux** hoặc **Web** để xuất lại với export templates đúng phiên bản.

## Định hướng

| Hạng mục | Thiết kế hiện tại |
| --- | --- |
| Nền tảng | Bản cài PC và mobile, cùng bản chơi trên trình duyệt |
| Công nghệ đề xuất | Godot 4, GDScript, renderer Compatibility |
| Phạm vi bản đầu đề xuất | Chơi đơn, 1 nhân vật, 2 bản đồ, 1 nhiệm vụ trọn vẹn, 2 loại quái |
| Vòng chơi | Nhận nhiệm vụ ở làng → đi rừng đánh quái → nhặt nguyên liệu → về làng học kỹ năng |
| Điều khiển | Bàn phím trên PC và nút cảm ứng trên điện thoại |
| Lưu tiến trình | Lưu cục bộ theo thiết bị và trình duyệt |
| Thứ tự kiểm tra | Web trên PC, web trên điện thoại, ứng dụng Windows và Android, ứng dụng iOS |

Các mục ghi “đề xuất” là mặc định để hoàn thiện đặc tả, chờ chủ dự án duyệt trước khi viết mã. Bản iOS cần một máy Mac có Xcode để xuất và thiết bị phù hợp để nghiệm thu. [Hướng dẫn xuất iOS của Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)

## Tài liệu

1. [Thiết kế gameplay](docs/game-design.md) — vòng chơi, bản đồ, chiến đấu, nhiệm vụ và điều khiển.
2. [Thiết kế kỹ thuật](docs/technical-design.md) — cấu trúc Godot, dữ liệu, lưu tiến trình và nền tảng.
3. [Tiêu chí nghiệm thu](docs/acceptance.md) — các tình huống thử và ma trận thiết bị.
4. [Kế hoạch triển khai](docs/implementation-plan.md) — thứ tự làm, điều kiện bắt đầu và các quyết định còn mở.
