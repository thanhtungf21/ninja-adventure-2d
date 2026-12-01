# Nón Vải ôm đầu

[Ảnh cận cảnh](can-canh.png) · [Ảnh trong khung chơi](trong-game.png). Cột trái là mũ của bản mẫu trước. Cột phải là Nón Vải mới. Từ trên xuống gồm đứng thở, chạy về trái và chém về phải. Mỗi cặp dùng cùng bộ đồ, góc nhìn và khung hoạt ảnh.

Nón cũ nằm cao trên đỉnh tóc. Nón Vải mới hạ vành xuống theo đường trán và thái dương, dùng bóng và các nếp vải để cho thấy form ôm đầu. Bản tóc khi đội nón bỏ phần đỉnh bị che, giữ búi tóc và tóc mai. Mép nón sau được vẽ trước tóc. Vành trước được vẽ sau tóc. Cả ba lớp dùng cùng mốc và phép xoay của đầu. [Mã bản mẫu](../../../art/concepts/layered-ninja/cloth_hat.gd)

Phương án này giữ dáng nón vải thấp. Mũ giáp kín có thể dùng bản tóc khác để che cả búi. Mẫu hiện thử trên đầu Ninja đang dùng và ba động tác. Cần duyệt hình dáng trước khi tích hợp, sau đó kiểm tra thêm tư thế cúi, đỡ và leo vách.

Để chụp lại qua màn hình ảo:

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_layered_ninja.gd -- --hat docs/reviews/fitted-cloth-hat
```
