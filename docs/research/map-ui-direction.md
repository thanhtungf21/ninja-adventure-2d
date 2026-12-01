# Hướng giao diện bản đồ và HUD: Hiện tại, kiểu Hollow Knight, kiểu Ori

Tài liệu so sánh ba hướng cho **bản đồ khu**, **bản đồ thế giới** và **HUD trong màn**, dựa trên [skill ninja-map-design](../skills/ninja-map-design/SKILL.md), [ninja-art-production](../skills/ninja-art-production/SKILL.md) và [nghiên cứu đồ họa](art-direction-research.md). Mockup ở [map-ui-mockups/](map-ui-mockups/). Ảnh tổng hợp: [so-sanh.png](map-ui-mockups/so-sanh.png).

> Mockup là ảnh minh họa hướng đi, dựng bằng HTML/SVG từ **terrain thật** của các scene trong `world/prototype/maps/`. Đây không phải tài nguyên đã duyệt. Chỉ học pattern của hai game tham chiếu, không chép hình, icon hay chữ. Dựng lại bằng `python3 docs/research/map-ui-mockups/build.py`.

| | A · Hiện tại | B · Kiểu Hollow Knight (bản đồ mực) | C · Kiểu Ori (bản đồ sáng) |
| --- | --- | --- | --- |
| HUD | [a-hud.png](map-ui-mockups/a-hud.png) | [b-hud.png](map-ui-mockups/b-hud.png) | [c-hud.png](map-ui-mockups/c-hud.png) |
| Bản đồ khu | [a-area.png](map-ui-mockups/a-area.png) | [b-area.png](map-ui-mockups/b-area.png) | [c-area.png](map-ui-mockups/c-area.png) |
| Bản đồ thế giới | [a-world.png](map-ui-mockups/a-world.png) | [b-world.png](map-ui-mockups/b-world.png) | [c-world.png](map-ui-mockups/c-world.png) |

**Hai tên gọi dùng trong tài liệu** (tên tự đặt, không phải thuật ngữ chính thức):

- **Bản đồ mực (B):** bản đồ như do một người trong game vẽ tay. Nền tối, nét trắng ngà hơi run, chỉ vẽ đường viền khoảng không đi được, con dấu đỏ cho đèn và trạm. Có thể thiếu hoặc chưa cập nhật. Cảm giác: bản đồ là một món đồ trong thế giới.
- **Bản đồ sáng (C):** bản đồ ma thuật luôn rõ và tiện. Tô khối đất theo màu vùng, mép phát sáng, sương mềm che chỗ chưa đi, có % khám phá và đếm vật phẩm. Đi tới đâu hiện tới đó, giữ nút để dịch chuyển.

**Quan trọng hơn cách vẽ là quy mô map**, xem mục 7 (Quy mô và liên kết map). Với vùng chỉ rộng một màn như hiện nay, cả hai cách vẽ chỉ là lớp áo.

## 1. Ngữ cảnh

- **Người dùng:** người chơi platformer 2D đi ngang, 960 × 540, bàn phím hoặc cảm ứng.
- **Bản đồ phục vụ:** biết mình đang ở đâu, còn lối nào chưa đi, checkpoint/trạm ở đâu, rồi chọn đường hoặc dịch chuyển.
- **HUD phục vụ:** đọc máu, khí, hồi chiêu trong lúc đánh mà không che tư thế báo đòn của quái.
- **Hiện trạng code:** [map_view.gd](../../world/prototype/map_view.gd) vẽ bản đồ khu từ chính `terrain` (đúng quy tắc “cùng hình học cho va chạm và bản đồ” của skill). Bản đồ thế giới là sơ đồ hộp. [hud.gd](../../demo/hud.gd) có khung tài nguyên, mục tiêu cố định ở giữa trên, 4 ô kỹ năng ở giữa dưới và gợi ý phím.

## 2. Đối chiếu theo skill ninja-map-design

| Quy tắc của skill | Hiện tại | Đánh giá |
| --- | --- | --- |
| Bản đồ khu lấy hình từ `terrain` | Có. Vẽ khối đất, viền trên sáng | Đạt. Giữ nguyên ở mọi hướng |
| Phần chưa khám phá để trống | Có, theo ô lưới của `AreaMap` | Đạt về dữ liệu. Hình ảnh là ô tối vuông cứng, đọc như lỗi vẽ hơn là “chưa đi” |
| Biểu tượng dùng vị trí marker và trạng thái thật | Có | Đạt. Nhưng **mọi loại ngoài checkpoint/lối ra/ghim đều vẽ hình thoi** (`_plot()` nhánh `_`), trong khi chú giải ghi “◆ Trạm”. Ở Rừng Bờ Suối không có trạm, nhưng cây leo, rương và điểm học Lướt Gió hiện ra như trạm |
| Biểu tượng theo đúng dáng trong màn ([nghiên cứu đồ họa](art-direction-research.md)) | Ký hiệu hình học chung | Chưa đạt |
| Nhãn vùng đọc được khi thu nhỏ | Hộp chữ thế giới đọc tốt | Đạt, nhưng hộp không cho biết hình dạng hay lối nối thật của vùng |
| Đường tắt dùng cùng cờ cho đi qua và hiển thị | Có (`shortcut_open`) | Đạt |
| Zoom quanh con trỏ, nhớ khung xem từng vùng | Có | Đạt, đây đã là pattern của Ori |
| Ghim cá nhân, đường tắt mở theo khám phá | Có | Đạt, đây đã là pattern của Hollow Knight |

## 3. Tham khảo

| Nguồn | Pattern đáng học | Vì sao hiệu quả | Áp dụng |
| --- | --- | --- | --- |
| Hollow Knight: [Map and Quill](https://hollowknight.wiki/w/Map) · [Map Pins](https://www.hollowknight.wiki/w/Map_Pins_(Hollow_Knight)) | Bản đồ phải mua từ người vẽ bản đồ, chỉ cập nhật khi nghỉ ở ghế. Ghim mua riêng | Người chơi tự chọn mức trợ giúp. Khám phá có rủi ro thật | Một phần. “Cập nhật khi nghỉ ở đèn” hợp với đèn checkpoint đã có, nhưng thêm ma sát |
| [AV Club: map system](https://www.avclub.com/hollow-knights-ingenious-map-system-ensures-theres) · [Superjump: Getting Lost by Design](https://www.superjumpmagazine.com/getting-lost-by-design-in-hollow-knight/) | Bản đồ không bao giờ đầy đủ, luôn còn chỗ chưa biết | Giữ động lực khám phá | Có, qua viền “nét chì” ở mép đã đi nhưng chưa ghi |
| [PC Gamer: How to design a great Metroidvania map](https://www.pcgamer.com/uk/how-to-design-a-great-metroidvania-map) | Vị trí trên bản đồ phải “hợp lý” với thế giới | Người chơi nhớ đường bằng hình dạng | Có: bản đồ thế giới vẽ hình thật của vùng, không dùng hộp |
| HUD Hollow Knight: [phân tích pattern](https://saschb2b.github.io/game-mechanics/games/hollow-knight/patterns) · [Gamedev.net critique](https://gamedev.net/tutorials/game-design/game-design-and-theory/hollow-knight-design-critique-r4996) | HUD tối giản góc trái trên, không có mục tiêu cố định | Màn chơi chiếm trọn sự chú ý, hợp không khí | Một phần. Game có 4 kỹ năng hồi chiêu nên không bỏ hẳn ô kỹ năng được |
| Ori and the Will of the Wisps: [Spirit Well / fast travel](https://oriandtheblindforest.fandom.com/wiki/Spirit_Well?oldid=6340) · [Gamesradar tips](https://www.gamesradar.com/ori-and-the-will-of-the-wisps-tips) | Chọn giếng trên bản đồ rồi **giữ nút** để dịch chuyển. Bản đồ phát sáng, có lọc biểu tượng, % hoàn thành | Ít bước. Giữ nút tránh bấm nhầm | Có. Thay nút “Dịch chuyển” bằng giữ E ngay trên icon trạm |
| [Ghi chú cập nhật Ori](https://www.orithegame.com/known-issues-bug-status-report/) (đã có trong README bản mẫu) | Giữ mức zoom khi mở lại | Không mất ngữ cảnh | Đã làm |

## 4. Phân tích khoảng cách

| Hiện tại | Tham khảo làm thế nào | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Cây, rương, điểm học, trạm đều là ◆; chú giải ghi ◆ = Trạm | Mỗi loại một hình riêng, giống đạo cụ trong màn | Người chơi hiểu sai bản đồ | **Cao** |
| Bản đồ thế giới là hộp chữ + đường thẳng | HK/Ori đều vẽ hình dạng thật, nối liền nhau | Không nhớ đường bằng hình, không thấy lối ra nằm ở đâu trong vùng | **Cao** |
| Phần chưa khám phá là ô tối vuông | HK: không vẽ gì. Ori: sương mềm | Trông như lỗi vẽ | Vừa |
| HUD có mục tiêu cố định + gợi ý phím + 4 ô giữa dưới | HK: không có. Ori: thẻ nhiệm vụ hiện vài giây, HUD mờ khi đứng yên | Ô kỹ năng giữa dưới nằm gần đường chân và quái | Vừa |
| Dịch chuyển: E ở trạm → chọn vùng → bấm nút | Ori: giữ nút trên icon trạm | Thừa một bước, ít phản hồi | Vừa |
| Không có % hoàn thành hay đếm vật phẩm theo vùng | Ori: % và danh sách đếm | Thiếu lý do quay lại | Thấp |
| Chữ 13 px màu `#9fb5b3` trên `#101c24` | Cả hai dùng chữ lớn hơn cho nhãn chính | Cần đo tương phản khi làm | Thấp |

## 5. Ba hướng

### A. Giữ hướng hiện tại, sửa lỗi đọc

- **Người chơi thấy:** cùng giao diện phẳng, nhưng icon theo loại, sương thay ô tối, bản đồ thế giới thêm hình thu nhỏ của mỗi vùng trong hộp.
- **Công sức:** thấp (1–2 ngày). Sửa `_plot()`, chú giải, `_draw_region()`.
- **Rủi ro:** thấp. Giao diện vẫn trông như công cụ, lệch với ảnh rừng pixel đã duyệt.

### B. Kiểu Hollow Knight: bản đồ mực

- **Người chơi thấy:** bản đồ vẽ **khoảng không đi được** (hang/phòng) bằng nét mực xương trên nền chàm, dấu son cho đèn và trạm, tên vùng chữ serif. Phần đã đi nhưng chưa nghỉ ở đèn hiện nét chì đứt. Vị trí bản thân chỉ hiện khi đeo “La Bàn Gió”. HUD chỉ còn bình khí, lá máu, xu ở góc trái trên, tên vùng hiện 2 giây khi bước vào.
- **Công sức:** vừa–cao (4–6 ngày). Vẽ phần bù của `terrain` trong `BOUNDS` (dùng lại dữ liệu sẵn), shader viền tay, thêm trạng thái “đã đi / đã ghi” vào lưu (cần migrate `user://map_prototype.cfg`), vật phẩm La Bàn.
- **Rủi ro:** thêm ma sát cho người chơi mới. Đổi luật khám phá là đổi gameplay, cần duyệt riêng. Phong cách mực hợp chủ đề ninja và bảng màu trầm của ảnh duyệt.

### C. Kiểu Ori: bản đồ sáng

- **Người chơi thấy:** địa hình tô gradient, viền ngọc phát sáng, sương mềm che vùng chưa đi, bảng bên phải có % khám phá, đếm vật phẩm, lọc icon. Giữ E trên trạm để dịch chuyển. HUD: ô máu/khí phát sáng góc trái dưới, 3 kỹ năng tròn góc phải dưới, thẻ nhiệm vụ hiện 3 giây.
- **Công sức:** vừa (3–5 ngày). Shader glow/blur, bảng thống kê, input giữ nút.
- **Rủi ro:** glow và blur **xung đột với pixel art nearest-neighbor** của ảnh duyệt (skill art yêu cầu sắc nét, bảng màu trầm). Nền mờ tốn GPU trên máy yếu/di động.

### Khuyến nghị: lai B + C, làm theo thứ tự

1. **Ngay (thuộc A):** sửa icon theo loại và chú giải. Đây là lỗi đọc sai, làm trước mọi hướng.
2. **Khung hình theo B:** nền chàm, nét xương viền tay, dấu son, chữ serif cho tên vùng; bản đồ thế giới vẽ hình thật của vùng. Hợp chủ đề và ảnh Rừng Bờ Suối, dữ liệu đã có.
3. **Tương tác theo C:** sương mềm cho phần chưa đi, giữ E để dịch chuyển, % và đếm vật phẩm trong bảng bên. Glow chỉ dùng cho icon tương tác, không cho địa hình.
4. **Không lấy (chờ quyết định gameplay):** mua bản đồ, chỉ cập nhật khi nghỉ đèn, La Bàn. Nếu muốn, thử ở dạng tùy chọn “Chế độ thám hiểm”.
5. **HUD:** gom máu/khí/xu góc trái trên kiểu B; 4 ô kỹ năng thu nhỏ thành tròn góc phải dưới kiểu C để rời đường chân; mục tiêu thành thẻ tạm 3 giây; gợi ý phím chỉ ở đoạn dạy đầu. Giữ chế độ cảm ứng hiện có (nút to ở hai góc dưới) khi đổi vị trí.

## 6. Kiểm tra khi triển khai

- [ ] Tương phản chữ phụ ≥ 4.5:1 trên nền bản đồ (đo `#9fb5b3`, chữ nét chì và chữ trong sương).
- [ ] Icon phân biệt được khi bỏ màu (hình khác nhau, không chỉ khác màu).
- [ ] Điều hướng bản đồ bằng bàn phím/tay cầm: Q/E đổi vùng, chọn icon, giữ E dịch chuyển có vòng tiến trình và hủy khi thả.
- [ ] Cảm ứng: icon trạm ≥ 44 px vùng chạm; HUD không đè nút cảm ứng.
- [ ] Hiệu ứng tên vùng, thẻ nhiệm vụ, vòng giữ: có tùy chọn giảm chuyển động.
- [ ] Theo skill: chụp lại màn trong Godot so với `art/forest_reference.png`; thử khám phá vùng tối, zoom quanh con trỏ, kéo, định vị, ghim, dịch chuyển; lưu rồi mở lại; chạy `godot --headless --path . --script res://tests/smoke.gd`.

## 7. Quy mô và liên kết map

### Hiện trạng so với hai game tham chiếu

| | Hiện tại | Hollow Knight | Ori WotW |
| --- | --- | --- | --- |
| Một vùng | 1 màn 960 × 540 (terrain từ x −40 tới 1000) | Nhiều phòng, kích thước khác nhau, có phòng dài vài màn | Một mảng lớn liền mạch |
| Nối giữa vùng | 1–3 cổng mỗi vùng, đồ thị dạng cây | Nhiều cổng, nhiều vòng lặp, cửa một chiều, đường tắt mở từ phía trong | Nhiều đường, gần như không có màn chuyển |
| Vòng lặp | 1 (đường tắt Làng–Hang) | Nhiều, trong vùng và giữa vùng | Nhiều |
| Người chơi lạc được không | Không | Có, là chủ ý | Ít, bản đồ dẫn đường |
| Bản đồ có ích không | Thấp: bản đồ khu chỉ phóng to màn đang thấy | Rất cao | Cao |

```
Hiện tại:  Làng ── Rừng ── Hang ── Đèo Tuyết ── Sa Mạc
                     │
                    Đền          Làng ┄┄┄ Hang (đường tắt)
```

Số liệu của hai game tham chiếu là mô tả định tính, không đo số phòng.

### Mục tiêu quy mô đề xuất (ước lượng, cần thử bằng tay chơi)

- Mỗi vùng **6–12 phòng**, mỗi phòng **1–4 màn**, có cả phòng ngang và phòng dọc (giếng leo).
- Mỗi vùng **2–3 lối sang vùng khác**, ít nhất **1 vòng lặp trong vùng** và **1 lối tắt mở từ phía trong** về đèn nghỉ.
- Đèn nghỉ hoặc trạm cách nhau khoảng **3–5 phòng**.

### Vùng mẫu: Rừng Bờ Suối 8 phòng

![Sơ đồ 8 phòng](map-ui-mockups/rung-8-phong-so-do.png)

Bản đồ khu tương ứng theo hướng lai B + C, khi đã đi 6/8 phòng: [rung-8-phong-ban-do.png](map-ui-mockups/rung-8-phong-ban-do.png).

| Phòng | Lưới (cột, hàng, rộng × cao màn) | Vai trò | Lấy từ nội dung hiện có |
| --- | --- | --- | --- |
| R1 Cửa Rừng | 0,1 · 1 × 1 | Chỗ an toàn đầu vùng, tập đánh Nấm Lùn. Lối về Làng | Cổng `Village`, đoạn tập Nấm Lùn của demo chính |
| R2 Bậc Đá Rêu | 1,1 · 2 × 1 | Hai bậc đá, giao chiến Nấm Lùn. Cây leo lên R3 | Bậc đá, `Tree` |
| R3 Tán Cây Cổ | 2,0 · 1 × 1 | Nhánh phụ có rương. Vách vỡ sang R8 chỉ phá được từ phía R8 | `Cache` trên cành |
| R4 Đèn Bờ Suối | 3,1 · 1 × 1 | Checkpoint, điểm quay về. Chỗ đứng an toàn trước động tác mới | `Lantern` |
| R5 Hốc Bọ | 3,2 · 1 × 1 | Đánh Bọ Vỏ Cây, nhận và tập Lướt Gió ở khe hẹp không nguy hiểm | `Wind` (trainer `dash`), Bọ Vỏ Cây giữ mảnh Lướt Gió |
| R6 Vực Lướt Gió | 4,1 · 2 × 1 | Vực cần Lướt Gió, bọ canh cổng. Lối sang Hang Rễ Cổ | Vực, `Cave` |
| R7 Bậc Suối Ngập | 4,2 · 2 × 1 | Rơi từ R6 xuống đây, không chết. Nước dâng theo nhịp: chờ nước rút để đi bậc thấp sang Đền Trăng, hoặc leo dây thừng về R6 | Bậc đá qua suối, `water_is_high()`, `Temple` |
| R8 Cầu Rễ | 3,0 · 3 × 1 | Từ cuối R6 leo rễ lên, đi về phía tây, cửa sập một chiều rơi xuống R4 để mở lối tắt | Mới |

Tổng: khung 6 × 3 màn, 13 màn, 3 lối ra vùng, 2 vòng lặp, 1 lối tắt.

**Tuyến lần đầu:** R1 → R2 → R4 → xuống R5 lấy Lướt Gió → về R4 → vượt vực R6 → leo lên R8 → cửa sập rơi về R4 (mở lối tắt).

**Đối chiếu bước 1 của skill ninja-map-design:**

- Tuyến đi lần đầu: có, đánh số 1–6 trên sơ đồ.
- Điểm quay về: R4. Mọi vòng lặp đều kết thúc ở R4.
- Nhánh tùy chọn: R3 (rương) và vách vỡ R3–R8.
- Chỗ đứng an toàn trước động tác mới: R4 trước Lướt Gió; R5 có khe tập riêng trước khi gặp vực thật ở R6.
- Hiệu ứng môi trường đổi một lựa chọn quan sát được: nước dâng ở R7 quyết định đi Đền Trăng hay quay về R6.
- Dạy riêng trước, kết hợp sau: vực R6 chỉ cần Lướt Gió. Phần kết hợp lướt với nước dâng để ở R7, là đường phụ.

### Thay đổi dữ liệu và code khi mở rộng

| Việc | Hiện tại | Cần đổi |
| --- | --- | --- |
| Đơn vị scene | Mỗi vùng một scene `map_section.gd` 960 × 540 | Mỗi phòng một scene `map_section.gd`, thêm thông tin vùng cha và ô lưới (`cell`, `size_cells`) |
| Cổng | `Kind.EXIT` + `target` = ID vùng; điểm đến tìm theo tên vùng xuất phát | `target` = ID phòng. Nhiều cổng cùng nối hai phòng nên tên marker đến phải theo cặp cổng, không theo vùng |
| Đồ thị | `MAPS` trong `map_atlas.gd`, `REGIONS`/`LINKS` trong `map_view.gd` | Chuyển sang tài nguyên chung (vùng → phòng → cổng), đúng gợi ý cuối [atlas.md](../skills/ninja-map-design/references/atlas.md) |
| Bản đồ khu | Vẽ `terrain` của một scene | Ghép `terrain` của mọi phòng theo tọa độ lưới. Khám phá theo phòng hoặc theo ô trong phòng |
| Cửa một chiều, lối tắt | Một cờ `shortcut_open` | Cờ riêng cho từng cửa. Dùng cùng cờ cho đi qua và hiển thị |
| Lưu | `user://map_prototype.cfg` lưu theo ID vùng | Lưu theo ID phòng. Đọc được bản lưu cũ: ánh xạ ID vùng cũ sang phòng chứa marker tương ứng |
| Camera | Cố định theo màn | Camera bám nhân vật và giới hạn theo kích thước phòng (phòng 2–3 màn) |

### Cách thử theo skill

1. Dựng R4–R6 trước bằng `terrain` và marker: đứng ở R4, xuống R5 lấy Lướt Gió, vượt vực R6 bằng điều khiển mặc định từ điểm lấy đà tới điểm đáp.
2. Thêm R7 và thử rơi từ R6: nhân vật phải tới chỗ đứng ổn định, nước dâng phải nhìn thấy trước khi chặn đường.
3. Thêm R8 và cửa sập: thử cả hai chiều, kiểm tra cửa không mở được từ R4.
4. Nối R1–R3, rồi chạy trọn tuyến: đi và về, rơi hoặc hết máu, trở lại checkpoint, lưu rồi mở lại.
5. Mở bản đồ: khám phá phòng còn tối, zoom quanh con trỏ, kéo, định vị, ghim. Đối chiếu bản đồ khu với địa hình trong game.
6. Chạy `godot --headless --path . --script res://tests/smoke.gd`.

### Quyết định đã chốt (2026-12-01)

- Có màn chuyển giữa các phòng (mờ ngắn), không làm liền mạch.
- Dựng trong bản mẫu `world/prototype` trước. Demo chính `demo/forest.tscn` giữ nguyên.
- Chưa lấy luật “bản đồ chỉ cập nhật khi nghỉ ở đèn”: đi tới đâu hiện tới đó.

### Trạng thái trong bản mẫu

Đã dựng 8 phòng ở [world/prototype/maps/forest/](../../world/prototype/maps/forest/), đúng lưới trong sơ đồ. Khác với sơ đồ:

- Lối tắt R8 → R4 là **thang dây**: rơi qua cửa sập ở Cầu Rễ xuống Đèn Bờ Suối bật cờ `forest_rope`, thang dây hiện ra và từ đó đi được hai chiều.
- Chưa làm vách vỡ R3 ↔ R8: hai phòng bị chặn bằng vách ở cả hai phía.
- Bản mẫu chưa có quái, nên Nấm Lùn, Bọ Vỏ Cây và bọ canh cổng chưa xuất hiện. Hốc Bọ dùng điểm học kỹ năng như bản cũ.
- Dưới vực R6 có sương và mặt nước (`drop_hint`) báo rằng rơi xuống không chết; lá ngọc trôi ngang trên vực gợi hướng lướt.
- Đã sửa lỗi icon ở mục 4: mỗi loại marker có hình riêng (thang, học kỹ năng, vật mẫu, đèn, bẫy), chú giải chỉ liệt kê loại có trong khu. Mức zoom bản đồ khu tính theo kích thước thật (100% = như trong game). Hình thức vẫn theo hướng A, chưa đổi sang B/C.

Kiểm tra: `res://tests/prototype_rooms.gd` qua toàn bộ; `res://tests/smoke.gd` qua. Đã chụp lại mọi phòng trong bản chạy Godot 4.7.2 bằng `tests/capture_prototype.gd` trên màn hình ảo. Chưa chơi tay toàn tuyến bằng bàn phím.
