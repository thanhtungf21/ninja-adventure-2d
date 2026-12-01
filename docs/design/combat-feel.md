# Thiết kế: cảm giác đánh, chuỗi đòn và hiệu ứng trúng đòn

Loại: thiết kế (design), làm theo luồng ui-flow (task MOTION). Cập nhật: 2026-12-01.
Quyết định liên quan: [ADR-0006](../adr/0006-per-entity-hitstop.md), [ADR-0009](../adr/0009-combo-chains.md) (chuỗi, phương án A), [ADR-0010](../adr/0010-hit-feedback-material-particles.md) (hiệu ứng, phương án B) — cả ba đã làm. Thông số thật nằm trong mã; chỗ khác thiết kế ghi trong ADR. Tiến độ: [lộ trình](../plans/roadmap-characters-weapons.md) phần F.

## 1. Ngữ cảnh (B1)

- **Ai chơi:** người chơi đơn trên PC (bàn phím) và web/điện thoại (cảm ứng), màn 960×540, pixel art.
- **Mục đích:** mỗi nhát chém phải cho biết ngay *có trúng không, mạnh cỡ nào, quái còn bao nhiêu sức*, mà không che dấu hiệu báo đòn của quái.
- **Hành động chính:** bấm J (chém) liên tục, xen kẽ L (đỡ) và kỹ năng.

### Hiện trạng trước khi làm F1–F2 (sau W1)

| Lớp phản hồi | Có chưa | Ở đâu |
| --- | --- | --- |
| Nháy sáng quái khi trúng (0.18s) | Có | `Enemy.flash`, `ActorArt.flash_tint` |
| Vệt chém theo hình vũ khí | Có (ARC, LONG_ARC, STAB, CHOP) | `art/slash_fx.gd`, `WeaponProfile.sweep_shape` |
| Hitstop người đánh + quái bị trúng | Có: kiếm 0.04s, hạ quái ×1.75 | `Ninja._on_strike`, `Enemy.hitstop` |
| Rung màn | Có: chỉ khi hạ quái (2 px, 0.14s) hoặc vũ khí có `shake` | `forest.gd shake_offset()` |
| Giữ phím bấm sớm | Có: chém 0.12s, nhảy 0.12s, kể cả lúc khựng | `Ninja.attack_buffer` |
| Tắt khựng / tắt rung | Có (biến tĩnh, chưa có menu) | `combat/game_feel.gd` |
| Chuỗi đòn | Chưa | — |
| Tia trúng tại điểm chạm | Chưa | — |
| Hạt văng ("bắn máu") | Chưa | — |
| Số sát thương bay lên | Chưa | — |
| Âm thanh trúng đòn | Chưa | — |

## 2. Chuỗi đòn khi chém liên tục

### 2.1 Mô hình

Mỗi vũ khí có một mảng **bước** (`ComboStep`). Bấm J lần đầu chạy bước 1. Bấm tiếp trong **cửa sổ nối** thì chạy bước kế. Hết bước cuối hoặc bấm muộn thì quay lại bước 1.

```
bước 1  |wind|==slash==|recover|        bước 2 |wind|==slash==|recover|      bước 3 ...
        ^ bấm J        ^ từ đây bấm J được giữ lại            ^ quá combo_window không bấm → về bước 1
                       └──────────── cửa sổ nối ─────────────┘
```

- **Nghe phím** từ lúc bước hiện tại bắt đầu ra đòn (`active_from`). Bấm sớm hơn thì bỏ, để không bị chuỗi do bấm loạn.
- **Chạy bước kế** khi bước hiện tại hết hồi đòn (như hiện tại). Không cắt hồi đòn ở bản đầu, để DPS chuỗi bằng DPS đánh đơn và luật cân bằng trong [weapons.md](weapons.md) vẫn đúng.
- **Hết chuỗi:** không bấm trong `combo_window` = 0.25s sau khi bước kết thúc, hoặc bị trúng đòn, đỡ, lướt, kỹ năng. Nhảy giữ chuỗi nhưng đòn trên không là một bước riêng (xem 2.4).
- **Tiến theo lần bấm, không theo trúng.** Đánh hụt vẫn sang bước kế. Đơn giản, dễ đoán, giống cách các game hành động 2D phổ biến làm chuỗi cơ bản.

### 2.2 Chuỗi đề xuất cho từng vũ khí

Bước cuối là **đòn kết**: đẩy lùi lớn, hitstop dài hơn, hồi đòn dài hơn.

**Kiếm (3 bước)**

| Bước | Tư thế | Thời gian | Ra đòn | Vùng | Sát thương | Đẩy lùi | Khựng | Vệt |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Chém ngang | `slash` | 0.28 | 0.05–0.18 | 76×40 | ×1.0 | 170/−90 | 0.04 | ARC |
| 2 Hất lên | `wind` nghiêng lên | 0.26 | 0.04–0.15 | 70×52, cao hơn 8 px | ×1.0 | 120/−180 | 0.04 | ARC xoay −40° |
| 3 Bổ xuống (kết) | `slash` lao 6 px | 0.38 | 0.10–0.22 | 84×44 | ×1.3 | 240/−120 | 0.07, rung 1 px | CHOP |

Kiểm: (10 + 10 + 13) / (0.28 + 0.26 + 0.38) = 33 / 0.92 ≈ **35.9**, gần bằng đánh đơn hiện tại (35.7). Chuỗi đổi *cảm giác*, không đổi sức mạnh.

**Côn (2 bước):** 1 quét ngang (thông số Côn trong weapons.md), 2 quét vòng qua đầu, vùng phủ cả sau lưng 30 px, ×1.2, đẩy 300/−130, khựng 0.07.

**Song đao (4 bước):** như weapons.md mục 3.4: tay trước, tay sau, tay trước, chém chéo hai đao ×1.3.

**Thương (2 bước):** đâm, đâm xoáy ×1.3.

**Liềm (2 bước):** móc, giật về ×1.2 kéo quái lại gần.

**Đại đao (1 bước):** không chuỗi. Sức nặng nằm ở một nhát.

(Quạt sắt đã bỏ khỏi danh sách vũ khí ngày 2026-12-01.)

### 2.3 Chống khóa chết quái

Nấm Lùn có poise 0 (mọi nhát ngắt), choáng 0.5s. Chuỗi 3 nhát dài 0.92s có thể giữ nấm choáng liên tục. Đã có sẵn chốt chặn: `stagger_grace` (nấm 0.3s, bọ 0.8s) làm nhát trong thời gian này gây sát thương nhưng **không ngắt lại**. Đòn kết đẩy quái ra xa, nên chuỗi tự kết thúc. Giữ nguyên hai cơ chế này; thêm smoke test: đánh 2 chuỗi liền vào nấm thì nấm phải có lúc ra được đòn.

### 2.4 Đòn trên không

Một bước riêng `air`: dùng pose `jump`, vệt ARC xoay +30° (chém chéo xuống), không tính vào chuỗi mặt đất. Mỗi lần nhảy chém được 1 lần. Làm sau, vì cần chỉnh vùng đánh khi đang rơi.

### 2.5 Dữ liệu

```
ComboStep (Resource)          — mới, items/combo_step.gd
  pose: StringName            — slash | wind | thrust | jump
  attack_time, active_from, active_to
  hitbox_size, hitbox_size_low, reach, lift   — lift: dịch vùng đánh lên
  damage_mult, knockback
  hitstop, shake
  sweep_shape, sweep_radius, sweep_angle     — sweep_angle xoay vệt
  body_offset: Vector2        — lao tới khi ra đòn

WeaponProfile
  steps: Array[ComboStep]     — bước 1 = thông số hiện có của profile
  combo_window := 0.25
```

Chuyển các trường thời gian/vùng đánh hiện có của `WeaponProfile` vào `steps[0]`. `Ninja` thêm `combo_index` và `combo_timer`; `swing` chốt bước hiện tại thay cho cả profile.

## 3. Hitstop và rung màn (đã làm ở W1)

Tham khảo cho thấy hitstop thường ngắn với đòn nhẹ, dài với đòn nặng và đòn kết, và nếu quá dài người chơi cảm thấy như game bị giật. Số dùng trong dự án (60 khung/giây):

| Tình huống | Giây | Khung | Rung màn |
| --- | --- | --- | --- |
| Đòn nhẹ (dao) | 0.02 | ~1 | 0 |
| Đòn thường (kiếm, bước 1–2) | 0.04 | ~2–3 | 0 |
| Đòn kết, côn | 0.06–0.07 | ~4 | 1 px |
| Đại đao | 0.09 | ~5 | 3 px |
| Hạ quái | ×1.75 thời lượng của đòn | | 2 px |
| Kỹ năng chém | 0.03 | ~2 | 0 |
| Người chơi bị trúng | chưa làm; nếu làm, ≤ 0.03 | | 0 |

Giới hạn: không đòn nào khựng quá 0.15s. Người chơi bị đánh khựng ngắn hơn đòn đánh ra, để không mất điều khiển.

## 4. Hiệu ứng trúng đòn ("bắn máu")

### 4.1 Các lớp và thời lượng

Mọi lớp xuất hiện **tại điểm chạm** = tâm phần giao giữa vùng đánh và vùng nhận đòn.

| Lớp | Hình | Thời lượng | Ghi chú |
| --- | --- | --- | --- |
| Tia trúng | 5 tia sáng dài 12–20 px hình sao, nghiêng theo hướng chém | 0.10s | Màu kem `#fff4ca`. Đòn kết thêm vòng tròn nở 0→18 px |
| Hạt văng | 6–10 hạt vuông 3–4 px; hạ quái 16–20 hạt | 0.35–0.5s | Vận tốc 120–260 px/s theo hướng đánh ±35°, trọng lực 900. Chạm đất thì nằm lại, mờ trong 0.3s |
| Số sát thương | Chữ 13 px, viền tối 1 px | 0.5s | Bay lên 18 px (ease-out), mờ ở 0.15s cuối, lệch ngang ngẫu nhiên ±6 px để không chồng |
| Nháy sáng quái | Có sẵn | 0.18s | Giữ |
| Hitstop | Có sẵn | theo bảng mục 3 | Hạt và số **vẫn chạy** trong lúc khựng, để khựng không thành đứng hình hoàn toàn |

### 4.2 Màu hạt theo vật liệu

Quái hiện tại là nấm và bọ, không phải người. Máu đỏ cho nấm trông lạ và đẩy độ tuổi lên. Đề xuất màu theo vật liệu, thêm trường `EnemyData.hit_colors`:

| Đối tượng | Hạt | Màu |
| --- | --- | --- |
| Nấm Lùn | Mảnh mũ nấm + bào tử | Đỏ cam của mũ, kem của đốm |
| Bọ Vỏ Cây | Mạt gỗ + nhựa | Nâu vân gỗ, hổ phách |
| Người chơi bị trúng | Giọt máu ít (3–5 hạt) | Đỏ sẫm `#a83a32` |
| Quái sau này (người, thú) | Máu | Đỏ, theo tùy chọn |

Tùy chọn trong cài đặt: **Màu vật liệu** (mặc định) · **Máu đỏ** (mọi đối tượng, giống phong cách các game ninja kiểu Ninja School) · **Tắt hạt**.

### 4.3 Số sát thương

| Loại | Màu | Cỡ |
| --- | --- | --- |
| Đòn thường | Trắng | 13 px |
| Đòn kết chuỗi, đòn sau phản đòn | Vàng (`Palette.XP`) | 15 px, nảy to 1.2× rồi về 1.0 trong 0.08s |
| Kỹ năng | Xanh mana (`Palette.MANA`) | 13 px |
| Người chơi mất máu | Đỏ nhạt (`Palette.HEALTH`) | 13 px, bay lên từ trên đầu |

Đếm chuỗi kiểu "3 HIT" không đề xuất cho bản này: trận ngắn, quái ít máu, con số chỉ thêm rối trên màn nhỏ.

### 4.4 Cách làm

- `combat/impact_fx.gd`: một `Node2D` trong màn, giữ mảng hạt/tia/số đơn giản và vẽ bằng `_draw()`, cùng kiểu vẽ bằng mã của dự án. Không dùng `GPUParticles2D` vì bản web chạy renderer Compatibility; `CPUParticles2D` làm được nhưng khó đổi màu theo quái và khó kiểm thử.
- `Ninja` phát tín hiệu `struck(point, direction, enemy, damage, kind)` từ `_on_strike`. `forest.gd` nối tới `ImpactFx`.
- Giới hạn tối đa 96 hạt cùng lúc; vượt thì bỏ hạt cũ nhất.
- `GameFeel` thêm `particles` (đầy đủ / ít / tắt), `damage_numbers` (bật/tắt), `blood_style` (vật liệu / đỏ).
- Lớp vẽ đặt trên quái, dưới HUD. Không vẽ đè dấu "!" báo đòn của quái: hạt bay lên quá đầu quái thì mờ nhanh hơn.

## 5. Tham khảo (B3)

Chỉ học pattern, không chép hình, chữ hay bố cục của sản phẩm nào.

| Nguồn | Pattern | Vì sao hiệu quả | Áp cho dự án |
| --- | --- | --- | --- |
| [Avowed: hitstop của nhà thiết kế chiến đấu (PC Gamer)](https://www.pcgamer.com/games/rpg/if-youve-been-worried-about-avowed-not-looking-punchy-enough-obsidians-combat-designer-has-a-hitstop-animation-superpower-that-might-reassure-you) | Khựng vài khung khi trúng, chỉ người đánh và người bị đánh | Cho mắt thời gian ghi nhận cú đánh | Đã làm (ADR-0006) |
| [Monster Hunter Wilds thiếu hitstop (PC Gamer)](https://www.pcgamer.com/games/rpg/capcom-if-youre-listening-monster-hunter-wilds-needs-its-hitstop-back) | Bỏ hitstop làm đòn thấy nhẹ, người chơi phàn nàn | Bằng chứng ngược | Giữ hitstop ở mọi đòn thường |
| [Hit stop frame trick (gamejuice)](https://gamejuice.pages.dev/articles/hit-stop-frame-trick) | Thang khung theo độ nặng; quá ~20 khung thấy như lỗi | Thang rõ ràng | Bảng mục 3, giới hạn 0.15s. Nguồn blog, số chỉ để tham khảo |
| [Combat Canceled: God of War (Game Developer)](https://www.gamedeveloper.com/game-platforms/combat-canceled-i-god-of-war-i-action-game-design) | Hủy đòn kiểu giữ phím chờ (buffer) và kiểu tức thì, cửa sổ hủy theo khung | Phản hồi nhanh mà vẫn kiểm soát | Cửa sổ nối của chuỗi (2.1), `attack_buffer` |
| [Input buffer (DGMI wiki)](https://dgmiwiki.wpi.edu/mechanic/input_buffer) | Lưu phím trong một khoảng ngắn, độ rộng quyết định độ dễ | Giảm cảm giác "bấm không ăn" | `ATTACK_BUFFER` 0.12s |
| [Aztez: frame by frame, sword basics](https://aztez.com/blog/2014/09/08/frame-by-frame-the-swords-basics/) | Chia đòn kiếm thành chuẩn bị/ra đòn/hồi theo khung | Cùng mô hình với `ComboStep` | Cấu trúc bước chuỗi |
| [Vlambeer: lời khuyên làm game hành động (Game Developer)](https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games) | Thêm dần phản hồi: rung, hạt, khựng | Mỗi lớp nhỏ cộng lại thành cảm giác mạnh | Thứ tự lớp ở mục 4.1 |
| Ninja School (game nhập vai 2D, theo trí nhớ, không tra cứu lại) | Số sát thương bay lên trên đầu, hiệu ứng tóe tại chỗ trúng | Người chơi đọc được sát thương ngay | Số sát thương (4.3), tùy chọn máu đỏ (4.2) |

Nhiều nguồn tìm được là blog không trích dẫn; số khung ở đây là điểm xuất phát, phải chỉnh bằng chơi thử.

## 6. Phân tích khoảng cách (B4)

| Hiện tại | Tham khảo làm thế nào | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Không biết đòn gây bao nhiêu, quái còn bao nhiêu | Số sát thương bay lên | Người chơi không thấy hiệu quả của trang bị mới | Cao |
| Trúng đòn chỉ có nháy sáng quái | Tia + hạt tại điểm chạm | Khó thấy trúng khi nhiều thứ trên màn, nhất là trên điện thoại | Cao |
| Chém liên tục = lặp một nhát | Chuỗi 2–3 bước có đòn kết | Đánh đơn điệu, không có nhịp | Vừa |
| Hitstop, rung màn (đã có) | Như tham khảo | — | Xong |
| Chưa có âm thanh trúng đòn | Âm thanh khác nhau theo vật liệu | Thiếu một kênh phản hồi lớn | Vừa (ngoài phạm vi tài liệu này) |
| Tắt rung/khựng chỉ bằng mã | Tùy chọn trong cài đặt | Người nhạy chuyển động chưa tự tắt được | Vừa (a11y) |

## 7. Phương án (B5)

### Hiệu ứng trúng đòn

| Phương án | Người chơi thấy | Công sức | Rủi ro |
| --- | --- | --- | --- |
| A. Tối thiểu | Tia trúng + số sát thương | ~0.5 ngày | Thấp |
| **B. Đầy đủ (khuyến nghị)** | A + hạt theo vật liệu, giọt đỏ khi người chơi bị trúng, tùy chọn tắt | ~1–1.5 ngày | Thấp: vẽ bằng mã, có giới hạn hạt |
| C. Máu đỏ mọi nơi | B nhưng mọi quái đều máu đỏ, vết máu đọng trên đất | ~1.5 ngày | Nấm/bọ chảy máu đỏ lạ; tăng độ tuổi; vết đọng che địa hình |

### Chuỗi đòn

| Phương án | Người chơi thấy | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **A. Mọi vũ khí có chuỗi (khuyến nghị)** | Kiếm 3 nhát ngay từ đầu, mỗi vũ khí một nhịp riêng | ~1.5 ngày (dữ liệu + Ninja + test) | Vừa: chuyển thông số profile vào `steps[0]` |
| B. Chỉ Song đoản có chuỗi | Kiếm giữ một nhát | Làm cùng W3 | Thấp, nhưng vũ khí mặc định vẫn đơn điệu |
| C. Chuỗi chỉ tiến khi đánh trúng | Đánh hụt thì về nhát 1 | Như A + theo dõi trúng | Khó đoán, phạt người mới |

## 8. Tự kiểm (B7)

### F1–F2

- [x] Smoke test: `test_combo` (thứ tự 1→2→3, về bước 1 khi bấm muộn hoặc sau đòn kết, bấm trước khi ra đòn không xếp hàng, đòn kết ×1.3, bị trúng thì mất chuỗi), `test_impact_fx` (số hạt, màu vật liệu, giới hạn 96, tự hết, máu đỏ, tắt hạt/số, số xếp chồng), DPS chuỗi kiếm 35.9.
- [x] Chụp trong bản chạy (960×540, Bọ Vỏ Cây ở bờ suối): ba bước kiếm, hạt, tia, số, số của người chơi. Đã chỉnh cỡ hạt/tia, vị trí và xếp chồng số sau khi xem ảnh.
- [x] Hạt và số dừng khi mở menu (cây cảnh tạm dừng), vẫn chạy trong lúc khựng.
- [x] Số có viền tối 3 px; đòn kết phân biệt bằng cỡ chữ và độ nảy, không chỉ màu.
- [ ] Chưa chơi thử bằng tay để cảm nhịp chuỗi và độ dài cửa sổ 0.25s.
- [ ] Chưa thử trên điện thoại / web.
- [x] Tab Cài đặt cho phép đổi rung, khựng, hạt, số sát thương và kiểu máu bằng bàn phím hoặc cảm ứng (F3). Lựa chọn lưu trong `user://game_feel.cfg` và dùng chung giữa các lượt chơi.

### W1

- [x] Hitstop, rung màn, `skill_scale`, vệt theo hình: smoke test qua (`test_game_feel`).
- [x] Tắt được khựng và rung trong tab Cài đặt (`GameFeel`).
- [x] Phím bấm trong lúc khựng không mất (`attack_buffer`, `jump_buffer`).
- [x] Rung màn không đổi tỉ lệ rơi đồ (bộ sinh số riêng).
- [ ] Chưa chụp ảnh / quay trong bản chạy có đồ họa: hitstop và rung là chuyển động theo thời gian, ảnh tĩnh không chứng minh được. Cần chơi thử trên PC và web.
- [ ] Chưa thử trên điện thoại.
- Số sát thương (khi làm): viền tối để đọc được trên nền sáng; không chỉ dựa vào màu (đòn kết to hơn).
