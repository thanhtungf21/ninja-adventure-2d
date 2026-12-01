# Nón vải chàm trong Rừng Bờ Suối

[Ảnh cận cảnh](can-canh.png) · [Ảnh ở kích thước chơi](trong-game.png). Cột trái là bản Nón Vải tím đã thử. Cột phải là bản chàm. Từ trên xuống là đứng, chạy sang trái và chém sang phải. Hai cột dùng cùng sprite Ninja và nền rừng trong game.

Ninja trong ảnh duyệt có áo chàm, khăn đỏ đất và bóng tối ám tím. Bản này lấy các tông đó làm mốc. Mũ có vành gấp màu chàm trầm, điểm chỉ màu nâu đất và vài mảng sáng lệch về phía trên. Các nếp vải ngắt quãng theo mặt phẳng gấp, thay cho các dải sáng chạy đều theo đường viền. Mặt, tóc mai và búi tóc vẫn đọc được ở khung chơi. [Ảnh Rừng Bờ Suối đã duyệt](../../../art/forest_reference.png) · [Cách gom mảng sáng tối của Pedro Medeiros](https://saint11.art/pixel_art_articles/article4/) · [Các bài thực hành về vải và đường viền](https://saint11.art/blog/pixel-art-tutorials/)

Bản mẫu vẽ nón ở độ phân giải 23 × 13 pixel rồi đặt riêng theo mốc đầu của từng tư thế trong atlas. Mũ chạy theo phép lật và độ nghiêng của thân. Nếu cần một món đồ nổi bật hơn, có thể dành vành sáng hoặc giáp cứng cho món cấp cao, giữ Nón Vải phổ thông ít tương phản. Mẫu này chờ duyệt trước khi thêm các tư thế còn lại và tích hợp.

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_layered_ninja.gd -- --forest-hat docs/reviews/forest-cloth-cap
```
