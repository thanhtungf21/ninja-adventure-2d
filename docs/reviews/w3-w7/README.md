# Rà soát vũ khí W3–W7

Ảnh bên trái là bản chính sau khi có bộ đòn. Ảnh bên phải là bản mẫu đồ họa, chụp cùng vị trí và cùng mốc ra đòn trong Rừng Bờ Suối ở 960 × 540. Nguồn hình là atlas Rừng Bờ Suối đã duyệt và sprite vũ khí từ mô hình v2.

| Khung kiểm | Bản mẫu | So sánh |
| --- | --- | --- |
| Song đao, nhát 4 sang phải | Thêm lưỡi ở tay sau và chỉnh vệt chữ X cho hai nhát chéo đọc rõ hơn | [Ảnh](song-dao.png) |
| Song đao, túi đồ | Icon hai lưỡi dùng cùng sprite cầm tay | [Ảnh](tui-do.png) |
| Thương, nhát đâm sang trái | Thân nhích theo hướng đâm, mũi thương nằm ngang ở tay trước | [Ảnh](thuong.png) |
| Liềm, nhát kéo sang phải | Tay trước phủ cán khi vệt quét đi về phía Ninja | [Ảnh](liem.png) |
| Đại đao, cuối chuẩn bị | Tia sáng ở đầu lưỡi trong 0,05 giây cuối trước lúc bổ | [Ảnh](dai-dao.png) |
| Kiếm Gỗ, tab Nhân vật | Dùng kiếm rời và lớp tay trước, theo cùng cách ghép trong màn chơi | [Ảnh](nhan-vat.png) |

So với ảnh duyệt, bản mẫu dùng cùng thân chàm, khăn đỏ và điểm đặt chân. Camera hiện tại và HUD giữ cách bố trí của bản chơi. Mũi kiếm mới ngắn hơn kiếm vẽ trong atlas. Lưỡi Song đao phía sau thấy rõ khi chém và dễ lẫn vào thân ở tư thế đứng. Atlas thân vẽ mới cần một khung đâm riêng và bàn tay sau rõ hơn.

Bản chính dùng phần nhìn sẵn có. Bản mẫu tách lớp ở thời điểm vẽ để tái dùng đúng dáng nhân vật đã duyệt, thay cho phương án vẽ lại cả bộ tư thế ngay. Thay đổi đồ họa chờ duyệt theo `AGENTS.md`.

Smoke test trên Godot 4.7.2 kiểm tra năm nhát Song đao hạ Bọ 40 HP, Thương đánh trúng Nấm ở 110 px và trượt vùng cao, Liềm kéo về 28 px từ cả hai hướng và Đại đao hạ Nấm 20 HP bằng một nhát. Bọ đang húc chịu sát thương của Liềm và kháng kéo, còn Đại đao ngắt được cú húc. Bốn món Tốt tải lại đúng từ save. Các tỉ lệ rơi tạm nằm trong [ADR-0008](../../adr/0008-weapon-roster-wave-1.md).

Để chụp lại, dùng [script chụp](../../../tests/capture_w3_w7.gd) trên bản chính và một bản sao dự án đã áp dụng [bản mẫu](../../../art/concepts/w3-w7/preview.patch) bằng `patch -p1`. Dùng `tools/godot_offscreen.sh --path <dự-án> --script res://tests/capture_w3_w7.gd -- <thư-mục-ảnh>` cho mỗi lượt.
