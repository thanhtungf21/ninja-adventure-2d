# Dùng chung nhân vật và HUD giữa hub và Rừng Bờ Suối

**Bản mẫu chờ duyệt.** Scene demo hiện gắn HUD vào ninja chiến đấu, còn atlas có giao diện và số máu riêng. Bản thử lấy `Ninja`, HUD, menu và hoạt ảnh của demo làm gốc. Làng Đồi Gió dùng làm hub, nối với Cửa Rừng và tám phòng có sẵn trong atlas. Nhân vật tiếp tục dùng cùng trang bị, HP, mana, túi đồ và kỹ năng khi qua cửa.

- [Hub hiện tại bên trái, hub dùng HUD demo bên phải](so-sanh-hub.png).
- [Demo ngắn bên trái, Cửa Rừng có HUD và chiến đấu bên phải](so-sanh-hud-va-chien-dau.png).
- [HUD trên Tán Cây Cổ](hud-tren-tan-cay.png) và [túi đồ sau khi qua phòng](tui-do-sau-chuyen-phong.png).

Mở [preview.tscn](../../../art/concepts/shared-adventure/preview.tscn) rồi bấm **F6**. Từ hub, đi phải tới cổng Rừng Bờ Suối và bấm **E**. Dùng **J** để chém, **L** để đỡ, **Tab** để mở menu và **M** để mở bản đồ trong HUD của demo. Cửa Rừng có Nấm Lùn. Hốc Bọ có Bọ Vỏ Cây và Mảnh Vỏ Cây để mở Lướt Gió. Cột tập và cây cổ dùng **W/S** để leo.

## Phạm vi tích hợp

Bản thử dùng một ninja và một HUD trong cả phiên. Atlas điều phối cửa, checkpoint, bản đồ, trạm và phần leo. HUD dùng bản đồ phòng theo dữ liệu khám phá của atlas. Hồ sơ thử giữ tiến trình nhân vật, phòng đã khám phá, checkpoint, trạm và chiến đấu ở hai điểm mẫu.

Phần cần làm trước khi đổi đường vào game gồm chuyển dữ liệu từ hai bản lưu cũ, đưa các cuộc chạm trán và phần thưởng còn lại của demo vào tuyến rừng, kiểm tra các vùng ngoài rừng và rà điều khiển cảm ứng. [Đặc tả kỹ thuật](../../design/technical-design.md)

## Chụp và kiểm tra

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_shared_adventure.gd -- res://docs/reviews/shared-adventure
```

Script kiểm tra chuyển từ Làng Đồi Gió sang Cửa Rừng bằng phím tương tác, đòn đánh trúng Nấm Lùn, hạ Bọ Vỏ Cây, nhặt mảnh để mở Lướt Gió, trở lại từ bản lưu và giữ cùng nhân vật khi leo cột, leo cây hoặc vượt vực. Ảnh chụp ở khung 960 × 540 trên desktop ẩn Windows.
