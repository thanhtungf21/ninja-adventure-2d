# Bậc Đá Rêu và Tán Cây Cổ

**Đã tích hợp vào atlas Rừng Bờ Suối.** Bậc Đá Rêu dạy leo trong một đoạn đất bằng. Tán Cây Cổ dùng cùng động tác để vượt mép phòng và nhảy lên gờ đá. [Ảnh tại Tán Cây Cổ trong atlas](da-tich-hop.png)

## Lần chỉnh môi trường

- **Bậc Đá Rêu** dùng một mặt cắt liên tục cho cả cụm bậc. Phiến đá đổi kích thước, góc và vùng lấy texture theo từng mảng. Cỏ mọc thưa dọc mép, rễ bám qua chỗ đổi cao độ và trải từ chân cây vào nền đá. Bụi tre thấp và dương xỉ tập trung quanh bậc, cột leo và chân cây.
- **Tán Cây Cổ** dùng hai gờ đá có chân thuôn khác nhau, dây leo rủ theo mép gờ và rễ kéo gờ chính về vách. Các tán lá rộng nằm ở lớp xa, với một bụi tre mảnh để tách lớp. Hai phòng dùng một lớp núi tre liên tục cho mỗi khung camera.
- Mặt đỡ và mép leo bám theo va chạm gốc. Phần bo mép, rêu và rễ là lớp vẽ trong bản thử. Phương án này dùng vùng mẫu từ tranh Rừng Bờ Suối đã duyệt, phối với hình phiến đá và cây đặt riêng theo từng phòng.

## Tham khảo và cách áp dụng

- **Ori**. Tách lớp núi tre ở xa, thân cây trung cảnh và mặt đá nơi người chơi đặt chân. Nền xa dịch nhẹ khi camera đi ngang. Bậc Đá Rêu có ánh ấm ở tuyến chính, Tán Cây Cổ có sương xanh và nhánh tối ở rìa. [Ảnh gameplay chính thức](https://www.orithegame.com/media/)
- **Hollow Knight**. Dùng chi tiết môi trường để nhấn mạnh cảm giác chạm. Bụi từ chân khi chạy và đáp, lá rơi từ cây, vụn gỗ ở cột. Tán và cột rung nhẹ theo nhịp tay bám. [Team Cherry giới thiệu Green Path](https://www.teamcherry.com.au/blog/the-green-path-a-hollow-knight-tour)
- **Ninja School**. Lấy bối cảnh tập luyện ninja làm gợi ý cho một cột gỗ quấn dây thấp trên nền an toàn. Các đai dây của cột và mấu bám trên thân cây dùng cùng màu sáng để người chơi nhận ra chỗ leo. [Giới thiệu của TeaMobi](https://play.google.com/store/apps/details?hl=vi&id=com.team.njonline)

## Xem và chơi thử

- [Bậc Đá Rêu](so-sanh-bac-da.png), [leo cây cổ](so-sanh-leo-cay.png) và [Tán Cây Cổ](so-sanh-tan-cay.png). Mỗi ảnh ghép bản hiện tại bên trái và bản thử bên phải, mỗi nửa 960 × 540.
- [Mối nối giữa các cao độ đá ở Bậc Đá Rêu](so-sanh-moi-noi.png). Khung này lùi sang trái để thấy cùng lúc bậc lên và mép xuống cạnh cột tập.
- [Ảnh động đứng, chạy, leo cột và leo cây](dung-chay-va-leo.png). Nếu trình xem chỉ hiện khung đầu, mở PNG trong trình duyệt.
- [Cận cảnh một nhịp đứng thở](can-canh-dung-yen.png) và [cận cảnh chạy](can-canh-chay.png), quay trực tiếp tại Bậc Đá Rêu trong atlas. Nhịp thở kéo dài 2,5 giây và giữ bàn chân ở điểm đứng.
- Mở [atlas.tscn](../../../world/prototype/atlas.tscn) và bấm **F6** để chơi theo tiến trình. Từ Làng Đồi Gió, qua Cửa Rừng rồi đi phải tới Bậc Đá Rêu. [Scene thử nhanh](../../../art/concepts/forest-polish/preview.tscn) vào thẳng đoạn cột tập. Giữ **W/S** để leo lên hoặc xuống, bấm **Space** để rời chỗ bám. Leo cây qua mép trên để sang Tán Cây Cổ.

Cột có đai dây và cây có mấu bám màu gỗ. Nhân vật dùng tư thế leo, hạt bụi, nhịp chạy và đứng thở trên cả 8 phòng rừng. Bộ đồ họa địa hình mới áp dụng ở Bậc Đá Rêu và Tán Cây Cổ. Sáu phòng còn lại cần bố cục cây, đá và ánh sáng riêng trước khi áp dụng.

## Tái tạo ảnh

```sh
tools/godot_offscreen.sh --path . --script res://tests/capture_forest_polish.gd -- res://docs/reviews/forest-polish res://dist/forest-polish-frames
node tests/pack_layered_ninja_preview.mjs dist/forest-polish-frames docs/reviews/forest-polish --forest-polish
```

Máy Windows hiện tại chụp trên desktop ẩn bằng Godot 4.7.2 vì thiếu Xvfb và Xephyr. Script xác nhận ninja đứng, chạy, leo cột, leo cây, chuyển phòng và nhảy đáp lên bệ đá ở Tán Cây Cổ.
