# Thiết kế: phẩm chất vũ khí và hiệu ứng đặc biệt

Loại: thiết kế (design). Cập nhật: 2026-12-01. Trạng thái: đã tích hợp Kiếm và Côn theo phương án A. Đã tích hợp món Thường/Tốt cho bốn loại còn lại. Bốn món Hiếm của các loại này thuộc W8.
Quyết định: [ADR-0011](../adr/0011-weapon-quality-and-effects.md). Loại vũ khí và bộ đòn: [weapons.md](weapons.md). Mô hình: [art/concepts/weapons_v2.png](../../art/concepts/weapons_v2.png). Tiến độ: [lộ trình](../plans/roadmap-characters-weapons.md) bước W8.

Bọ gác cổng làm rơi Kiếm Kim Trúc và Lôi Côn nếu món tương ứng chưa nằm trong túi, trên tay hoặc trên đất. Người chơi dùng save cũ vẫn có thể lấy hai món khi đánh lại Bọ gác cổng.

## 1. Mục tiêu

- **Cùng loại thì cùng cách đánh.** Kiếm Gỗ, Kiếm Tre, Kiếm Kim Trúc dùng chung chuỗi 3 nhát, vùng đánh và hình vệt của kiếm. Người chơi đổi món không phải học lại.
- **Món tốt hơn cảm thấy khác.** Khác ở sát thương, màu vệt chém, màu ảnh, và với món Hiếm: một hiệu ứng đặc biệt (chảy máu khi chuỗi, khống chế, độc) hoặc chỉ sát thương cao hơn.
- Không phá luật cân bằng của loại (weapons.md mục 4.3), không làm kỹ năng lệch.

## 2. Phẩm chất

| Phẩm chất | Màu (viền ô túi, tên, ánh trên đất) | Công so với Thường | Hiệu ứng | Ví dụ |
| --- | --- | --- | --- | --- |
| Thường | `Palette.MUTED` | mốc | Không | Kiếm Gỗ +5 |
| Tốt | `Palette.GOOD` | ~2× phần vũ khí | Không, vệt màu riêng | Kiếm Tre +10 |
| Hiếm | `Palette.RARE` | bằng Tốt **+ 1 hiệu ứng**, hoặc ~1.6× Tốt **không** hiệu ứng | 0–1 | Lôi Côn +12 choáng · Kiếm Kim Trúc +16 |
| Truyền thuyết (sau) | `Palette.XP` | bằng Hiếm + 2 hiệu ứng hoặc hiệu ứng mạnh | 1–2 | Chưa làm |

Kiếm Tre và Côn Lim giữ `rarity = 1` trong tài nguyên và được đọc là Tốt. Save vẫn tra cứu theo ID món.

## 3. Danh sách món (18 món, khớp mô hình bản 2)

| Loại | Thường | Tốt | Hiếm | Hiệu ứng của món Hiếm | Màu vệt Hiếm |
| --- | --- | --- | --- | --- | --- |
| Kiếm | Kiếm Gỗ +5 | Kiếm Tre +10 | Kiếm Kim Trúc +16 | Chỉ sát thương | Vàng kim |
| Côn | Côn Tre +7 | Côn Lim +12 | Lôi Côn +12 | Choáng ở nhát kết | Xanh sét |
| Song đao | Song Đao Đá Suối +4 | Song Đao Thép +7 | Song Đao Huyết Nguyệt +7 | Chảy máu cộng dồn mỗi nhát | Đỏ |
| Thương | Thương Tre +6 | Thương Sắt +11 | Thương Rễ Trói +11 | Làm chậm; nhát kết trói chân | Ngọc |
| Đại đao | Đại Đao Mộc +15 | Đại Đao Thép +22 | Đại Đao Hổ Phách +22 | Hất tung | Hổ phách |
| Liềm | Liềm Cỏ +5 | Liềm Thép +9 | Liềm Bào Tử +9 | Độc theo thời gian | Tím |

Ghép hiệu ứng với loại theo bộ đòn: chảy máu cộng dồn hợp Song đao (4 nhát nhanh), choáng ở nhát kết hợp Côn (2 nhát, nhát kết nặng), trói hợp Thương (giữ quái ở đầu mũi), hất tung hợp Đại đao (một nhát nặng), độc hợp Liềm (móc rồi kéo, đánh ít nhát).

## 4. Hiệu ứng: luật và số

Số tính với quái hiện có: Nấm 20 máu, Bọ 40 máu, đòn của người chơi 9–22.

| Hiệu ứng | Kích hoạt | Tác dụng | Giới hạn | Không áp dụng khi |
| --- | --- | --- | --- | --- |
| **Chảy máu** | Mỗi nhát trúng +1 tầng | Mỗi tầng 1 sát thương / 1s, trong 2.5s, trúng lại thì làm mới thời gian | Tối đa 5 tầng | — |
| **Choáng** | Nhát kết trúng | Quái vào `STUNNED` 0.8s, bỏ đòn đang chuẩn bị | Mỗi quái hồi 3s mới bị choáng lại | Bọ đang húc (giáp) |
| **Làm chậm / trói** | Mỗi nhát trúng: chậm. Nhát kết: trói | Chậm: tốc chạy và tốc lao −50% trong 1.5s. Trói: không di chuyển 0.6s, vẫn ra đòn nếu trong tầm | Trói hồi 3s mỗi quái | — |
| **Hất tung** | Nhát trúng ngắt được quái | `velocity.y = −260`; quái trên không không bắt đầu đòn, chạm đất mới hồi | — | Bọ đang húc thì Đại đao đã phá giáp nên vẫn hất được |
| **Độc** | Mỗi nhát trúng | 2 sát thương / 0.5s trong 3s (tổng 12), trúng lại làm mới, không cộng dồn | 1 lớp | — |
| Chỉ sát thương | — | — | — | — |

### Kiểm cân bằng

Luật: món Hiếm có hiệu ứng tăng DPS hiệu quả **không quá 15%** so với món Tốt cùng loại, hoặc đổi bằng khống chế; món Hiếm "chỉ sát thương" là mốc trần sát thương của phẩm chất đó.

| Món | DPS món Tốt | Thêm từ hiệu ứng | Ghi chú |
| --- | --- | --- | --- |
| Song Đao Huyết Nguyệt | 12 công → ~58 | +3–5 khi giữ 3–5 tầng (~+7%) | Phải đánh liên tục mới giữ tầng |
| Liềm Bào Tử | 14 công → ~47 | +4 trong 3s sau mỗi lần trúng (~+8%) | Nấm trúng 1 nhát (14) rồi chết vì độc sau ~1.5s |
| Lôi Côn | ~44 | 0 sát thương; Bọ mất 0.8s mỗi 3s | Khống chế, đổi bằng an toàn |
| Thương Rễ Trói | ~48 | 0; quái chậm một nửa | Giữ quái ở đầu mũi thương |
| Đại Đao Hổ Phách | ~49 | 0; quái trên không ~0.5s | Chặn quái ra đòn |
| Kiếm Kim Trúc | Kiếm Tre ~54 | Công +16 thay +10 → ~75 | Trần sát thương của phẩm chất Hiếm |

Sát thương theo thời gian (chảy máu, độc) **không** kích hoạt hitstop, không ngắt đòn quái, không bị giáp trừ. Kỹ năng không gây hiệu ứng của vũ khí ở bản đầu, để `skill_scale` vẫn đủ giữ kỹ năng cân.

## 5. Phản hồi hình ảnh

Theo luật đọc hình của dự án: không che dấu "!" báo đòn của quái, không chỉ dựa vào màu.

| Hiệu ứng | Trên quái | Số sát thương | Hạt |
| --- | --- | --- | --- |
| Chảy máu | Biểu tượng giọt máu nhỏ trên đầu + số tầng | Số nhỏ 11 px màu đỏ mỗi lần trừ | 1–2 giọt đỏ nhỏ giọt mỗi lần trừ |
| Choáng | 3 ngôi sao xoay quanh đầu, quái nhạt màu | — | Tia xanh sét khi trúng |
| Chậm / trói | Dây leo xanh ở chân (trói: quấn lên đến gối) | — | Lá nhỏ khi trúng |
| Hất tung | Bụi khi rơi xuống | — | Mảnh hổ phách khi trúng |
| Độc | Bong bóng tím bay lên, quái nháy tím nhạt mỗi lần trừ | Số nhỏ 11 px màu tím | Chấm bào tử vàng |

- Vệt chém dùng màu của món (`ItemData.trail_color`), đè màu mặc định của profile. Hình vệt vẫn theo loại.
- Biểu tượng trạng thái dùng kiểu glyph pixel của `ui/icons.gd`, đặt cao hơn dấu "!" 10 px, tối đa 2 biểu tượng.
- Ô túi và chi tiết món: viền và tên theo màu phẩm chất, thêm một dòng hiệu ứng màu vệt ("Chảy máu cộng dồn theo chuỗi").
- Vũ khí rơi trên đất có quầng sáng màu phẩm chất (Tốt trở lên).
- `GameFeel.particles = OFF` tắt cả hạt hiệu ứng; biểu tượng trạng thái vẫn giữ vì mang thông tin.

## 6. Dữ liệu và mã

```
ItemData                          — thêm
  rarity := Rarity.COMMON         — giữ tên trường đã lưu trong tài nguyên
  trail_color: Color              — trong suốt = dùng màu của profile
  effects: Array[WeaponEffect]

WeaponEffect (Resource)           — mới, items/weapon_effect.gd
  kind: BLEED | STUN | SLOW | ROOT | LAUNCH | POISON
  trigger: ON_HIT | ON_FINISHER
  power: float                    — sát thương mỗi lần trừ, % chậm, lực hất
  interval, duration: float
  max_stacks: int
  cooldown: float                 — hồi theo từng quái (choáng, trói)

StatusEffects (Node, con của Enemy) — mới, combat/status_effects.gd
  apply(effect)
  advance(delta) — Enemy gọi sau hitstop để cập nhật tick, hết hạn và hồi
  speed_scale() → Enemy nhân vào move_speed, attack_speed
  signal ticked(damage, kind) → ImpactFx vẽ số nhỏ
```

- `Ninja._start_attack` chốt món, sát thương và điều kiện nhát kết. `Enemy._on_hit` dùng dữ liệu trên hitbox để áp hiệu ứng và xét giáp lúc đòn chạm.
- `Enemy` đọc `StatusEffects` trong `_physics_process`; choáng dùng `Phase.STUNNED` có sẵn.
- Trói khóa vận tốc ngang và vẫn cho quái đánh trong tầm. Hất tung chặn khởi đòn đến lúc đáp đất. Đánh thêm làm mới hạn độc và chảy máu, giữ thời điểm tick kế tiếp. Hạt chảy máu theo `blood_style`.
- Save vẫn lưu ID món.

### Kiểm thử (khi làm)

- Mỗi hiệu ứng: áp, đủ thời gian, hết hạn, giới hạn tầng, hồi theo quái.
- Chảy máu không vượt 5 tầng; độc không cộng dồn.
- Choáng không áp lên Bọ đang húc.
- Món Hiếm có hiệu ứng: DPS mô phỏng 3s không vượt món Tốt cùng loại quá 15%.
- Đổi món giữa chuỗi không đổi hiệu ứng của nhát đang chém.

## 7. Phương án

| Phương án | Người chơi thấy | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **A. Hiệu ứng cố định theo món (khuyến nghị)** | Mỗi món Hiếm có tên và hiệu ứng riêng, nhìn là nhớ | ~2–3 ngày (dữ liệu, trạng thái quái, hình ảnh, test) | Thấp: số món ít, cân từng món |
| B. Hiệu ứng ngẫu nhiên khi rơi (kiểu affix) | Cùng tên món nhưng mỗi lần rơi khác nhau, muốn nhặt thêm | A + bảng rơi ngẫu nhiên + lưu hiệu ứng trong save | Vừa: save phải lưu cả hiệu ứng, khó cân, khó đọc |
| C. A + khảm/rèn ở làng | Mang nguyên liệu về làng để thêm hiệu ứng vào món Tốt | A + màn rèn + nguyên liệu | Vừa: cần làng và NPC (chưa có) |

Khuyến nghị A ngay, để ngỏ C khi có làng. B chỉ khi game đủ dài để cần nhặt lặp lại.

## 8. Tham khảo

| Nguồn | Pattern | Áp cho dự án |
| --- | --- | --- |
| [Dead Cells wiki: Affixes](https://deadcells.wiki.gg/wiki/Affixes) | Thuộc tính thêm trên vũ khí cùng loại: tăng sức mạnh hoặc thêm tiện ích | Cùng loại, khác hiệu ứng (A); affix ngẫu nhiên là phương án B |
| [Dead Cells wiki: Bleed](https://deadcells.wiki.gg/wiki/Bleed) | Chảy máu là trạng thái sát thương theo thời gian, vũ khí khác thưởng thêm khi quái đang chảy máu | Chảy máu cộng dồn của Song đao |
| [Dead Cells wiki: Version 3.0](https://deadcells.wiki.gg/wiki/Version_3.0) | Thêm bậc Truyền thuyết với hiệu ứng riêng, ví dụ khiên gây choáng khi đỡ | Bậc Truyền thuyết để sau; choáng gắn với một hành động cụ thể (nhát kết) |

Chỉ học pattern; tên, hình và số của dự án là riêng.
