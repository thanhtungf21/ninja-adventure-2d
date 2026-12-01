# Hướng dẫn thiết kế và tích hợp

## Chuẩn chung

Ảnh nguồn đã duyệt nằm ở `art/forest_reference.png`. Khung trên là cảnh chém Nấm Lùn. Khung dưới là Lướt Gió qua suối. Xem từng khung ở đúng tỉ lệ. Ảnh chứa cả hai cảnh theo chiều dọc.

- Màn chơi dùng pixel art đi ngang, viewport logic 960 × 540 và lọc gần nhất cho các lớp pixel art. Hình dáng và tư thế phải đọc được khi xem trong gameplay và khi thu nhỏ. Dùng mảng màu đủ lớn, độ tương phản rõ ở lớp tương tác, ít chi tiết ở xa.
- Rừng Bờ Suối dùng đồi xanh sương, tre chia đốt, đá phiến xám xanh, rêu vàng ô-liu, cây tiền cảnh sẫm và gỗ ấm. Đèn hồi sinh dùng hổ phách, cổng gỗ có dấu vòng màu ngọc và mặt suối có vệt gợn ngang. Mỗi map mới có thể dùng bảng màu riêng, giữ thứ tự đọc đường đi, vật tương tác, nhân vật và phông nền.
- Bản cũ lệch mẫu vì chỉ giữ màu nền rồi giản lược hình dáng, camera và vật liệu. Dùng hình dáng đã duyệt và sprite tích hợp làm mốc. Trong cảnh chém đã duyệt, Ninja cao gần 20% khung. Bản chơi sửa đạt khoảng 17% ở tình huống tương ứng. Đây là mốc đối chiếu cho cảnh đó. Cảnh vượt vực cần mở rộng khung để thấy cả điểm lấy đà và điểm đáp.
- `art/forest_actors.png` chứa sprite nhân vật và quái. `art/forest_props.png` chứa đạo cụ. `art/forest_reference.png` còn là nguồn vùng texture của đá, nước và cây. Mỗi vùng atlas cần khoảng trong suốt đủ để sprite liền kề không lọt vào khung. Kiểm tra alpha thật, không dùng nền ô caro in sẵn.
- Khi tạo raster mới, lưu file nguồn hoặc atlas đã dùng dưới `art/` và ghi xuất xứ cùng prompt nếu có. `dist/` chứa bản xuất và ảnh nghiệm thu cục bộ. Phần tái tạo bắt buộc cần nằm trong mã nguồn của repo.

## Thêm nhân vật hoặc tư thế

1. Chốt dáng, điểm nhận diện và cách đọc hướng nhìn. Ninja hiện có tóc buộc, áo chàm, dải khăn đất nung, băng tay kem, kiếm gỗ bản rộng. Lấy dáng đó làm chuẩn nếu đang thay sprite của cùng nhân vật.
2. Đặt baseline chân chung, hướng mẫu sang phải, pivot tay cầm theo từng khung. Các trạng thái cần ưu tiên theo hành động hiện có gồm đứng, chạy, nhảy lên, rơi, ngồi, chuẩn bị chém, chém, hồi đòn, đỡ, lướt và trúng đòn. Khi cần nhiều khung, giữ chiều cao thân, mặt và phụ kiện nhất quán qua chu kỳ.
3. `art/actor_art.gd` là điểm gắn vùng atlas và pivot. `demo/ninja.gd` quyết định pose theo vật lý và trạng thái. Visual gắn theo `active_from` và `active_to` trong `WeaponProfile` của vũ khí đang cầm (`items/weapon_profile.gd`, tài nguyên ở `items/data/profiles/`) ở đòn thường. Cùng sprite chạy được khi lật trái và phải, với khăn, vũ khí và hiệu ứng đi đúng hướng.
4. Thử đứng sát mép, đổi hướng, ngồi dưới bậc thấp, chạy, chém theo hai hướng, đỡ, lướt và nhận đòn. Kiểm tra khoảng trống trên đầu và tâm bàn chân khi thay tư thế.

## Thêm hoặc thay trang bị nhìn thấy trên người

1. Xác định slot hiện có trong `items/item_data.gd` và cơ chế thay/đổi trong `items/equipment.gd`. Tài nguyên dữ liệu nằm tại `items/data/`. Thêm ID mới vào đường tra cứu của `items/item_db.gd` nếu tạo tài nguyên mới. Khi thay đồ họa cho đồ đã có, giữ nguyên ID và kiểu slot để bản lưu tiếp tục đọc được.
2. Với bộ sprite mới, tách lớp thân, vũ khí và phụ kiện. Vẽ icon của đồ từ cùng hình dáng và chất liệu với đồ cầm trong game. Với atlas cũ có kiếm vẽ sẵn, `art/actor_art.gd` có vùng kiếm cho các pose cần thay. Kiểm lại vùng che khi atlas đổi; kiếm phải biến mất khi tháo và không xóa tay cầm.
3. Kiếm Gỗ bản rộng, đầu tù, màu gỗ mật. Kiếm Tre mảnh hơn với đốt sáng và chuôi quấn. Nón cần khớp mốc đầu, áo giữ các vùng vải chính, giày khớp các chân đặt đất. Giữ hình dáng tương ứng trong thế giới, ô túi và bản xem trước nhân vật. `ui/icons.gd`, `ui/palette.gd` và `demo/game_menu.gd` dùng cùng dữ liệu vật phẩm để thể hiện.
4. Thử có đồ, không có đồ và đổi giữa hai món. Thử trên hướng trái/phải, tư thế đỡ và ra đòn. Kiểm tra nhặt, mặc, tháo, hiển thị chỉ số và tải lại với save có món cũ khi có đổi đăng ký hoặc dữ liệu đồ.

## Thêm hoặc thay map

1. Chọn 1–2 khung mốc có ý nghĩa chơi, ví dụ giao chiến ở bậc đá hoặc chuyển bờ ở vực. Dựng địa hình có thể kiểm tra đường đi và khoảng nhảy trước khi vẽ nền. Dùng nền xa ít tương phản, trung cảnh có chiều sâu, lớp chơi có viền đặt chân, tiền cảnh để ở rìa.
2. Rừng hiện tại đặt hình vẽ trong `art/forest_art.gd`, hình học chơi và camera trong `demo/forest.gd`. Map mới có thể dùng `TileMapLayer` hoặc sprite theo hình học của cảnh. Mép đá, vùng va chạm và đường viền trên tab Bản đồ cần khớp. Dùng lại hình dáng của vật tương tác ở marker. `demo/forest.gd` cung cấp marker, `world/area_map.gd` giữ dữ liệu khám phá và `demo/game_menu.gd` vẽ chúng.
3. Kiểm tra nơi camera chuyển khung, hai đầu màn và các khoảng trống giữa lớp ảnh. Nối nước và vách đá ở sau đường viền bờ để cạnh texture không lộ khi camera dịch. Camera và đạo cụ dẫn mắt tới điểm lấy đà, điểm đáp, mục tiêu và cửa.
4. Chạy từ đầu đến hết. Chụp các khung mốc trong game, thử rơi và hồi sinh, kiểm tra điểm đáp, tầm nhìn đối thủ và bản đồ đã khám phá. Nếu có thay UI, thử cả bàn phím và cảm ứng khi bản đó được hỗ trợ.

## Thêm hoặc thay quái

1. Xác định hành vi cần đọc từ xa trước khi vẽ. Nấm Lùn thấp, mũ nấm hạ và ép xuống trước khi bật. Bọ Vỏ Cây thân dài, mai vân gỗ, ghì chân và nén thân trước khi lao. Quái mới có dáng chuẩn bị riêng để nhận ra ngay cả khi bỏ màu.
2. Dùng `enemies/enemy.gd` và tài nguyên `enemies/data/` để chọn đúng trạng thái đi tuần, tiếp cận, chuẩn bị, tấn công, hồi, khựng và choáng. Vẽ theo pivot chân và hướng di chuyển. Kiểm tra cả frame báo đòn đầu tiên, đòn đang hoạt động và tư thế hồi.
3. Kiểm chứng vùng trúng đòn trên cả hai hướng, đặc biệt với mai, sừng, đuôi hoặc khói kéo dài. Giữ đầu quái và tín hiệu chuẩn bị dễ thấy cả khi có hiệu ứng người chơi. Nếu đụng tới dữ liệu, thử ngắt đòn hoặc đỡ đòn tùy loại quái, chết, rơi đồ và hồi sinh theo luật của map.

## Yêu cầu khi tạo atlas bằng công cụ ảnh

- Với nhân vật, dùng ảnh duyệt làm nguồn hình dáng và chất liệu. Mô tả rõ nhân vật quay sang phải, thứ tự các pose, gốc chân lặp lại, khoảng chừa từng ô và alpha thật. Để vũ khí tách riêng nếu sẽ đổi đồ. Sau khi nhận hình, đo vùng pixel có alpha của mỗi sprite và chọn pivot từ chân trong chính hình nhận được.
- Với map, tách nền chạy chậm, đá/sàn đi được, vật tương tác và tiền cảnh theo chức năng. Yêu cầu đỉnh sàn nằm ngang, viền đá đọc rõ và đạo cụ có alpha. Mở ảnh thật ở tỉ lệ game để phát hiện cây hay đá từ ô lân cận lọt vào vùng cắt.
