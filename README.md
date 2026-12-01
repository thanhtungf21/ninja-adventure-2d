# Ninja Adventure 2D

Tên làm việc của một game nhập vai hành động 2D đi ngang, lấy cảm hứng từ vòng chơi nhận nhiệm vụ, đánh quái và học kỹ năng của Ninja School. Nhân vật, thế giới, bản đồ và tài nguyên của game sẽ được thiết kế riêng.

**Trạng thái hiện tại:** có demo điều khiển và chiến đấu cho trình duyệt và Linux x86_64. Bộ tài liệu bên dưới vẫn mô tả bản chơi thử mở rộng.

## Chơi demo trên web

Tại thư mục gốc, chạy lệnh sau rồi mở [http://127.0.0.1:8060/](http://127.0.0.1:8060/) trên trình duyệt.

```sh
python3 -m http.server 8060 --bind 127.0.0.1 --directory dist/web
```

Màn chờ Web hiển thị tiến độ tải dữ liệu và có nút thử lại nếu khởi động gặp lỗi.

Demo hỗ trợ bàn phím, chuột cho giao diện và nút chơi cảm ứng ở chế độ màn hình ngang. Nếu phím chưa nhận, bấm vào khung game trước khi chơi.

## Chơi demo trên Linux

Mở `dist/ninja-adventure.x86_64` từ thư mục dự án, hoặc chạy lệnh sau trong terminal tại thư mục gốc. Bản đóng gói đã gồm bộ chạy Godot.

```sh
./dist/ninja-adventure.x86_64
```

| Hành động | Phím |
| --- | --- |
| Di chuyển | A/D hoặc ←/→ |
| Nhảy (giữ lâu để nhảy cao) | Space, W hoặc ↑. Khi bơi, W/↑ dùng để nổi |
| Ngồi | S hoặc ↓ |
| Đánh | J |
| Đỡ đòn (giữ, bấm đúng lúc để phản đòn) | L |
| Kỹ năng 1–4: Lướt Gió, Chém Xoáy, Phi Tiêu, Hồi Khí | K, U, I, O |
| Menu: Nhân vật, Túi đồ, Kỹ năng, Bản đồ (game tạm dừng) | Tab |
| Mở thẳng Bản đồ | M |
| Trong menu: đổi tab · chọn · dùng/mặc · vứt | Q/E · mũi tên · Enter hoặc J · X |
| Về điểm lưu (sau màn hoàn thành: chơi lại từ đầu) | R |

- Kỹ năng tốn mana và có thời gian hồi. Mana tự hồi theo thời gian. Phản đòn thành công làm quái choáng và hồi mana.
- Hạ quái để nhận kinh nghiệm và đồ. Mặc vũ khí, nón, áo, giày trong tab Nhân vật. Lên cấp nhận điểm để nâng kỹ năng trong tab Kỹ năng.
- Nấm Lùn chậm và báo đòn lâu. Đánh trúng khi nó đang chuẩn bị sẽ ngắt đòn.
- Game tự lưu túi, trang bị, cấp, kỹ năng và bản đồ. Mở lại để tiếp tục ở điểm hồi sinh hoặc xem lại màn hoàn thành.
- Đánh bại Bọ Vỏ Cây, đi qua mảnh nó rơi để mở **Lướt Gió**.
- Sau khi nhặt mảnh, nhảy rồi bấm **K** giữa không trung để lướt qua suối. Bạn cũng có thể bơi sang bờ kia và bấm **Space** sát bờ để leo lên. Qua suối sẽ mở Nhảy Đúp, chạy trên nước và leo vách. Đi tới cổng rừng để hoàn thành màn.
- Nếu rơi hoặc hết máu sau khi nhặt mảnh, bạn trở lại trước vực và vẫn có kỹ năng. Nhấn **R** để bắt đầu lại.

Demo có một màn Rừng Bờ Suối với đồ họa pixel art, HUD kỹ năng và menu tương tác. Kiểm thử tự động: `godot --headless --path . --script res://tests/smoke.gd`. Chi tiết hệ chiến đấu và kỹ năng ở [docs/review-combat.md](docs/reviews/review-combat.md). Để mở mã nguồn, nhập `project.godot` vào Godot 4.7.2 và chạy dự án. Thư mục `dist/` chứa bản xuất cục bộ và được Git bỏ qua. Dùng preset **Linux** hoặc **Web** để xuất lại với export templates đúng phiên bản.

## Thử kỹ năng và trang bị trên map đầu

Chạy `godot --path . -- --practice` để bắt đầu Rừng Bờ Suối ngay cạnh suối, với Lướt Gió, Nhảy Đúp và khả năng vượt suối đã mở. Mở **Tab → Túi đồ** để thử Nón Vải, Khăn Vấn, Nón Lá, Mũ Trụ, Áo Vải và Giày Cỏ. Chế độ này không ghi tiến trình.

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

Mục lục đầy đủ và quy ước chia nhóm (product, design, ADR, plans, reviews, research): [docs/README.md](docs/README.md).

1. [Thiết kế gameplay](docs/product/game-design.md) — vòng chơi, bản đồ, chiến đấu, nhiệm vụ và điều khiển.
2. [Thiết kế kỹ thuật](docs/design/technical-design.md) — cấu trúc Godot, dữ liệu, lưu tiến trình và nền tảng.
3. [Tiêu chí nghiệm thu](docs/product/acceptance.md) — các tình huống thử và ma trận thiết bị.
4. [Kế hoạch triển khai](docs/plans/implementation-plan.md) — thứ tự làm, điều kiện bắt đầu và các quyết định còn mở.
5. [Rà soát chiến đấu và hệ kỹ năng](docs/reviews/review-combat.md) — hiện trạng, thiết kế vùng trúng đòn, đỡ đòn, mana và 4 ô kỹ năng.
6. [Phân tích kho đồ, trang bị, bản đồ, nâng cấp kỹ năng và quái](docs/design/inventory-skills-enemies.md) — đã duyệt phương án A và triển khai.
7. [Định hướng đồ họa](docs/research/art-direction-research.md) — tham chiếu, bảng màu, nhân vật, quái và vũ khí.
8. [Skill đồ họa dự án](docs/skills/ninja-art-production/SKILL.md) — quy trình đối chiếu mẫu, tích hợp và nghiệm thu nhân vật, trang bị, bản đồ và quái.
9. [Vũ khí](docs/design/weapons.md) và [cảm giác đánh](docs/design/combat-feel.md) — loại vũ khí, cân bằng, chuỗi đòn, hitstop, hiệu ứng trúng đòn.
10. [Lộ trình vũ khí và nhân vật](docs/plans/roadmap-characters-weapons.md) · [Quyết định kiến trúc (ADR)](docs/adr/README.md).

## Tài nguyên màn chờ

Linux và Web dùng cùng [tranh mở đầu](art/loading_splash.png). Bản Web hiển thị tiến độ tải từ [Web shell](ui/loading/web_shell.html). Để vẽ lại tranh sau khi sửa [mã dựng hình](ui/loading/render_splash.gd), chạy lệnh sau bằng Godot có renderer đồ họa, rồi xuất lại bản cần dùng.

```sh
godot --path . --resolution 960x540 --script res://ui/loading/render_splash.gd
```
