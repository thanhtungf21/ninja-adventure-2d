# Bản đồ mẫu Ninja Adventure 2D

Mở [atlas.tscn](atlas.tscn) trong Godot 4.7.2 và bấm **F6** để chạy từ Làng Đồi Gió hoặc tiếp tục ở checkpoint đã lưu. Bấm **M** để mở bản đồ. Các cảnh có kích thước mẫu 960 × 540. Mỗi cảnh có thể chỉnh địa hình và vị trí điểm tương tác trong Godot.

Rừng Bờ Suối dùng hoạt ảnh đứng thở, chạy và leo trên cả 8 phòng. Bậc Đá Rêu có cột tập dừng ở đỉnh để người chơi tập nhảy rời chỗ bám. Bậc Đá Rêu và Tán Cây Cổ dùng địa hình liền mạch, rễ, dây leo và các cụm cây được bố trí riêng. [Ảnh trong atlas](../../docs/reviews/forest-polish/da-tich-hop.png)

| Bản đồ | Nội dung có thể thử | Ảnh concept |
| --- | --- | --- |
| [Làng Đồi Gió](maps/village.tscn) | Thang tập leo, checkpoint và trạm dịch chuyển đầu tiên | [Sân làng và nhà tập](../../art/concepts/environments/lang-doi-gio.png) |
| [Rừng Bờ Suối](maps/forest/) | 8 phòng trên khung 6 × 3 màn: leo cây lên tán, xuống hốc học Lướt Gió, vượt vực, rơi xuống suối nước dâng, thả thang dây làm lối tắt về đèn | [Rừng trong mưa](../../art/concepts/environments/rung-bo-suoi-mua.png) |
| [Hang Rễ Cổ](maps/cave.tscn) | Thang xuống hang, bẫy phi tiêu, hai vách bật tường, trạm dịch chuyển và cửa hầm mở về làng | [Giếng hang và bậc đá](../../art/concepts/environments/hang-re-co.png) |
| [Đền Trăng](maps/temple.tscn) | Tuyến mái, hành lang có bẫy và đèn làm lộ rương | [Sân đền ban đêm](../../art/concepts/environments/den-trang.png) |
| [Đèo Tuyết](maps/snow.tscn) | Đá bám chân xen băng trượt và các bậc lên cao | [Dốc băng và chòi nghỉ](../../art/concepts/environments/deo-tuyet.png) |
| [Sa Mạc Đá Đỏ](maps/desert.tscn) | Cát làm chậm, gió đổi hướng và đường trên mái phế tích | [Phế tích sa thạch](../../art/concepts/environments/sa-mac-da-do.png) |

- [Bản đồ thế giới mới](../../art/concepts/environments/ban-do-the-gioi-tuong-tac.png), [bản đồ chi tiết Rừng Bờ Suối](../../art/concepts/environments/ban-do-khu-tuong-tac.png) và [góc chơi rộng](../../art/concepts/environments/goc-nhin-rong.png). [Ảnh bố cục sáu cảnh](../../art/concepts/environments/anh-ban-chay.png).
- [Bộ mẫu 2D trong Godot](props.tscn) gồm tám Sprite2D dùng AtlasTexture đặt gốc dưới chân. Có thể sao chép các node này vào một cảnh khác. [Ảnh atlas RGBA](../../art/concepts/environments/bo-mau-dao-cu.png).
- Rừng Bờ Suối chia thành phòng. Đi qua mép trái/phải, rơi xuống lỗ hoặc leo thang qua mép trên để sang phòng kề, có màn mờ ngắn khi chuyển. Mép vùng không có phòng kề sẽ chặn lại. Sơ đồ và tuyến đi: [map-ui-direction.md](../../docs/research/map-ui-direction.md) mục 7.
- Trong Rừng: từ Đèn Bờ Suối xuống lỗ sàn tới Hốc Bọ để học Lướt Gió. Vực Lướt Gió cần nhảy rồi lướt; rơi xuống vực sẽ tới Bậc Suối Ngập, không mất máu. Leo rễ cuối Vực lên Cầu Rễ, rơi qua cửa sập về Đèn để thả thang dây (lối tắt hai chiều từ đó).
- A/D di chuyển, Space nhảy hoặc bật khỏi vách, W/S leo, E tương tác, K Lướt Gió, M xem bản đồ.
- Kích hoạt trạm ở Làng và Hang bằng E. Khi đã mở cả hai, bấm E lần nữa ở trạm, chọn vùng có trạm đích và bấm **Dịch chuyển**. Checkpoint chỉ đổi khi nghỉ tại đèn.
- Trong Hang, đi xuống thang và học Bật Tường. Nhảy áp vách trái trong giếng, bấm nhảy khi đang chạm để bật về phải. Khi chạm vách phải, bấm nhảy lần nữa và tiếp tục giữ phải để đáp lên gờ có trạm.
- Kiểm tra tự động: `godot --headless --path . --script res://tests/prototype_rooms.gd`.
- Chụp từng phòng và bản đồ khu trên màn hình ảo, không bật cửa sổ (dùng Xvfb nếu có, không thì Xephyr gắn vào cửa sổ ẩn): `tools/godot_offscreen.sh --path . --script res://tests/capture_prototype.gd -- <thư mục ra>`.
- Mẫu dùng điểm học kỹ năng để thử địa hình trực tiếp. Tiến trình, checkpoint, trạm và cờ lối tắt được lưu trong `user://map_prototype.cfg` của bản mẫu (phiên bản 2). Bản lưu cũ vẫn mở được: checkpoint Rừng chuyển về Đèn Bờ Suối, vùng khám phá và ghim cũ của Rừng bị bỏ vì lưới đã đổi. Rừng Bờ Suối vẽ nền đất, vách, trần và thang bằng [art/terrain_kit.gd](../../art/terrain_kit.gd): ảnh vẽ ở tỉ lệ cố định rồi lặp lại, không kéo giãn ([ảnh trước/sau](../../docs/reviews/terrain-kit/README.md)). Các vùng khác vẫn đang ở mức dựng thử bố cục và va chạm. PNG concept mô tả chất liệu, ánh sáng và phông nền dự kiến.

## Bản đồ tương tác

- **Thế giới** hiển thị sáu vùng và các tuyến kết nối. Bấm vùng để chọn rồi bấm **Xem vùng**. Trong bản đồ khu, địa hình lấy từ bố cục va chạm của cảnh. Các phần chưa khám phá để trống. Chọn biểu tượng để xem thông tin hoặc truy cập bản đồ của vùng nối đã khám phá.
- Kéo chuột hoặc dùng mũi tên để dịch khung nhìn. Cuộn để phóng quanh con trỏ hoặc dùng **+ / −** để phóng quanh giữa khung. **F** trở về vị trí hiện tại. Đóng rồi mở lại trong phiên chơi sẽ giữ góc xem của từng vùng.
- Nhấp chuột phải để đặt hoặc bỏ ghim trên phần khu đã khám phá. Ghim và tiến độ khám phá được lưu cùng bản mẫu.
- Camera trong cảnh mặc định 90%, cho thấy thêm khoảng 11% chiều rộng. Bấm **F2** để đổi giữa góc rộng và góc gần.

Giữ mức thu phóng khi mở lại và dùng biểu tượng tương tác là các điểm tham chiếu từ Ori. Ghim cá nhân và đường tắt mở theo khám phá là các điểm tham chiếu từ Hollow Knight. [Ghi chú cập nhật Ori](https://www.orithegame.com/known-issues-bug-status-report/) · [Ghim bản đồ của Team Cherry](https://www.teamcherry.com.au/blog/the-grimm-troupe-descends) · [Thiết kế Forgotten Crossroads](https://www.teamcherry.com.au/blog/the-forgotten-crossroads-a-hollow-knight-tour)

## Nguồn ảnh

Dùng công cụ ImageGen tích hợp với [ảnh Rừng Bờ Suối đã duyệt](../../art/forest_reference.png) làm tham chiếu. Ba ảnh concept ghép được cắt tại đường giữa thành sáu PNG. Bộ đạo cụ giữ kênh alpha của ảnh tạo.

### Làng Đồi Gió và Rừng Bờ Suối

> Use case stylized-concept. For the original Ninja Adventure 2D Godot project. Input file is the approved Forest Bank look reference, use it directly for the pixel-art scale, natural materials, layered depth and flat side-on gameplay framing. Produce a SQUARE image with exactly two landscape 2:1 pixel-art gameplay environment studies stacked vertically, clean horizontal seam exactly at 50% height, edge to edge, no border. Both panels independently composed, full width, platformer 2D side elevation, large discrete pixels and muted palette, nearest-neighbor crisp. Darker foreground edges and softer low-contrast distance, full clear playable silhouettes and horizontal landable ledges. One small dark indigo ninja with rust scarf per panel for scale, around 15% of that panel height. No writing, HUD, watermarks, top-down or isometric perspective. TOP: Làng Đồi Gió, warm East Asian foothill village, timber dojo with green roof and a clear flat courtyard, short wooden ladder to watch platform left, amber checkpoint lantern and circular jade travel seal in a timber arch right, no magic bloom, misty distant hills. BOTTOM: Rừng Bờ Suối, rain variant of the approved bamboo forest, foreground climbable tree with rope wraps and landable branches, slate mossy banks on both sides of a clearly visible river gap, amber lantern at left takeoff, shallow stepping stones and blue rain, strong readable route edges.

### Hang Rễ Cổ và Đền Trăng

> Use case stylized-concept. For the original Ninja Adventure 2D Godot project. Input file is the approved Forest Bank look reference, use it directly for the pixel-art scale, natural materials, layered depth and flat side-on gameplay framing. Produce a SQUARE image with exactly two landscape 2:1 pixel-art gameplay environment studies stacked vertically, clean horizontal seam exactly at 50% height, edge to edge, no border. Both panels independently composed, full width, platformer 2D side elevation, large discrete pixels and muted palette, nearest-neighbor crisp. Darker foreground edges and softer low-contrast distance, full clear playable silhouettes and horizontal landable ledges. One small dark indigo ninja with rust scarf per panel for scale, around 15% of that panel height. No writing, HUD, watermarks, top-down or isometric perspective. TOP: Hang Rễ Cổ, underground through-cut cave cross section, roots weave through layered rock, short timber ladder, two facing vertical slate wall faces for wall jumps, clearly readable staggered steps and resting ledge, amber lamps and iron slit trap in low side passage, cool blue-green depths. BOTTOM: Đền Trăng, midnight indigo hillside shrine in profile, walkable terrace and rooftops at distinct elevations, amber lamps on carved posts, muted jade seal, bright moon behind clouds, entrance on right, visible roof edges.

### Đèo Tuyết và Sa Mạc Đá Đỏ

> Use case stylized-concept. For the original Ninja Adventure 2D Godot project. Input file is the approved Forest Bank look reference, use it directly for the pixel-art scale, natural materials, layered depth and flat side-on gameplay framing. Produce a SQUARE image with exactly two landscape 2:1 pixel-art gameplay environment studies stacked vertically, clean horizontal seam exactly at 50% height, edge to edge, no border. Both panels independently composed, full width, platformer 2D side elevation, large discrete pixels and muted palette, nearest-neighbor crisp. Darker foreground edges and softer low-contrast distance, full clear playable silhouettes and horizontal landable ledges. One small dark indigo ninja with rust scarf per panel for scale, around 15% of that panel height. No writing, HUD, watermarks, top-down or isometric perspective. TOP: Đèo Tuyết, rocky snowy mountain pass, textured dark footholds alternating with pale blue ice plates at different elevations, windblown pine silhouettes, two-facing cliff walls, warm amber rest lantern shelter. BOTTOM: Sa Mạc Đá Đỏ, ochre-red desert ruins, broken yet readable flat sandstone rooftops for upper route, lower sandy basin, wind shown by fine sand and torn cloth strips, weathered stone and geometric relief, late sunlight, no pyramids.

### Tám mẫu đạo cụ

> Use case stylized-concept. Refer directly to the approved Forest Bank image for the original game's strict flat side-on pixel art and warm wood and slate assets. Pixel art asset sample sheet on genuinely transparent background, no text, no UI, no shadow outside sprites. Exactly 8 separate sprites with generous clear gutters, in 4 columns and 2 rows. Top left to right: amber lantern attached to timber post with base, green jade seal in timber portal arch, simple straight wooden ladder, tree trunk with wrapped rope and one branch. Bottom left to right: gray mossy cave ledge block, cold snow and ice ledge block, red sandstone ledge block, gray stone wall insert with dark mechanical trap slit. Each sprite isolated with clean alpha, no touching neighboring cells. Orthographic profile, broad pixel clusters, consistent scale, horizontal flat top on each ledge.
