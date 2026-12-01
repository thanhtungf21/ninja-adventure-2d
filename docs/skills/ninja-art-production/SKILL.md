---
name: ninja-art-production
description: Thiết kế và tích hợp sprite nhân vật, trang bị nhìn thấy trên người, quái, map và UI trong màn chơi của Ninja Adventure 2D. Dùng khi làm mới hoặc thay thế tài nguyên hiển thị, sửa góc camera, hoặc đưa concept đã duyệt vào Godot.
---

# Sản xuất đồ họa Ninja Adventure 2D

Áp dụng trong repo Ninja Adventure 2D. Xác định gốc repo có `project.godot` và `demo/forest.tscn` trước khi dùng các đường dẫn `res://`.

1. **Đối chiếu trước khi vẽ.** Mở ảnh Rừng Bờ Suối đã duyệt tại `art/forest_reference.png`, hoặc ảnh duyệt mới hơn cho đúng khu vực. Xem màn Godot ở đoạn liên quan. Ghi ngắn các khác biệt có thể nhìn thấy gồm tỉ lệ nhân vật, đường chân, lớp nền, hình dáng, vật liệu và HUD. Chỉ lấy đặc điểm phục vụ nhiệm vụ đang làm.
2. **Dựng thử trong ngữ cảnh chơi và xin duyệt.** Làm theo mục *Duyệt bản mẫu trước khi đưa vào game* trong `AGENTS.md`: bản mẫu tách riêng, ảnh so sánh trong `docs/reviews/<chủ-đề>/`, chờ người dùng đồng ý rồi mới sửa scene thật. Không kéo giãn texture pixel art theo kích thước khối: vẽ ở tỉ lệ cố định rồi lặp, mép lộ dùng đầu khối riêng (xem `art/terrain_kit.gd`). Ưu tiên tài nguyên đang dùng hoặc nguồn ảnh đã duyệt nếu phù hợp. Khi tạo bitmap mới, đưa ảnh đã duyệt vào công cụ ảnh làm tham chiếu trực tiếp. Nêu rõ tỉ lệ, lớp ảnh, góc chính diện đi ngang, ánh sáng, nền alpha và chi tiết cần giữ. Trước khi làm cả bộ, thử một tư thế hoặc một đoạn màn ở viewport thật. Nếu hướng khác với ảnh đã duyệt hoặc yêu cầu đổi phạm vi, nêu khác biệt trước khi mở rộng.
3. **Tách phần nhìn khỏi trạng thái gameplay.** Đặt gốc sprite ở điểm chạm chân, phần đồ cầm tay theo điểm nắm từng khung. Đồng bộ tư thế báo đòn, ra đòn và hồi với logic hiện tại. Với yêu cầu đổi đồ họa, giữ vùng va chạm, mốc chiến đấu, ID dữ liệu và tiến trình lưu. Chỉ thay chúng khi yêu cầu bao gồm gameplay.
4. **Xác nhận trong bản chạy.** Chụp cảnh tương đương với ảnh duyệt và so trực tiếp. Kiểm tra chi tiết có thể mất sau khi ghép như chân trượt, mép vực giả, nền alpha sai, quầng viền, sprite đè HUD và ánh sáng che dấu hiệu báo đòn. Nếu còn sai khác có ảnh hưởng tới cách chơi hoặc độ trung thành với mẫu, sửa và chụp lại. Lưu tài nguyên sử dụng trong repo. Ghi tên nguồn hoặc prompt đủ để lần sau làm tiếp.
5. **Kiểm tra đúng luồng.** Chạy `godot --headless --path . --script res://tests/smoke.gd` sau thay đổi hành vi hoặc tích hợp vào màn. Kiểm thử thao tác trực tiếp mà ảnh tĩnh không chứng minh được. Khi xuất bản cục bộ, kiểm tra bản chạy tương ứng và báo rõ nền tảng đã thử.

Đọc [Hướng dẫn thiết kế và tích hợp](references/design-and-integration.md) cho loại tài nguyên đang làm. Đọc `docs/research/art-direction-research.md` trong repo khi cần lý do thiết kế hoặc nguồn tham chiếu.
