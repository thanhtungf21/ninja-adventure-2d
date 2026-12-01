# Dùng chung nhân vật và HUD giữa hub và Rừng Bờ Suối

**Đã tích hợp vào luồng F5.** Các ảnh so sánh ghi lại atlas và demo trước khi hợp nhất, đối chiếu với bản thử dùng `Ninja`, HUD, menu và hoạt ảnh của demo. Làng Đồi Gió dùng làm hub, nối với Cửa Rừng và tám phòng có sẵn trong atlas. Nhân vật tiếp tục dùng cùng trang bị, HP, mana, túi đồ và kỹ năng khi qua cửa.

- [Hub hiện tại bên trái, hub dùng HUD demo bên phải](so-sanh-hub.png).
- [Demo ngắn bên trái, Cửa Rừng có HUD và chiến đấu bên phải](so-sanh-hud-va-chien-dau.png).
- [HUD trên Tán Cây Cổ](hud-tren-tan-cay.png) và [túi đồ sau khi qua phòng](tui-do-sau-chuyen-phong.png).

Chạy **F5** để vào game. [Scene thử](../../../art/concepts/shared-adventure/preview.tscn) dùng cùng mã và giữ hồ sơ thử riêng khi chạy bằng **F6**. Từ hub, đi phải tới cổng Rừng Bờ Suối và bấm **E**. Dùng **J** để chém, **L** để đỡ, **Tab** để mở menu, **M** để mở bản đồ phòng và **F3** để mở bản đồ thế giới. Cửa Rừng có Nấm Lùn. Hốc Bọ có Bọ Vỏ Cây và Mảnh Vỏ Cây để mở Lướt Gió. Cột tập và cây cổ dùng **W/S** để leo.

## Phạm vi tích hợp

Game dùng một ninja và một HUD trong cả phiên. Atlas điều phối cửa, checkpoint, bản đồ, trạm và phần leo. HUD dùng bản đồ phòng theo dữ liệu khám phá của atlas. Hồ sơ giữ tiến trình nhân vật, phòng đã khám phá, checkpoint, trạm và chiến đấu ở hai điểm đã duyệt.

Các cuộc chạm trán và phần thưởng khác của màn ngắn vẫn có trong scene demo. [Đặc tả kỹ thuật và quy tắc chuyển bản lưu](../../design/technical-design.md)

## Chụp và kiểm tra

```sh
godot --headless --path . --script res://tests/capture_shared_adventure.gd
tools/godot_offscreen.sh --path . --script res://tests/capture_shared_adventure.gd -- res://dist/shared-adventure-integrated
```

Script kiểm tra chuyển từ Làng Đồi Gió sang Cửa Rừng bằng phím tương tác, đòn đánh trúng Nấm Lùn, hạ Bọ Vỏ Cây, nhặt mảnh để mở Lướt Gió, trở lại từ bản lưu và giữ cùng nhân vật khi leo cột, leo cây hoặc vượt vực. Ảnh chụp ở khung 960 × 540 trên desktop ẩn Windows.
