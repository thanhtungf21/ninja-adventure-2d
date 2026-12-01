# Rà soát chiến đấu và kế hoạch mở rộng kỹ năng

Ngày 2026-12-01 · Áp dụng cho demo `demo/` (commit `4dad745`) · Godot 4.7.2

> **Cập nhật:** đợt sau đã nhân thang số lên 10 lần, thêm trang bị, cấp kỹ năng, poise cho quái và nới vực lên 260px. Các bảng số trong mục 2 là số của đợt này. Số hiện hành xem [phân tích kho đồ, trang bị, bản đồ, kỹ năng và quái](../design/inventory-skills-enemies.md).

## 1. Hiện trạng trước khi sửa

Tài liệu đọc trực tiếp từ `demo/ninja.gd`, `demo/forest.gd`, `demo/hud.gd`.

### Các thao tác

| Thao tác | Trạng thái | Ghi chú |
| --- | --- | --- |
| Đi trái/phải | Có | Tăng/giảm tốc bằng `move_toward`, ổn |
| Nhảy | Có, cơ bản | Chỉ nhảy khi đang chạm đất. Không có coyote time, không nhớ phím bấm sớm (jump buffer), độ cao không đổi theo thời gian giữ phím. Bấm nhảy khi đang lướt bị mất vì vận tốc lướt ghi đè |
| Ngồi | **Không có** | Không có phím, không đổi khung va chạm, không có trạng thái |
| Đánh | Có | J, 0.28s mỗi đòn, gây sát thương từ 0.05s đến 0.18s. Hướng chốt lúc bấm, mỗi lần bấm trúng tối đa một lần |
| Lướt Gió | Có | Hồi 0.8s, dừng khi chạm tường, miễn sát thương lúc lướt. Nhảy (≈174px) cộng lướt (156px) đủ qua vực 212px |
| Đỡ đòn | **Không có** | — |

### Vùng trúng đòn và sát thương

- Vùng trúng là phép so khoảng cách giữa hai điểm chân (`|dy| < 38`, `|dx| < 68`, cho phép lùi sau 8px). Kích thước quái bị bỏ qua. Vòng cung vẽ ra có bán kính 49–56px, khác tầm thật 68px.
- Cờ `swing_hit` dùng chung cho cả đòn, trúng con đầu là hết. Không đánh nhiều mục tiêu được.
- Bản đồ (`forest.gd`) tự gọi `ninja.can_hit()` cho đúng một con bọ. Không có signal trúng đòn.
- Mỗi đòn trừ đúng 1 máu. Máu quái viết cứng là 2, thanh máu vẽ bằng `range(2)`. Máu người chơi là 3, HUD vẽ cứng 3 ô.
- Mỗi đòn trúng đẩy con bọ vào RECOVER, kể cả khi nó đang lao. Nếu tăng máu quái thì người chơi có thể khóa cứng quái liên tục.
- Không có hất lùi. Bọ chỉ gây sát thương khi đang lao.
- Con bọ là các biến `beetle_*` trong `forest.gd`, không phải node riêng. Thêm con thứ hai phải chép toàn bộ.

### Khả năng mở rộng kỹ năng

Kỹ năng duy nhất nằm thẳng trong nhân vật (`dash_unlocked`, `dash_cooldown`, `dash_left`). HUD nhận chuỗi chữ cố định. Không có mana, Input Map chỉ có `dash`. Muốn có 4 kỹ năng phải tách cấu trúc.

## 2. Thiết kế sau khi sửa

### Cấu trúc

| File | Vai trò |
| --- | --- |
| `combat/layers.gd` | Hằng số lớp va chạm: địa hình, thân người chơi, thân quái, hurtbox người chơi, hurtbox quái |
| `combat/health.gd` | `Health`: máu tối đa, máu hiện tại, `damage()`, `heal()`, signal `changed`, `died` |
| `combat/hitbox.gd` | `Hitbox` (Area2D): sát thương, hất lùi, chỉ gây sát thương khi `active`, mỗi hurtbox chỉ trúng một lần cho mỗi lần bật |
| `combat/hurtbox.gd` | `Hurtbox` (Area2D): nhận đòn, phát `hit_received(hitbox)` cho chủ thể tự xử lý (đỡ, trừ máu, hất lùi) |
| `combat/shuriken.gd` | Phi tiêu: một `Hitbox` tự bay, biến mất khi trúng hoặc chạm địa hình |
| `skills/skill_data.gd` | `SkillData` (Resource): tên, loại, mana, hồi chiêu, thời lượng, sát thương, khung đánh, màu |
| `skills/skill_caster.gd` | `SkillCaster`: 4 ô, mana và hồi mana, hồi chiêu theo ô, mở khóa, `try_cast()` trả lý do thất bại |
| `skills/data/*.tres` | 4 kỹ năng mẫu, chỉnh trong editor |
| `enemies/beetle.gd` | Bọ Vỏ Cây thành `CharacterBody2D` riêng, có máy trạng thái, Health, Hitbox, Hurtbox |
| `demo/ninja.gd` | Nhân vật: di chuyển, nhảy, ngồi, đỡ, đánh, dùng kỹ năng, nhận đòn |
| `demo/forest.gd` | Màn chơi: địa hình, sinh quái, mảnh nhiệm vụ, hồi sinh, mục tiêu |
| `demo/hud.gd` | HUD: máu theo số tối đa, thanh mana, 4 ô kỹ năng, trạng thái đỡ |

### Luồng một đòn đánh

1. Người tấn công bật `Hitbox.active` trong khung thời gian gây sát thương.
2. Mỗi physics frame, Hitbox duyệt các Hurtbox đang chồng lên. Hurtbox nào chưa trúng trong lần bật này thì gọi `receive()`.
3. Hurtbox phát `hit_received(hitbox)`. Chủ thể quyết định: đỡ được hay không, trừ bao nhiêu máu, hất lùi về đâu.
4. `Health` trừ máu, phát `changed`, phát `died` khi về 0.

Hướng hất lùi lấy theo vị trí hitbox so với nạn nhân, nên chém hai bên hay phi tiêu đều đẩy đúng chiều.

### Điều khiển

| Hành động | Phím |
| --- | --- |
| Di chuyển | A/D, ←/→ |
| Nhảy | Space (giữ lâu nhảy cao hơn) |
| Ngồi | S, ↓ |
| Đánh | J |
| Đỡ | L (giữ) |
| Kỹ năng 1–4 | K, U, I, O |
| Chơi lại | R |

### Nhảy và ngồi

- Coyote time 0.1s, jump buffer 0.12s, thả phím sớm cắt còn 50% vận tốc lên.
- Ngồi khi giữ S/↓ trên mặt đất: khung va chạm từ 38 xuống 22px, hurtbox thấp theo, đi chậm 90px/s. Đánh lúc ngồi dùng khung thấp. Có trần thấp phía trên thì không đứng dậy được.

### Đỡ đòn

- Giữ L trên mặt đất. Khi đỡ thì đứng yên, không đánh, không dùng kỹ năng.
- Chỉ đỡ được đòn từ phía trước. Đòn từ sau lưng vẫn trúng.
- Đỡ thường: không mất máu, bị đẩy lùi nhẹ, quái bị bật lại và hết lượt lao.
- Đỡ chuẩn (parry): bấm L không quá 0.18s trước khi bị đánh. Quái choáng 1.2s, người chơi hồi 10 mana.
- Lướt vẫn miễn sát thương. Sau khi trúng đòn, nhân vật bị khựng 0.22s, bị đẩy lùi và miễn sát thương 1s.

### Sát thương và quái

| Nguồn | Sát thương | Ghi chú |
| --- | --- | --- |
| Đánh thường | 1 | Khung 76×40 trước mặt, khi ngồi là 76×22 |
| Chém Xoáy | 2 | Khung 120×44 quanh người, trúng cả hai bên |
| Phi Tiêu | 1 | Bay 520px/s, tối đa 0.8s |
| Bọ Vỏ Cây lao | 1 | Chỉ khi đang lao |

- Bọ Vỏ Cây có 4 máu. Trúng đòn thì nháy trắng và bị đẩy lùi.
- Khi đang lao, bọ cứng người (không bị ngắt). Sau một lần bị khựng có 0.8s không bị khựng tiếp, tránh khóa cứng.
- Người chơi có 5 máu.
- Màn có hai con bọ: con đầu rơi Mảnh Vỏ Cây, con sau vực canh gần cổng.

### Kỹ năng

| Ô | Kỹ năng | Mana | Hồi | Mở khóa |
| --- | --- | --- | --- | --- |
| 1 (K) | Lướt Gió | 10 | 0.8s | Nhặt Mảnh Vỏ Cây |
| 2 (U) | Chém Xoáy | 15 | 3s | Có sẵn |
| 3 (I) | Phi Tiêu | 8 | 1.2s | Có sẵn |
| 4 (O) | Hồi Khí (+1 máu) | 25 | 8s | Có sẵn |

Mana tối đa 50, hồi 4/giây. Một kỹ năng dùng được khi: đã mở khóa, hết hồi chiêu, đủ mana và nhân vật đang rảnh hoặc đang đánh thường (kỹ năng hủy đòn đánh). Thêm kỹ năng mới: tạo file `.tres` mới. Loại hiệu ứng mới: thêm một giá trị vào `SkillData.Kind` và một nhánh trong `Ninja._perform_skill()`.

Số liệu là giá trị khởi điểm, cần cân chỉnh khi chơi thử.

## 3. HUD (theo luồng ui-flow)

**1. Loại task:** IMPROVE (thêm thành phần HUD). Người dùng đã yêu cầu triển khai luôn nên bỏ bước dừng hỏi phương án.

**2. Ngữ cảnh:** người chơi PC dùng bàn phím, đang trong trận. Cần biết trong nháy mắt: còn bao nhiêu máu và mana, kỹ năng nào dùng được, đang đỡ hay không.

**3. Skill đã nạp:** `ui-ux-pro-max`. Không có `design:design-critique`, `design:accessibility-review`.

**4. Tham khảo:**

| Nguồn | Pattern | Áp dụng |
| --- | --- | --- |
| [UX Collective: 5 videogame UI staples](https://uxdesign.cc/5-videogame-ui-staples-and-how-to-use-them-2646ab3f9d09) | Mana thường dùng màu xanh dương, người chơi đã quen quy ước này | Thanh mana xanh dương, máu đỏ hồng |
| [Bootcamp: 7 beginner HUD mistakes](https://bootcamp.uxdesign.cc/7-obvious-beginner-mistakes-with-your-games-hud-from-a-ui-ux-art-director-d852e255184a) | Gom các nguồn tài nguyên (máu, mana) vào một cụm | Máu và mana chung một góc trên phải |
| [Game UI Design: A Practical Guide](https://madegooddesigns.com/game-ui-design/) | Hình dạng (vòng quét, thanh cạn dần) đọc nhanh hơn con số | Ô kỹ năng phủ tối từ trên xuống theo thời gian hồi, chỉ hiện số giây lớn |
| [Hollow Knight: soul and focus](https://saschb2b.github.io/game-mechanics/games/hollow-knight/soul-and-focus) | HUD tối giản, máu dạng ô rời | Giữ máu dạng ô, số ô theo máu tối đa |

**5. Phân tích:**

| Hiện tại | Tham khảo | Khoảng cách | Mức độ |
| --- | --- | --- | --- |
| Kỹ năng hiện bằng chữ "Lướt Gió: Đang hồi" | Ô kỹ năng có lớp phủ hồi chiêu | Không thấy được còn bao lâu, không đủ chỗ cho 4 kỹ năng | Cao |
| Không có mana | Thanh mana cạnh máu | Không biết vì sao kỹ năng không dùng được | Cao |
| Máu vẽ cứng 3 ô | Ô theo máu tối đa | Sai khi đổi máu tối đa | Vừa |
| Thanh phím dài một dòng | Phím ghi trên từng ô | Thanh chữ quá dài khi thêm phím | Thấp |

**6. Đã làm:** xem mục 4.

**7. Checklist:** xem mục 4.

## 4. Kết quả triển khai

### HUD người chơi sẽ thấy

- Góc trên phải: máu dạng ô theo máu tối đa (5), thanh mana xanh dương kèm số.
- Thanh dưới: hai dòng phím bên trái, 4 ô kỹ năng bên phải. Mỗi ô có phím ở góc trên trái, mana ở góc dưới phải (đổi đỏ khi thiếu mana), tên kỹ năng bên dưới.
- Giữa ô chỉ hiện một thứ: chữ "KHÓA", số giây còn hồi (kèm lớp tối rút dần từ trên xuống), hoặc ký hiệu kỹ năng. Viền sáng xanh khi dùng được, viền đỏ thoáng qua khi bấm mà không dùng được. Trạng thái không chỉ dựa vào màu, luôn có chữ hoặc số đi kèm.
- Khi đỡ: chữ "ĐANG ĐỠ" trên thanh dưới, vòng chắn trước mặt nhân vật. Phản đòn thành công hiện chữ "PHẢN ĐÒN" trên đầu nhân vật.

### Kiểm thử

`tests/smoke.gd` chạy headless với Godot 4.7.2, **38/38 mục đạt**:

- Xuất hiện trên mặt đất, đầy máu và mana. Lướt Gió bị khóa và không tốn mana khi bấm.
- Giữ nhảy cao hơn nhấp nhảy (đỉnh y 337 so với 386).
- Ngồi thu khung còn 22px, đi chậm, thả phím thì đứng. Dưới trần thấp vẫn ngồi, không nhảy được, đứng dậy khi trần biến mất.
- Đánh thường trừ 1 máu mỗi đòn. Quay lưng thì trượt.
- Chém Xoáy trúng quái phía sau, trừ 2, tốn 15 mana, vào hồi chiêu.
- Phi Tiêu trúng từ xa, trừ 1, biến mất sau khi trúng, tôn trọng hồi chiêu.
- Thiếu mana thì không dùng được kỹ năng và không bắt đầu hồi chiêu.
- Đỡ trực diện không mất máu, quái bị bật lại. Phản đòn làm quái choáng và hồi mana. Bị đánh từ sau lưng khi đang đỡ vẫn mất máu và được miễn sát thương.
- Hồi Khí hồi 1 máu, tốn 25 mana. Từ chối khi đầy máu.
- Mảnh mở Lướt Gió. Nhảy thường rơi vực và về checkpoint vẫn giữ kỹ năng. Nhảy kèm lướt qua được vực.
- Hạ bọ canh cổng, tới cổng hiện màn hoàn thành, R tải lại màn.

Đã xuất lại bản Linux và Web vào `dist/`. HUD đã được chụp lại và chỉnh hai lỗi: số giây hồi chiêu chồng lên ký hiệu kỹ năng, và tên "Chém Xoáy" bị cắt.

### Checklist ui-flow (B7)

- [x] B1–B6 (bỏ bước dừng hỏi vì đã được yêu cầu làm luôn)
- [x] Tương phản: chữ trắng hoặc xám nhạt trên nền `#142032`. Trạng thái không chỉ dựa vào màu
- [ ] Focus và điều hướng bàn phím trong menu: chưa có menu
- [ ] Reduced-motion: HUD không có hoạt ảnh, chỉ nháy viền
- [ ] Màn hình hẹp / điện thoại: chưa có nút cảm ứng. Thanh kỹ năng sẽ phải đổi chỗ khi thêm nút cảm ứng
- [x] Trạng thái rỗng: ô không có kỹ năng vẽ khung trống

### Còn mở

- Cân chỉnh số liệu (máu, mana, hồi chiêu, cửa sổ phản đòn 0.18s) sau khi chơi thử.
- Ngồi chưa có tác dụng chiến thuật vì Bọ Vỏ Cây đánh thấp. Cần quái tấn công cao (ví dụ Chim Rừng) để ngồi có ý nghĩa né đòn.
- Chưa có âm thanh, rung màn hình hay dừng hình khi trúng đòn.
- Chưa có nút cảm ứng cho ngồi, đỡ và 4 kỹ năng.
- Đỡ chưa có giới hạn (không tốn mana, không bị phá thế). Nếu đỡ trở nên quá mạnh, có thể thêm thanh thế đỡ.
