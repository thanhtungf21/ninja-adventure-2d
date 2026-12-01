# Bộ địa hình Rừng Bờ Suối: nền đất, đá, vách, thang

Trạng thái: **ĐÃ DUYỆT HƯỚNG B VÀ TÍCH HỢP** (2026-12-01). Ảnh trong thư mục này chụp cùng vị trí với `tests/capture_prototype.gd`: trái là trước, phải là sau khi tích hợp. Tên file theo thứ tự chụp (`00_forest_gate.png` … `11_forest_roots.png`).

- Mã: [`art/terrain_kit.gd`](../../../art/terrain_kit.gd). Phòng rừng gọi nó trong `_draw_forest_terrain` của [`map_section.gd`](../../../world/prototype/map_section.gd), còn thang và thang dây (marker có `requires`) gọi trong [`map_marker.gd`](../../../world/prototype/map_marker.gd). Thang ở mọi vùng đều dùng thang mới.
- Đã xử lý thêm khi tích hợp: trần vẽ thành đá treo có rêu rủ (Hốc Bọ). Nước suối giờ vẽ trước chân đá.
- Còn lại: dương xỉ cam ở đầu khối lặp nhiều, vách đá xếp còn đều, vài mối nối nhẹ ở điểm lặp. Gờ mỏng đặt sát mặt đất (Cửa Rừng) trông như một khối liền.

## Vì sao bản demo đầu đẹp hơn

Bản demo (`demo/forest.gd`) vẽ bờ đá bằng hình dáng cắt từ ảnh duyệt ở **tỉ lệ gần gốc (~0,85)**: mép bo, rêu rủ và đá to ngang Ninja. Phòng bản mẫu (`world/prototype/map_section.gd`) lại vẽ mọi `Rect2` bằng cách kéo một ô nhỏ `SHELF` 168 × 53 px cho vừa khối:

1. **Texture bị kéo giãn.** Khối 520 × 125 phóng ô nguồn lên ~3 lần, mỗi pixel vẽ thành ô 12–14 px. Nhân vật và phông tre vẫn ~4 px, nên lớp nền trông mờ và vỡ. Đây là lỗi chính.
2. **Mép hình chữ nhật cứng.** Không có đầu khối bo, rêu tràn hay cỏ nhô, nên mép vực và mép gờ giống hộp màu.
3. **Gờ mỏng bị ép dẹt.** Khối cao 18–22 px nén cả ô đá, chỉ còn vệt xanh xám.
4. **Vách lặp sọc.** Vách cao xếp lại cùng một dải `SHELF`, tạo sọc ngang đều.
5. **Thang bị kéo theo chiều cao.** Ảnh thang 5 bậc kéo lên 200–470 px khiến bậc thưa và to bất thường. Thang dây lối tắt nhìn giống hệt thang gỗ.

## Bộ khối ghép (hướng B)

- **Không kéo giãn.** Khối gờ rêu có alpha trong `art/forest_props.png` vẽ ở tỉ lệ cố định 1,0, đá xếp trong ảnh duyệt ở 0,85. Cỡ pixel đồng đều với Ninja.
- **Ghép 3 phần.** Đầu trái → đoạn giữa lặp → đầu phải. Hai cột ở điểm lặp (165 và 513) được chọn bằng script vì khớp màu nhất, nên mối nối ít lộ. Khối hẹp như đá kê 60 px dùng nửa đầu trái và nửa đầu phải.
- **Mép theo hàng xóm.** Chỉ mép lộ ra (trong phòng, không áp sát khối cao hơn) mới có đầu bo. Mép chạm biên phòng hoặc nối khối khác thì lặp tiếp. Khối cao vẽ sau khối thấp nên bậc đá đọc như bậc phía trước.
- **Gờ mỏng.** Dải rêu trên + chân đá bo ngay dưới, dày ~90 px để nhìn ra phiến đá. Va chạm giữ nguyên 18–22 px.
- **Vách.** Đá xếp so le, viền tối hai mép, rêu bám thưa. Mặt trên có rêu khi lộ.
- **Đất sâu.** Đá lặp và tối dần theo độ sâu.
- **Thang gỗ.** Vẽ theo lưới 4 px, bậc cách đều 24 px, buộc dây ở mối. Cao bao nhiêu cũng không giãn bậc.
- **Thang dây.** Hai thừng xoắn, thanh gỗ nhỏ, móc treo, hơi võng. Khác thang gỗ để báo đây là lối tắt.
- Va chạm, marker, dữ liệu phòng và bản lưu **không đổi**.

### Ghi chú bản mẫu ban đầu

- Trần (Hốc Bọ) đang vẽ như mặt đất. Cần kiểu "đá treo" có rêu rủ xuống.
- Nước suối nằm sau đá. Cần vẽ lại một lớp mặt nước phía trước chân đá cho phòng ngập.
- Dương xỉ cam ở đầu khối lặp lại nhiều. Cần thêm 1–2 biến thể đầu khối hoặc đổi màu theo vị trí.
- Vách đá xếp còn đều. Cần nguồn đá vách riêng.
- Vẫn còn vài mối nối dọc nhẹ ở điểm lặp, chủ yếu thấy khi soi kỹ.

## Các phương án

| Phương án | Người chơi thấy | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **A. TileSet + Terrain của Godot** (`TileMapLayer`, ô 16/32 px, tự nối mép) | Đẹp và đều nhất, thêm được góc trong, dốc và trang trí theo ô | Cao: phải vẽ hoặc tạo bộ ô 47 kiểu cho mỗi vùng, đổi dữ liệu phòng từ `Rect2` sang ô | Đổi pipeline map, bản đồ khu đang đọc `terrain` phải viết lại |
| **B. Bộ khối ghép (bản mẫu này)**: giữ `Rect2`, vẽ 3 phần ở tỉ lệ cố định | Gần chất lượng demo đầu ngay trên 8 phòng hiện có | Thấp–vừa: thay `_draw` của `map_section.gd` và `map_marker.gd`, thêm biến thể | Mối nối nhẹ. Mỗi vùng mới cần một khối gờ có alpha |
| **C. Vẽ tay cả phòng** (mỗi phòng một ảnh nền như demo) | Đẹp nhất từng khung | Rất cao, mỗi lần sửa bố cục phải vẽ lại | Ảnh lệch va chạm, khó mở rộng 6 vùng |

**Khuyến nghị: B ngay bây giờ** (đã có bản mẫu). Khi bố cục các vùng ổn định thì chuyển dần sang **A** cho vùng mới. Dữ liệu khối của B ánh xạ được sang ô.

## Tham khảo

- [Red Blob Games – Autotile](https://www.redblobgames.com/articles/autotile/claude/): so sánh 4-bit, blob 47 ô và dual-grid 16 ô. Dual-grid tốn ít công vẽ nhất, đáng dùng nếu chọn A.
- [NESdev – Drawing terrain](https://nesdev.org/wiki/Drawing_terrain): chép vết nứt từ ô cạnh sang ô góc, xem trước khi lặp 3 × 3. Đã áp khi chọn điểm lặp.
- [Boris the Brave – Beyond Basic Autotiling](https://www.boristhebrave.com/2021/09/12/beyond-basic-autotiling/): phần lớn ô trong bộ autotile được sao chép hoặc xoay từ ô khác, nên ít ô vẽ tay vẫn đủ.
- [Excalibur – Dual tilemap](https://excaliburjs.com/blog/Dual%20Tilemap%20Autotiling%20Technique): tách lưới va chạm khỏi lưới hình, giống cách B giữ `Rect2` va chạm và vẽ riêng.
- [Godot 4.7 – Using TileSets](https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilesets.html): terrain set, Match Corners and Sides, dùng cho phương án A.
