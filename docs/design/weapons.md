# Thiết kế: vũ khí, cơ chế, hoạt cảnh ra đòn và cân bằng

Loại: thiết kế (design). Cập nhật: 2026-12-01. Quyết định liên quan: [ADR-0002](../adr/0002-weapon-profile-resource.md), [ADR-0005](../adr/0005-skill-scale-per-weapon.md), [ADR-0008](../adr/0008-weapon-roster-wave-1.md). Chuỗi đòn và hiệu ứng trúng đòn: [combat-feel.md](combat-feel.md). Phẩm chất và hiệu ứng đặc biệt: [weapon-quality.md](weapon-quality.md). Tiến độ: [lộ trình](../plans/roadmap-characters-weapons.md).

Ngày lập: 2026-12-01. Tiếp nối [characters-equipment.md](characters-equipment.md) (mục 3.4). Bước 1 đã có `WeaponProfile` (`items/weapon_profile.gd`). Tài liệu này chốt danh sách vũ khí, thông số đề xuất và cách diễn hoạt cho từng loại.

## 1. Mốc hiện tại để cân

### 1.1 Người chơi

| Thông số | Giá trị | Ghi chú |
| --- | --- | --- |
| Công gốc | 5 | Kiếm Gỗ +5 → 10, Kiếm Tre +10 → 15 |
| Đòn thường (kiếm) | 0.28s, ra đòn 0.05–0.18s | Bấm lại được ngay khi đòn kết thúc, vẫn đi được trong lúc chém |
| Vùng đánh kiếm | 76×40, tâm cách chân 30 | Phủ từ −8 đến **68 px** phía trước |
| Đẩy lùi | 170 / −90 | Chỉ áp khi đòn ngắt được quái |
| Tốc chạy | 245 px/s | |
| Kỹ năng | Chém Xoáy ×1.5 công, Phi Tiêu ×1.0 công | Sát thương kỹ năng **ăn theo công**, nên công của vũ khí ảnh hưởng cả kỹ năng |

DPS lý thuyết của kiếm gỗ: 10 / 0.28 ≈ **35.7**.

### 1.2 Quái

| Quái | Máu | Đòn | Chuẩn bị | Ra đòn | Hồi | Tầm bắt đầu đánh | Tính chất |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Nấm Lùn | 20 | 8 | 0.9s | 0.25s, lao 160 px/s | 1.0s | 40 | Mọi đòn trúng đều ngắt (poise 0). Vùng đòn chạm tới ~45 px tính từ tâm người chơi |
| Bọ Vỏ Cây | 40 | 10 | 0.52s | 0.36s, húc 308 px/s | 0.45s | 113 | **Giáp khi đang húc**: vẫn mất máu nhưng không bị ngắt. Hồi chiêu ngắn 0.6s |

Hệ quả cho thiết kế:

- Nấm chậm, dễ ngắt → thưởng cho vũ khí tầm xa, khống chế.
- Bọ nhanh, có giáp khi húc → thưởng cho vũ khí ra đòn sớm (ngắt lúc chuẩn bị) hoặc có khả năng **phá giáp**.
- Hệ đỡ và phản đòn (cửa sổ 0.18s, +10 mana) là trụ phòng thủ. Một vũ khí có thể xoay quanh trụ này.

### 1.3 Thứ game chưa có

Chưa có hitstop (khựng hình khi trúng), rung màn hình, combo chuỗi đòn, đòn đánh trên không riêng. Các mục dưới đề xuất thêm ở mức tối thiểu vì chúng quyết định cảm giác nặng/nhẹ giữa các vũ khí.

## 2. Các trục để phân biệt vũ khí

| Trục | Trường trong `WeaponProfile` | Người chơi cảm thấy |
| --- | --- | --- |
| Khởi đòn (startup) | `active_from` | Phản xạ, có ngắt kịp quái không |
| Thời gian ra đòn | `active_to − active_from` | Dễ trúng hay phải canh |
| Hồi đòn (recovery) | `attack_time − active_to` | Bị phạt bao lâu khi đánh hụt |
| Tầm và chiều cao | `hitbox_size`, `reach` | Đứng xa hay phải áp sát |
| Sát thương | `ItemData.attack` | Số nhát để hạ quái |
| Đẩy lùi | `knockback` | Giữ khoảng cách hay giữ quái trong tầm |
| Tính chất đặc biệt | **mới**: `breaks_armor`, `lock_move`, kéo quái (knockback âm) | Lý do chọn vũ khí theo tình huống |
| Hệ số kỹ năng | **mới**: `skill_scale` | Giữ kỹ năng cân giữa các vũ khí |

Nguyên tắc: mỗi loại **mạnh rõ ở một trục, yếu rõ ở một trục**, còn lại gần kiếm. Kiếm là mốc 1.0.

## 3. Danh sách loại vũ khí

Cập nhật 2026-12-01 theo duyệt mô hình bản 1: Song đoản đổi thành **Song đao**, thêm **Thương** và **Liềm**, bỏ **Quạt sắt**. Mỗi loại có một bộ đòn chung (`WeaponProfile`); món cùng loại chỉ khác phẩm chất, sát thương, màu vệt và hiệu ứng đặc biệt (xem [weapon-quality.md](weapon-quality.md)).

### 3.1 Sáu loại

| Loại | Vai trò | Khác kiếm ở đâu | Chuỗi | Món (Thường · Tốt · Hiếm) |
| --- | --- | --- | --- | --- |
| **Kiếm** | Cân bằng, mốc | — | 3 nhát | Kiếm Gỗ · Kiếm Tre · Kiếm Kim Trúc |
| **Côn** | Quét rộng, đẩy lùi | Tầm 102, chậm, đẩy xa | 2 nhát | Côn Tre · Côn Lim · Lôi Côn |
| **Song đao** | Nhanh, áp sát | Đòn 0.20s, tầm 54, đẩy nhẹ giữ quái trong tầm | 4 nhát | Song Đao Đá Suối · Song Đao Thép · Song Đao Huyết Nguyệt |
| **Thương** | Đâm xa, hẹp | Tầm 120 nhưng vùng chỉ cao 20, trượt quái trên cao | 2 nhát | Thương Tre · Thương Sắt · Thương Rễ Trói |
| **Đại đao** | Nặng, phá giáp | Một nhát, đứng yên khi chém, ngắt được Bọ đang húc | 1 nhát | Đại Đao Mộc · Đại Đao Thép · Đại Đao Hổ Phách |
| **Liềm** | Móc, kéo quái | Nhát kết **kéo quái về** thay vì đẩy ra | 2 nhát | Liềm Cỏ · Liềm Thép · Liềm Bào Tử |

Bỏ: Quạt sắt (chủ dự án bỏ), Liềm xích (dây xích khó diễn bằng 1 ảnh; Liềm đơn thay vai trò kéo), cung làm đòn thường (trùng Phi Tiêu).

Côn và Thương cùng tầm xa nhưng khác cách dùng: Côn quét cung cao, trúng cả quái nhảy, đẩy ra; Thương đâm thẳng, xa hơn, vùng thấp và hẹp, giữ quái ở đầu mũi.

### 3.2 Kiếm (mốc)

- **Cơ chế:** chuỗi 3 nhát đã làm: chém ngang, hất lên, bổ xuống ×1.3.
- **Hợp với:** người mới, mọi quái.

### 3.3 Côn

- **Cơ chế:** nhát 1 quét ngang dài; nhát 2 quét vòng qua đầu, phủ cả sau lưng 30 px, ×1.2, đẩy 300/−130.
- **Mạnh:** đánh Nấm Lùn mà không bị chạm (102 px so với ~45 px). Đẩy quái ra xa.
- **Yếu:** hồi đòn dài, đánh hụt Bọ Vỏ Cây là ăn húc.

### 3.4 Song đao

- **Cơ chế:** hai đao cong ngắn, chuỗi 4 nhát: tay trước, tay sau, tay trước, chém chéo cả hai đao (×1.3, đẩy 200/−90). Nhát 1–3 đẩy rất nhẹ để quái ở lại trong tầm.
- **Mạnh:** DPS cao nhất, khởi đòn 0.04s nên ngắt quái lúc chuẩn bị rất dễ. Hợp hiệu ứng cộng dồn theo nhát (chảy máu).
- **Yếu:** tầm 54 px, phải áp sát; đổi đòn với quái là thua.

### 3.5 Thương

- **Cơ chế:** nhát 1 đâm thẳng; nhát 2 đâm xoáy lao 10 px, ×1.3, tầm 132.
- **Mạnh:** tầm xa nhất, trúng mọi quái trên đường đâm. An toàn với quái lao tới theo đường ngang (Bọ).
- **Yếu:** vùng cao 20 px, trượt quái đang nhảy hoặc đứng cao hơn; khi ngồi đâm thấp hơn nữa. Gần sát thì mũi thương đi quá quái (vùng bắt đầu từ 0, không trúng sau lưng).

### 3.6 Đại đao

- **Cơ chế:** giơ cao rồi bổ xuống. Đứng yên khi đang ra đòn. **Phá giáp:** ngắt được Bọ đang húc. Khựng 0.09s, rung 3 px.
- **Mạnh:** một nhát hạ Nấm, hai nhát hạ Bọ.
- **Yếu:** khởi đòn 0.25s, bấm muộn là trúng đòn trước.

### 3.7 Liềm

- **Cơ chế:** nhát 1 móc ngắn, đẩy rất nhẹ; nhát 2 giật về, ×1.2, **knockback x âm** (−160) kéo quái về phía người chơi.
- **Mạnh:** kéo quái ra khỏi chỗ an toàn của nó, gom quái lại cho Chém Xoáy, kéo quái tầm xa lại gần (map sau).
- **Yếu:** tầm 62, kéo quái về sát mình nên phải canh đỡ ngay sau đó.
- Chỉ kéo được khi đòn ngắt được quái (cùng luật đẩy lùi hiện tại); Bọ đang húc không bị kéo.

## 4. Thông số đề xuất

### 4.1 Bảng profile (nhát 1 của mỗi loại)

| Thông số | Kiếm | Côn | Song đao | Thương | Đại đao | Liềm |
| --- | --- | --- | --- | --- | --- | --- |
| `attack_time` | 0.28 | 0.40 | 0.20 | 0.34 | 0.55 | 0.30 |
| `active_from` | 0.05 | 0.12 | 0.04 | 0.08 | 0.25 | 0.06 |
| `active_to` | 0.18 | 0.24 | 0.12 | 0.18 | 0.36 | 0.16 |
| Hồi đòn | 0.10 | 0.16 | 0.08 | 0.16 | 0.19 | 0.14 |
| `hitbox_size` | 76×40 | 112×36 | 56×36 | 120×20 | 90×48 | 64×44 |
| `hitbox_size_low` | 76×22 | 112×20 | 56×20 | 120×14 | 90×26 | 64×24 |
| `reach` | 30 | 46 | 26 | 60 | 36 | 30 |
| Mép trước vùng đánh | 68 | 102 | 54 | 120 | 81 | 62 |
| `knockback` | 170/−90 | 260/−110 | 80/−40 | 140/−60 | 300/−160 | 60/−30 (nhát 2: −160/−40) |
| Chuỗi, hệ số nhát kết | 3, ×1.3 | 2, ×1.2 | 4, ×1.3 | 2, ×1.3 | 1 | 2, ×1.2 |
| Công Thường / Tốt | +5 / +10 | +7 / +12 | +4 / +7 | +6 / +11 | +15 / +22 | +5 / +9 |
| `skill_scale` | 1.0 | 0.95 | 1.3 | 1.05 | 0.5 | 1.0 |
| Vệt | ARC | LONG_ARC | ARC nhỏ | STAB | CHOP | ARC móc |
| Tính chất | — | — | — | Vùng hẹp | `breaks_armor`, đứng yên | Kéo quái |

### 4.2 Kiểm tra bằng số (món Thường)

DPS chuỗi = tổng sát thương cả chuỗi / tổng thời gian cả chuỗi. Thời gian hạ quái = tổng `attack_time` các nhát trước + `active_from` nhát cuối, đứng trong tầm và đánh liên tục.

| Loại | Sát thương từng nhát | DPS chuỗi | Tỉ lệ so với kiếm | Nấm (20) | Bọ (40) | Chém Xoáy cấp 1 |
| --- | --- | --- | --- | --- | --- | --- |
| Kiếm | 10 · 10 · 13 | 35.9 | 1.00 | 2 nhát · 0.32s | 4 nhát · 0.97s | 15 |
| Côn | 12 · 14 | 31.4 | 0.87 | 2 nhát · 0.54s | 4 nhát · 1.38s | 17 |
| Song đao | 9 · 9 · 9 · 12 | 44.0 | 1.23 | 3 nhát · 0.44s | 5 nhát · 0.92s | 18 |
| Thương | 11 · 14 | 33.3 | 0.93 | 2 nhát · 0.44s | 4 nhát · 1.20s | 17 |
| Đại đao | 20 | 36.4 | 1.01 | **1 nhát** · 0.25s | 2 nhát · 0.80s | 15 |
| Liềm | 10 · 12 | 33.3 | 0.93 | 2 nhát · 0.38s | 4 nhát · 1.04s | 15 |

Đọc bảng:

- Mọi loại nằm trong 0.87–1.23 lần kiếm. Loại DPS thấp bù bằng tầm (Côn, Thương) hoặc tính chất (Liềm kéo quái). Song đao cao nhất nhưng tầm ngắn nhất.
- Đại đao công +15 (tổng 20) để một nhát hạ Nấm.
- `skill_scale` giữ Chém Xoáy trong 15–18 cho mọi loại.
- Phẩm chất Tốt và Hiếm tăng công, không đổi bộ đòn. Hiệu ứng đặc biệt cân riêng trong [weapon-quality.md](weapon-quality.md).

### 4.3 Luật cân bằng giữ khi thêm vũ khí

1. DPS chuỗi trong khoảng **0.8–1.35 lần kiếm** cùng phẩm chất (bảng 4.2: 0.87–1.23).
2. Vũ khí mép trước > 90 px thì hồi đòn ≥ 0.15s. Vũ khí mép trước < 50 px thì khởi đòn ≤ 0.04s.
3. Mọi vũ khí phải ngắt được Bọ trong lúc chuẩn bị: `active_from` < 0.30s (chừa thời gian phản xạ ~0.2s trên 0.52s).
4. Sát thương Chém Xoáy cấp 1 nằm trong 13–18.
5. Không vũ khí nào hạ Bọ bằng 1 nhát ở bậc 1.

Ghi các luật này thành check trong `tests/smoke.gd` khi thêm từng món, để chỉnh số sau này không phá cân bằng mà không ai thấy.

## 5. Hoạt cảnh ra đòn

### 5.1 Ràng buộc

Atlas hiện mỗi pose chỉ có 1 khung: `wind`, `slash`, `recover` (mượn `idle` rồi xoay). Theo kế hoạch lớp (mục 3.2 của tài liệu nhân vật), vũ khí là ảnh rời gắn vào điểm nắm. Như vậy có thể diễn hoạt bằng **xoay vũ khí theo thời gian** và **dịch thân theo thời gian**, không cần vẽ thêm khung thân cho từng loại vũ khí.

Ba lớp chuyển động cho mỗi đòn:

1. **Thân:** pose theo giai đoạn (`wind` → `slash` → `recover`), cộng độ nghiêng và dịch ngang/dọc theo khóa thời gian.
2. **Vũ khí:** góc xoay quanh điểm nắm, nội suy giữa các khóa. Đây là phần tạo cảm giác "vung".
3. **Hiệu ứng:** vệt quét (smear) theo hình dạng của vũ khí, tia trúng đòn, hitstop, rung màn.

### 5.2 Dữ liệu thêm vào `WeaponProfile`

```
swing_keys: Array[SwingKey]      — khóa theo tỉ lệ thời gian 0..1 của đòn
  t: float                       — 0 = bắt đầu, 1 = hết attack_time
  pose: StringName               — wind | slash | recover | thrust
  weapon_angle: float            — độ, cộng thêm vào grip_angle của khung
  body_offset: Vector2           — dịch thân (lao tới, hạ thấp)
  body_tilt: float
sweep_shape: ARC | LONG_ARC | STAB | CHOP | FAN
hitstop: float                   — giây khựng hình khi trúng
shake: float                     — biên độ rung màn khi trúng
```

Nội suy góc vũ khí dùng ease-out trong lúc ra đòn (nhanh rồi chậm lại) và ease-in-out ở chuẩn bị. Trước khi có atlas tách vũ khí, có thể giữ cách vẽ hiện tại và chỉ dùng `body_offset`, `body_tilt`, `sweep_shape`, `hitstop`.

### 5.3 Kịch bản từng loại

Trục thời gian lấy theo bảng 4.1. Góc: 0° là vũ khí chĩa ngang về phía trước, âm là chĩa lên.

**Kiếm** (0.28s)

```
0.00 ─ wind ─ 0.05 ─────── slash ─────── 0.18 ── recover ── 0.28
kiếm  -110° (giơ sau vai)  → -20° → +25°           +10° → về idle
thân  ngả sau 3°           lao trước 4 px            trở lại
vệt   —                    ARC: lưỡi liềm r=49 (như hiện tại)
khựng 0.04s
```

**Côn** (0.40s)

```
0.00 ──── wind ──── 0.12 ───── slash ───── 0.24 ──── recover ──── 0.40
côn   -140° (vác qua vai)   → -60° → +35°            +35° giữ, rồi kéo về
thân  hạ trọng tâm 3 px      xoay hông, lao 6 px       chống côn, đứng lại
vệt   —                      LONG_ARC: cung mảnh r=80, dày 6, đầu côn có bụi
khựng 0.06s    rung 1 px
```

Điểm đọc hình: chuẩn bị dài và rõ (côn vác cao qua vai) để người chơi hiểu vì sao chậm. Đầu côn để lại tia bụi lá nơi chạm.

**Song đao** (0.20s mỗi nhát, chuỗi 4)

```
Nhát 1  wind 0.04 → slash 0.12 → recover 0.20   đao trước: -45° → +20°   ARC nhỏ r=34, trên
Nhát 2  như trên, đổi tay                         đao sau:  -30° → +30°   ARC nhỏ r=34, dưới
Nhát 3  như nhát 1
Nhát 4  hai đao chém chéo, lao 6 px              cả hai: -60° → +40°     hai ARC chéo nhau (X)
khựng   0.03s (nhát 1–3), 0.06s (nhát 4)
```

Điểm đọc hình: vệt nhát 1 và 2 chéo ngược nhau. Nhát 4 hai vệt cùng lúc thành chữ X để biết đã hết chuỗi.

**Thương** (0.34s, chuỗi 2)

```
0.00 ── wind ── 0.08 ──── thrust ──── 0.18 ──── recover ──── 0.34
thương  kéo lùi 6 px, 0°       đâm tới 0°, lao 4 px        rút về
vệt     —                       STAB: vệt thẳng dài 70
Nhát 2  như trên, lao 10 px, mũi xoáy (vệt STAB dài 80 + 3 vòng nhỏ quanh mũi), khựng 0.06s
```

Cần pose thân `thrust` (tay đưa thẳng). Trước khi có atlas mới, dùng `slash` với góc thương 0°.

**Đại đao** (0.55s)

```
0.00 ─────── wind ─────── 0.25 ──── slash ──── 0.36 ───── recover ───── 0.55
đao   -170° (giơ thẳng trên đầu, rung nhẹ)  → +60° (bổ xuống đất)   cắm đất, nhấc lên
thân  nhón lên 2 px, ngả sau               hạ thấp 5 px            gồng, đứng lên
vệt   ánh lóe trên lưỡi ở 0.20s            CHOP: vệt dọc rộng + vết nứt/bụi trên đất
khựng 0.09s    rung 3 px
```

Điểm đọc hình: ánh lóe ở cuối chuẩn bị cho biết đòn sắp ra, giống cách quái báo đòn. Bụi đất khi chạm sàn giúp hiểu vì sao đứng yên.

**Liềm** (0.30s, chuỗi 2)

```
0.00 ─ wind ─ 0.06 ──── slash ──── 0.16 ── recover ── 0.30
liềm  giơ cao -80°        móc xuống → +30°              về idle
vệt   —                   ARC móc: cung ngắn r=40, xoay +20° (cong vào trong)
Nhát 2 (giật về): thân lùi 4 px, liềm kéo ngang từ +30° về -20°, vệt cung ngược chiều, quái trượt về phía người chơi
```

### 5.4 Hitstop và rung màn

- **Hitstop:** khi đòn thường trúng, dừng `Ninja` và quái bị trúng trong `hitstop` giây (không dừng cả game, để HUD và âm thanh vẫn chạy). Làm bằng biến đếm trong `Ninja._physics_process` và `Enemy._physics_process`: còn đếm thì bỏ qua cập nhật vật lý.
- **Rung màn:** dịch `Camera2D.offset` ngẫu nhiên giảm dần trong 0.1–0.15s. Tôn trọng một tùy chọn tắt rung sau này.
- Hai mục này dùng chung cho mọi vũ khí, nên làm trước Đại đao. Kiếm cũng có lợi (0.04s).

## 6. Đồ họa cho từng vũ khí

Theo [skill ninja-art-production](../skills/ninja-art-production/SKILL.md): vẽ quay sang phải, alpha thật, đo điểm nắm trên ảnh nhận được, icon vẽ từ cùng ảnh.

| Loại | Hình dáng chung | Dài so với kiếm | Biến thể theo phẩm chất |
| --- | --- | --- | --- |
| Kiếm | Lưỡi thẳng, đầu tù, chắn khối | 1.0 (32 px) | Gỗ mật · tre xanh có đốt · tre vàng kim, chuôi đỏ |
| Côn | Thẳng, hai đầu bọc | ~1.7 (54 px) | Tre bọc vải màu khăn · gỗ lim bọc đồng · sắt sẫm có vạch sét xanh |
| Song đao | Lưỡi cong nhẹ, chắn tròn, cầm mỗi tay một thanh | ~0.7 (22 px) mỗi thanh | Đá phiến suối · thép sáng chắn đồng · thép sẫm lưỡi đỏ |
| Thương | Cán dài, cổ, mũi hình lá | ~1.8 (58 px) | Tre mũi đá · gỗ mũi thép tua đỏ · rễ cây quấn dây leo, mũi ngọc |
| Đại đao | Cán dài, lưỡi rộng sống thẳng, lưỡi cong | ~1.5 (46 px), bản gấp đôi | Gỗ sẫm sống rêu · thép · hổ phách |
| Liềm | Cán ngắn, lưỡi vuông góc cong vào trong | ~0.6 (18 px) | Sắt gỉ · thép · tím bào tử có chấm vàng |

Màu lấy từ bảng của Rừng Bờ Suối: tre, đá phiến, rêu ô-liu, gỗ ấm, ngọc, đồng. Món Hiếm thêm điểm nhấn màu của hiệu ứng (vạch sét, lưỡi đỏ, dây leo, chấm bào tử) và vệt chém cùng màu đó.

Pose thân cần thêm: `thrust` (Thương, nhát 4 Song đao có thể dùng chung).

### 6.1 Mô hình bản 2 (đã duyệt 2026-12-01)

![Mô hình vũ khí bản 2](../../art/concepts/weapons_v2.png)

- Ảnh: [art/concepts/weapons_v2.png](../../art/concepts/weapons_v2.png). Dựng lại: `godot --path . --script res://art/concepts/render_weapon_concepts.gd` (cần renderer đồ họa, không chạy `--headless`). Bản 1 đã thay bằng bản 2.
- Mỗi hàng một loại: ô trái là bộ đòn và tư thế đứng, ba ô phải là ba món theo phẩm chất. Mỗi ô có ảnh rời 1× và phóng to, Ninja đang chém với vệt màu của món, món Hiếm có thêm hạt màu hiệu ứng.
- Ảnh rời vẽ bằng mã trong [art/weapon_art.gd](../../art/weapon_art.gd): món cùng loại dùng chung một hàm vẽ, khác bảng màu và điểm nhấn. 1 px ảnh = 1 px trong game. Dùng làm hình tạm cho W2+ trước khi có atlas vẽ tay.
- Tay cầm còn tạm: vũ khí vẽ đè lên tay vì atlas chưa có lớp "tay trước" (ADR-0003).

Điểm cần duyệt:

| Món | Hỏi |
| --- | --- |
| Song đao | Lưỡi 15 px cong nhẹ đã đủ khác kiếm chưa? |
| Thương | Mũi lá 10 px có đủ đọc? Tua đỏ ở Thương Sắt có giữ không? |
| Liềm | Lưỡi to so với cán có ổn không? Cầm một liềm hay hai? |
| Đại đao | Lưỡi đã sửa thành sống thẳng, lưỡi cong. Đúng hướng chưa? |
| Món Hiếm | Tên, màu điểm nhấn và hiệu ứng (bảng trong weapon-quality.md) |

## 7. Thay đổi mã cần làm

| Việc | File | Ghi chú |
| --- | --- | --- |
| ✅ Thêm `skill_scale` vào profile, `Ninja.skill_damage()` nhân thêm | `items/weapon_profile.gd`, `demo/ninja.gd` | Kiếm 1.0 nên không đổi số hiện tại |
| Cờ `breaks_armor` trên `Hitbox`, `Enemy._on_hit` bỏ qua giáp khi có cờ | `combat/hitbox.gd`, `enemies/enemy.gd` | Một dòng điều kiện |
| ✅ Chuỗi đòn (`ComboStep`, kiếm 3 bước): [combat-feel.md](combat-feel.md) mục 2 | `items/weapon_profile.gd`, `demo/ninja.gd` | Nhát cuối đổi knockback và sát thương |
| `lock_move` (Đại đao đứng yên khi chém) | như trên | Đặt `velocity.x = 0` trong lúc `Action.ATTACK` |
| `parry_window`, `parry_mana`, `block_push_scale`, `riposte_mult` | như trên | `Ninja` đọc từ profile thay cho hằng `PARRY_*` |
| ✅ Hitstop + rung màn | `demo/ninja.gd`, `enemies/enemy.gd`, `demo/forest.gd` (camera), `combat/game_feel.gd` | Dùng chung mọi vũ khí. Xem [ADR-0006](../adr/0006-per-entity-hitstop.md) |
| Một phần ✅ `sweep_shape` (ARC, LONG_ARC, STAB, CHOP) vẽ trong `art/slash_fx.gd`. Còn `swing_keys` | `items/weapon_profile.gd`, `art/slash_fx.gd` | Vệt làm được trước khi có atlas tách vũ khí |
| Loại vũ khí trong `WeaponProfile.Type`: ✅ `STAFF`; thêm `SABERS`, `SPEAR`, `GLAIVE`, `SICKLE` khi làm | `items/weapon_profile.gd` | Thêm khi làm món tương ứng |
| Món mới + `ItemDB` + nơi rơi đồ | `items/data/`, `items/item_db.gd`, `enemies/data/` | Giữ ID ổn định cho save |

## 8. Lộ trình và câu hỏi mở

Lộ trình W1–W6 nằm ở [plans/roadmap-characters-weapons.md](../plans/roadmap-characters-weapons.md), phần W. Câu hỏi chọn vũ khí đợt 1 nằm ở [ADR-0008](../adr/0008-weapon-roster-wave-1.md).
