# Kế hoạch chi tiết W3–W7: Song đao, Thương, Liềm, Đại đao

Loại: kế hoạch (plan). Lập: 2026-12-01. Lộ trình tổng: [roadmap-characters-weapons.md](roadmap-characters-weapons.md).
Thiết kế gốc: [weapons.md](../design/weapons.md) (mục 3–5), [combat-feel.md](../design/combat-feel.md), [weapon-quality.md](../design/weapon-quality.md). Quyết định: [ADR-0008](../adr/0008-weapon-roster-wave-1.md), [ADR-0009](../adr/0009-combo-chains.md), [ADR-0003](../adr/0003-layered-actor-sprites.md).

Kết quả triển khai và ảnh kiểm xem tại [rà soát W3–W7](../reviews/w3-w7/README.md).

Mỗi bước làm như W2 (Côn, commit `6f9dae4`): một `WeaponProfile`, hai món Thường/Tốt, nơi lấy đồ, vẽ ảnh rời tại tay, smoke test theo luật cân bằng, chụp kiểm trong bản chạy. Món Hiếm và hiệu ứng thuộc W8.

## 0. Thứ tự và phụ thuộc

```
W3.0 nền chung ──┬── W3 Song đao (cần tay sau, vệt chữ X)
                 ├── W5 Thương   (cần pose thrust, sweep_offset)
                 ├── W6 Liềm     (cần kéo quái, vệt ngược)
                 └── W7 Đại đao  (cần phá giáp, đứng yên)
```

| Bước | Nội dung | Ước lượng | Phụ thuộc |
| --- | --- | --- | --- |
| W3.0 | Nền chung: trường mới của `ComboStep`, cờ mới của `Hitbox`, `WeaponProfile.Type`, nơi lấy đồ tạm | 0.5 ngày | W2 |
| W3 | Song đao | 1–1.5 ngày | W3.0 |
| W5 | Thương | 1 ngày | W3.0 |
| W6 | Liềm | 1 ngày | W3.0 |
| W7 | Đại đao | 0.5–1 ngày | W3.0 |

W5, W6, W7 độc lập với nhau sau W3.0, làm theo thứ tự nào cũng được. W4 (atlas tách vũ khí) không chặn các bước này: mọi loại mới dùng ảnh rời tạm của [art/weapon_art.gd](../../art/weapon_art.gd), đã có đủ 18 món.

## 1. Định nghĩa "xong" cho mỗi bước

- [ ] Profile `.tres` đúng bảng số của bước; hai món Thường/Tốt có trong `ItemDB`.
- [ ] Smoke test: `check_balance(profile, ...)` qua; test riêng của loại qua; toàn bộ `PASS: all checks`.
- [ ] Ảnh chụp trong bản chạy (script chụp tạm trong scratchpad, như W2): đứng, chuẩn bị, mỗi nhát lúc đang ra đòn, quay trái, menu (icon + hình nhân vật).
- [ ] Không có vũ khí kẹt sai chiều khi quay trái; vũ khí ẩn ở pose `run`, `crouch`, `dash`.
- [ ] Tài liệu: đánh dấu bước trong lộ trình, ghi chú triển khai vào ADR-0008 nếu khác thiết kế.
- [ ] Commit riêng cho từng bước.

## 2. W3.0 — Nền chung

Đã xong trong `b829fca`. Game mới có bốn món Thường và mỗi món có đòn đầu để thử. Các bước bên dưới bổ sung bộ đòn hoàn chỉnh, món Tốt và nguồn rơi.

### 2.1 `ComboStep` thêm trường

| Trường | Kiểu, mặc định | Dùng cho | Ý nghĩa |
| --- | --- | --- | --- |
| `sweep_offset` | `Vector2.ZERO` | Thương | Dịch vệt so với tâm đòn, tách khỏi `lift` (vùng đánh) |
| `sweep_reverse` | `false` | Liềm nhát 2 | Lật vệt theo chiều ngang (cung quét về phía người chơi) |
| `lock_move` | `false` | Đại đao | Đứng yên, không quay mặt trong lúc ra đòn |
| `pull` | `false` | Liềm nhát 2 | Đòn kéo quái về trước mặt (xem W6) |
| `breaks_armor` | `false` | Đại đao | Ngắt được quái đang có giáp (Bọ đang húc) |

`SweepShape` thêm `CROSS` (hai vệt ARC chéo nhau, cho nhát 4 Song đao). Vẽ trong `art/slash_fx.gd`: hai lần `crescent` xoay ±0.35 rad.

### 2.2 `Hitbox` thêm cờ

`combat/hitbox.gd`: `var breaks_armor := false`, `var pull := false`. `Ninja._start_attack()` chép hai cờ từ `swing` sang `attack_box`, cùng chỗ đang chép `knockback`, `damage`.

### 2.3 `WeaponProfile.Type`

Thêm `SABERS, SPEAR, SICKLE, GLAIVE` (sau `STAFF`). `ActorArt.uses_loose_sprite()` đã coi mọi loại khác `SWORD`/`UNARMED` là ảnh rời, không cần sửa.

### 2.4 Nơi lấy đồ tạm

ADR-0008 câu 3 (nguồn vũ khí) chưa chốt. Đề xuất tạm để chơi thử được, đổi dễ:

| Món | Nguồn tạm | Lý do |
| --- | --- | --- |
| Món Thường của mỗi loại (Song Đao Đá Suối, Thương Tre, Liềm Cỏ, Đại Đao Mộc) | Đặt sẵn trên đất khi bắt đầu game mới, rải theo đường đi | Thử từng loại sớm, không phụ thuộc quái |
| Món Tốt (Song Đao Thép, Thương Sắt, Liềm Thép, Đại Đao Thép) | Thêm vào `loot_items` của quái với tỉ lệ 10–15% | Dùng hệ rơi ngẫu nhiên có sẵn, không chất thêm đồ bắt buộc lên 4 con quái |

Vị trí đặt sẵn (trục x của `forest.gd`, trên `GROUND_Y`):

| Món | x | Chỗ |
| --- | --- | --- |
| Liềm Cỏ | 340 | Giữa hai Nấm |
| Song Đao Đá Suối | 590 | Trước Bọ nhiệm vụ, bên suối |
| Thương Tre | 780 | Cạnh đèn hồi sinh |
| Đại Đao Mộc | 1150 | Ngay sau vực |

Cách làm: hàm `place_starting_weapons()` trong `forest.gd`, gọi khi `SaveGame.read()` rỗng (game mới). Save có sẵn từ trước không nhận các món này; ghi trong ghi chú khi phát hành.

Smoke test: game mới có 4 món trên đất ở đúng vị trí; save rồi tải lại không nhân đôi.

## 3. W3 — Song đao

### 3.1 Bộ đòn (`items/data/profiles/sabers.tres`, `type = SABERS`)

| Nhát | windup → pose | `attack_time` | Ra đòn | Vùng (đứng / ngồi) | `reach` | ×sát thương | `knockback` | Khựng | Vệt | `lunge` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Tay trước | `wind` → `slash` | 0.20 | 0.04–0.12 | 56×36 / 56×20 | 26 | 1.0 | 80/−40 | 0.03 | ARC r34 | 2 |
| 2 Tay sau | `slash` → `slash` | 0.20 | 0.04–0.12 | 56×36 / 56×20 | 26 | 1.0 | 80/−40 | 0.03 | ARC r34, xoay +25° | 2 |
| 3 Tay trước | `wind` → `slash` | 0.20 | 0.04–0.12 | 56×36 / 56×20 | 26 | 1.0 | 80/−40 | 0.03 | ARC r34 | 2 |
| 4 Chém chéo (kết) | `wind` → `slash` | 0.28 | 0.06–0.16 | 64×40 / 64×22 | 30 | 1.3 | 200/−90 | 0.06, rung 1 | CROSS r38 | 6 |

`combo_window = 0.25`, `skill_scale = 1.3`. Kiểm: 9 · 9 · 9 · 12 = 39 / 0.88s = 44.3 DPS, 1.23 lần kiếm. Chém Xoáy 9 × 1.3 × 1.5 = 18.

Món: `stream_sabers` (Song Đao Đá Suối, +4, Thường), `steel_sabers` (Song Đao Thép, +7, Tốt). `id` trùng tên ảnh trong `weapon_art.gd`.

### 3.2 Vẽ hai thanh

- `ActorArt.GRIPS` thêm cột tay sau cho từng pose có vũ khí: `[tay trước, góc, tay sau, góc sau]`. Đo trên `art/forest_actors.png` như W2 (cắt ảnh, lưới 10 px). Tay sau đang bị thân che ở `idle`, `slash`; chỉ cần lộ chuôi và mũi.
- Thứ tự vẽ: thanh tay sau **trước** thân (bị thân che), thanh tay trước **sau** thân. `ActorArt.ninja()` hiện vẽ vũ khí sau thân; thêm một lần vẽ trước `draw_texture_rect_region` khi `profile.type == SABERS`.
- Nhát 2 (tay sau): vệt xoay +25° để thấy hai vệt chéo nhau giữa nhát 1 và 2.

### 3.3 Kiểm thử

- `test_sabers`: 4 nhát đúng thứ tự; nhát 4 là đòn kết, ×1.3, vệt `CROSS`; `check_balance(profile, "sabers", 4)`.
- Đánh liên tục vào Bọ (40 máu): hạ trong 5 nhát.
- Chuỗi 4 nhát dài 0.88s; bấm muộn ở nhát 3 thì quay về nhát 1.

### 3.4 Rủi ro

- Tay sau khó thấy ở cỡ trong game. Nếu ảnh chụp không đọc được thanh thứ hai, chấp nhận chỉ thấy rõ ở nhát 4 (hai vệt chữ X) và ghi lại cho W4 (atlas vẽ tay).
- Đòn 0.20s: cửa sổ nghe phím (từ `active_from` 0.04s) ngắn, bấm quá nhanh dễ bị bỏ qua. Nếu chơi thử thấy hụt, đổi luật nghe phím của riêng song đao thành "từ đầu nhát" (thêm `listen_from` vào `ComboStep`).

## 4. W5 — Thương

### 4.1 Bộ đòn (`items/data/profiles/spear.tres`, `type = SPEAR`)

| Nhát | windup → pose | `attack_time` | Ra đòn | Vùng (đứng / ngồi) | `reach` | `lift` | ×sát thương | `knockback` | Khựng | Vệt | `lunge` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Đâm | `wind` → `thrust` | 0.34 | 0.08–0.18 | 120×20 / 120×14 | 60 | 10 | 1.0 | 140/−60 | 0.04 | STAB dài 70 | 4 |
| 2 Đâm xoáy (kết) | `wind` → `thrust` | 0.42 | 0.10–0.22 | 132×22 / 132×14 | 66 | 10 | 1.3 | 220/−80 | 0.06, rung 1 | STAB dài 80 | 10 |

`sweep_offset = (0, 10)` cho cả hai nhát để vệt nằm ngang tầm mũi thương (vùng đánh nâng 10 px nhưng vệt vẽ ở −29 − 10 + 10). `combo_window = 0.25`, `skill_scale = 1.05`. Kiểm: 11 · 14 = 25 / 0.76s = 32.9 DPS (0.92). Hồi đòn nhát 1: 0.16s ≥ 0.15 (luật tầm > 90). Chém Xoáy 17.

Vùng 120×20 nâng 10 px chiếm y −30…−10: trúng Nấm và Bọ đứng đất, trượt quái cao hơn 30 px (đúng thiết kế "hẹp").

Món: `bamboo_spear` (Thương Tre, +6), `iron_spear` (Thương Sắt, +11).

### 4.2 Pose `thrust`

Atlas chưa có tư thế đâm. Tạm thời:

- `ActorArt.ninja()`: `&"thrust"` dùng khung `slash`, `factor = 0.306`, cộng thêm dịch thân 3 px theo hướng nhìn.
- `ActorArt.GRIPS[&"thrust"] = [Vector2(512, 670), -0.02]` (cùng tay với `slash`, thương nằm ngang).
- Ghi vào danh sách pose cần vẽ ở W4 (atlas mới).

### 4.3 Kiểm thử

- `test_spear`: mép trước vùng đánh 120; vùng không vươn ra sau lưng (`x trái ≥ 0`); vùng y −30…−10; `check_balance(profile, "spear", 6)`.
- Nấm đứng cách 110 px vẫn trúng; quái đặt cao 40 px (thử bằng một `Hurtbox` giả) không trúng.

### 4.4 Rủi ro

- Thương dài 58 px nằm ngang ở tư thế đứng chạm vào quái phía trước về mặt hình (không ảnh hưởng va chạm). Nếu rối mắt, đặt góc `idle` của thương dựng hơn (−0.95 như mô hình).
- Đâm xa an toàn với Bọ: kiểm lại Bọ không trở thành quá dễ (đánh 4 nhát trong 1.2s từ ngoài tầm húc 113 px). Nếu quá dễ, giảm `reach` nhát 1 xuống 54 (mép 114).

## 5. W6 — Liềm

### 5.1 Bộ đòn (`items/data/profiles/sickle.tres`, `type = SICKLE`)

| Nhát | windup → pose | `attack_time` | Ra đòn | Vùng (đứng / ngồi) | `reach` | ×sát thương | Đẩy / kéo | Khựng | Vệt | `lunge` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Móc | `wind` → `slash` | 0.30 | 0.06–0.16 | 64×44 / 64×24 | 30 | 1.0 | đẩy 60/−30 | 0.04 | ARC r40, xoay +20° | 2 |
| 2 Giật về (kết) | `slash` → `slash` | 0.36 | 0.08–0.18 | 72×44 / 72×24 | 32 | 1.2 | **kéo** về cách người chơi 28 px, y −40 | 0.06 | ARC r42, `sweep_reverse` | −4 |

`combo_window = 0.25`, `skill_scale = 1.0`. Kiểm: 10 · 12 = 22 / 0.66s = 33.3 DPS (0.93). Chém Xoáy 15.

Món: `grass_sickle` (Liềm Cỏ, +5), `steel_sickle` (Liềm Thép, +9). Cầm **một** liềm (ADR-0008 câu 2 chưa chốt; hai liềm thì làm như Song đao).

### 5.2 Kéo quái

Đẩy lùi hiện tại chỉ dịch quái ~10 px (`velocity.x` 136 px/s, giảm 900 px/s²). Đặt `knockback.x` âm sẽ kéo quá ít và có thể kéo xuyên qua người chơi (quái không va chạm với thân người chơi). Làm riêng:

- `Enemy._on_hit()`: khi `source.pull` và đòn ngắt được quái (cùng điều kiện đẩy lùi), đặt `pull_target_x = source.global_position.x + side × 28` (`side` = phía quái đang đứng), rồi trong `HITSTUN` di chuyển tới đó trong 0.12s (`move_toward` theo khoảng cách / 0.12). Không kéo khi quái đã gần hơn 28 px.
- Không kéo quái đang húc (giáp) và quái đứng ở mép vực ngược hướng (để sau, map hiện tại không có).
- Hitbox nhát 2 rộng 72 px, kéo được quái cách tới ~68 px về 28 px: quãng kéo ~40 px.

### 5.3 Kiểm thử

- `test_sickle`: Nấm cách 60 px, trúng nhát 2 → sau 0.2s cách 28 ± 4 px; Nấm cách 20 px không bị đẩy ra; Bọ đang húc không bị kéo; `check_balance(profile, "sickle", 5)`.

### 5.4 Rủi ro

- Kéo quái về sát mình ngay trước khi quái hồi choáng: chơi thử xem có thành bẫy cho người chơi không. Nếu có, tăng khoảng dừng lên 36 px.
- Liềm 18 px nhỏ ở cỡ trong game; nếu ảnh chụp khó đọc, phóng ảnh rời ×1.25 khi vẽ trên tay (thêm `hand_scale` vào profile).

## 6. W7 — Đại đao

### 6.1 Bộ đòn (`items/data/profiles/glaive.tres`, `type = GLAIVE`)

| Nhát | windup → pose | `attack_time` | Ra đòn | Vùng (đứng / ngồi) | `reach` | ×sát thương | `knockback` | Khựng | Vệt | `lunge` | Cờ |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Bổ xuống | `wind` → `slash` | 0.55 | 0.25–0.36 | 90×48 / 90×26 | 36 | 1.0 | 300/−160 | 0.09, rung 3 | CHOP r54 | 6 | `lock_move`, `breaks_armor` |

Một nhát, không chuỗi (`steps` có 1 phần tử). `skill_scale = 0.5`. Kiểm: 20 / 0.55s = 36.4 DPS (1.01). Một nhát hạ Nấm (20 máu). Chém Xoáy 15.

Món: `wood_glaive` (Đại Đao Mộc, +15), `steel_glaive` (Đại Đao Thép, +22).

### 6.2 Mã

- `Ninja._physics_process()`: khi `action == ATTACK and swing.lock_move` thì `velocity.x = 0` và không đổi `facing`.
- `Enemy._on_hit()`: `if phase == Phase.ATTACK and data.armored_attack and not source.breaks_armor: return`.
- Ánh lóe báo đòn: trong `Ninja._draw()`, 0.05s cuối của giai đoạn chuẩn bị vẽ một dấu sáng 4 tia ở đầu lưỡi (vị trí = tay + hướng vũ khí × 40 px). Dùng màu `ImpactFx.SPARK_COLOR`.

### 6.3 Kiểm thử

- `test_glaive`: một nhát hạ Nấm; Bọ đang húc bị ngắt (vào `HITSTUN`); người chơi không di chuyển khi đang chém dù giữ phím; `check_balance(profile, "glaive", 15)`.

### 6.4 Rủi ro

- Khởi đòn 0.25s + đứng yên: có thể cảm thấy ì. Nếu chơi thử thấy ì, cho đi chậm 30% thay vì đứng yên hẳn (`lock_move` thành hệ số).
- Phá giáp làm Bọ dễ: Bọ vẫn gây sát thương nếu người chơi bấm muộn, nên giữ.

## 7. Sau W3–W7

- Ghi kết quả chơi thử (nhịp từng loại, chỗ cần chỉnh số) vào [reviews/](../reviews/) thành một bản rà soát vũ khí.
- W8 đã có `StatusEffects`, Kiếm Kim Trúc và Lôi Côn trong `d2fb953`. Khi bốn loại ở trên có bộ đòn hoàn chỉnh, gắn bốn món Hiếm còn lại và kiểm cân bằng hiệu ứng trên đủ sáu loại.
- Bản mẫu W4 tách lớp thân, tay và vũ khí lúc vẽ. Atlas thân mới của C2 cần khung `thrust` riêng và bàn tay sau rõ hơn cho Song đao.

## 8. Câu hỏi còn mở (không chặn bắt đầu)

| Câu hỏi | Mặc định nếu chưa trả lời |
| --- | --- |
| Nơi lấy vũ khí (ADR-0008 câu 3) | Bảng mục 2.4 |
| Liềm một hay hai (ADR-0008 câu 2) | Một liềm |
| Thứ tự W5/W6/W7 | Thương → Liềm → Đại đao |
