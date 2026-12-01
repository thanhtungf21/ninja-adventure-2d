# Thiết kế vũ khí: loại, cơ chế, hoạt cảnh ra đòn và cân bằng

Ngày: 2026-12-01. Tiếp nối [design-characters-weapons.md](design-characters-weapons.md) (mục 3.4). Bước 1 đã có `WeaponProfile` (`items/weapon_profile.gd`). Tài liệu này chốt danh sách vũ khí, thông số đề xuất và cách diễn hoạt cho từng loại.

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
| Tính chất đặc biệt | **mới**: `breaks_armor`, `combo`, `parry_bonus` | Lý do chọn vũ khí theo tình huống |
| Hệ số kỹ năng | **mới**: `skill_scale` | Giữ kỹ năng cân giữa các vũ khí |

Nguyên tắc: mỗi loại **mạnh rõ ở một trục, yếu rõ ở một trục**, còn lại gần kiếm. Kiếm là mốc 1.0.

## 3. Danh sách loại vũ khí

### 3.1 Đánh giá ứng viên

| Loại | Vai trò | Độ khác biệt với kiếm | Chi phí ảnh | Chi phí mã | Kết luận |
| --- | --- | --- | --- | --- | --- |
| **Kiếm** | Cân bằng | — | Có sẵn | Có sẵn | Giữ, làm mốc |
| **Côn** | Tầm xa, khống chế | Cao | 1 ảnh + vệt quét dài | Chỉ đổi số | **Làm đợt 1** |
| **Song đoản** (dao đôi) | Nhanh, áp sát | Cao | 2 ảnh nhỏ, cần điểm nắm tay sau | Chuỗi 3 nhát | **Làm đợt 1** |
| **Đại đao** | Nặng, phá giáp | Cao, có lời giải riêng cho Bọ Vỏ Cây | 1 ảnh lớn | Cờ phá giáp + hitstop | Đợt 2 |
| **Quạt sắt** | Phòng thủ, phản đòn | Trung bình, gắn với hệ đỡ | 1 ảnh | Sửa cửa sổ phản đòn | Đợt 2 |
| Thương / giáo | Đâm xa, hẹp | Trùng vai trò với Côn | 1 ảnh | Chỉ đổi số | Bỏ, hoặc thay Côn nếu thích đâm hơn quét |
| Liềm xích | Tầm trung, kéo quái | Cao | Xích nhiều đốt, khó diễn bằng 1 ảnh | Kéo quái, va chạm dây | Bỏ khỏi phạm vi gần |
| Cung / phi tiêu làm đòn thường | Tầm xa | Phá vai trò của kỹ năng Phi Tiêu | — | — | Bỏ |

**Đề xuất:** đợt 1 làm **Kiếm + Côn + Song đoản** (ba thế: cân bằng, tầm xa, tốc độ). Đợt 2 thêm **Đại đao** và **Quạt sắt** khi map có quái giáp hoặc quái đánh nhanh nhiều hơn.

### 3.2 Kiếm (mốc)

- **Cơ chế:** chém ngang trước mặt, như hiện tại. Không có tính chất riêng.
- **Hợp với:** người mới, mọi quái.
- **Món:** Kiếm Gỗ (+5), Kiếm Tre (+10). Bậc sau: Kiếm Thép (+16).

### 3.3 Côn

- **Cơ chế:** quét vòng cung dài từ trên xuống trước mặt. Vùng đánh dài, đẩy lùi mạnh, khởi đòn và hồi đòn chậm.
- **Mạnh:** đánh Nấm Lùn mà không bị chạm (tầm 102 px so với ~45 px của nấm). Đẩy quái ra xa, dễ kiểm soát nhóm.
- **Yếu:** hồi đòn dài, đánh hụt Bọ Vỏ Cây là ăn húc. Hạ Bọ chậm hơn kiếm.
- **Món:** Côn Tre (+7), Côn Lim (+12).

### 3.4 Song đoản

- **Cơ chế:** hai dao ngắn, đòn rất nhanh. Chuỗi 3 nhát: bấm trong 0.3s sau nhát trước thì sang nhát kế. Nhát 1 tay trước, nhát 2 tay sau, nhát 3 đâm cả hai dao, sát thương ×1.25 và có đẩy lùi. Đẩy lùi nhát 1–2 rất nhẹ để giữ quái trong tầm.
- **Mạnh:** DPS cao nhất, ngắt quái lúc chuẩn bị rất dễ (khởi đòn 0.03s).
- **Yếu:** tầm 46 px, gần như ngang tầm Nấm Lùn. Phải canh đỡ/né, đổi đòn với quái là thua.
- **Món:** Song Đoản Đá Suối (+3), Song Đoản Thép (+6).

### 3.5 Đại đao (đợt 2)

- **Cơ chế:** giơ cao rồi bổ xuống. Khởi đòn chậm, đứng yên khi đang ra đòn (không đi được). **Phá giáp:** trúng Bọ Vỏ Cây đang húc vẫn ngắt được. Hitstop dài và rung màn nhẹ.
- **Mạnh:** một nhát hạ Nấm, hai nhát hạ Bọ, chặn được đòn húc.
- **Yếu:** khởi đòn 0.25s, bấm muộn là trúng đòn trước. Không đi được khi chém.
- **Món:** Đại Đao Mộc (+15).

### 3.6 Quạt sắt (đợt 2)

- **Cơ chế:** đòn thường yếu, tầm ngắn. Khi cầm quạt: cửa sổ phản đòn 0.18 → 0.28s, mana nhận được khi phản đòn 10 → 15, bị đẩy lùi khi đỡ giảm một nửa. Đòn ngay sau phản đòn thành công gây ×2.
- **Mạnh:** người chơi giỏi đỡ/phản đòn, hồi mana nhanh để dùng kỹ năng.
- **Yếu:** DPS thấp nhất. Không phản đòn được thì đánh rất chậm.
- **Món:** Quạt Sắt (+3).

## 4. Thông số đề xuất

### 4.1 Bảng profile

| Thông số | Kiếm | Côn | Song đoản | Đại đao | Quạt sắt |
| --- | --- | --- | --- | --- | --- |
| `attack_time` | 0.28 | 0.40 | 0.18 | 0.55 | 0.26 |
| `active_from` | 0.05 | 0.12 | 0.03 | 0.25 | 0.05 |
| `active_to` | 0.18 | 0.24 | 0.10 | 0.36 | 0.15 |
| Hồi đòn | 0.10 | 0.16 | 0.08 | 0.19 | 0.11 |
| `hitbox_size` | 76×40 | 112×36 | 48×34 | 90×48 | 60×44 |
| `hitbox_size_low` | 76×22 | 112×20 | 48×20 | 90×26 | 60×24 |
| `reach` | 30 | 46 | 22 | 36 | 24 |
| Mép trước vùng đánh | 68 | 102 | 46 | 81 | 54 |
| `knockback` | 170/−90 | 260/−110 | 80/−40 (nhát 3: 200/−90) | 300/−160 | 140/−80 |
| Công vũ khí bậc 1 / 2 | +5 / +10 | +7 / +12 | +3 / +6 | +15 / +22 | +3 / +6 |
| `skill_scale` | 1.0 | 0.95 | 1.4 | 0.5 | 1.2 |
| Tính chất | — | — | `combo = 3` | `breaks_armor`, đứng yên | `parry_bonus` |

### 4.2 Kiểm tra bằng số (vũ khí bậc 1)

Thời gian hạ quái = (số nhát − 1) × `attack_time` + `active_from`, giả sử đứng trong tầm và đánh liên tục.

| Vũ khí | Sát thương/nhát | DPS | Nấm (20 máu) | Bọ (40 máu) | Chém Xoáy (×1.5 × `skill_scale`) |
| --- | --- | --- | --- | --- | --- |
| Kiếm | 10 | 35.7 | 2 nhát · 0.33s | 4 nhát · 0.89s | 15 |
| Côn | 12 | 30.0 | 2 nhát · 0.52s | 4 nhát · 1.32s | 17 |
| Song đoản | 8 (nhát 3: 10) | ~48 (26 sát thương / 0.54s mỗi chuỗi) | 3 nhát · 0.39s | 5 nhát (8+8+10+8+8) · 0.75s | 17 |
| Đại đao | 20 | 36.4 | **1 nhát** · 0.25s | 2 nhát · 0.80s | 15 |
| Quạt sắt | 8 (sau phản đòn 16) | 30.8 | 3 nhát · 0.57s | 5 nhát · 1.09s | 14 |

Đọc bảng:

- DPS nằm trong khoảng 30–48. Vũ khí DPS thấp bù bằng tầm (Côn) hoặc an toàn (Quạt). Song đoản DPS cao nhất nhưng tầm ngắn nhất.
- Đại đao để công +15 (tổng 20) để **một nhát hạ Nấm**. Với +14 sẽ thành 2 nhát, mất cảm giác nặng.
- `skill_scale` kéo sát thương kỹ năng của mọi vũ khí về khoảng 14–17, để kỹ năng không bị vũ khí quyết định. Thiếu hệ số này thì Chém Xoáy của Đại đao là 30, của Song đoản là 12.
- Côn khởi đòn 0.12s vẫn ngắt kịp Bọ (chuẩn bị 0.52s) và Nấm (0.9s). Đại đao 0.25s cũng kịp nếu bấm ngay khi quái nháy chuẩn bị, nên Bọ không trở thành bài toán không giải được.
- Bậc 2 tăng công khoảng +50–100% phần vũ khí, như cặp Kiếm Gỗ → Kiếm Tre hiện có. Không đổi profile giữa các bậc, chỉ đổi số công và màu.

### 4.3 Luật cân bằng giữ khi thêm vũ khí

1. DPS lý thuyết trong khoảng **0.8–1.35 lần kiếm** cùng bậc (Côn 0.84, Quạt 0.86, Song đoản 1.35).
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

**Song đoản** (0.18s mỗi nhát, chuỗi 3)

```
Nhát 1  wind 0.03 → slash 0.10 → recover 0.18   dao trước: -45° → +20°  ARC nhỏ r=30, trên
Nhát 2  như trên, đổi tay                         dao sau:  -30° → +30°  ARC nhỏ r=30, dưới
Nhát 3  pose thrust, lao 10 px                   hai dao:  0° (đâm)       STAB: vệt thẳng dài 50
khựng   0.02s (nhát 1–2), 0.05s (nhát 3)
```

Điểm đọc hình: vệt nhát 1 và 2 chéo ngược nhau thành hình chữ X. Nhát 3 có tư thế khác hẳn (đâm thẳng) để người chơi biết đã hết chuỗi. Bỏ chuỗi nếu bấm muộn hơn 0.3s, quay lại nhát 1.

**Đại đao** (0.55s)

```
0.00 ─────── wind ─────── 0.25 ──── slash ──── 0.36 ───── recover ───── 0.55
đao   -170° (giơ thẳng trên đầu, rung nhẹ)  → +60° (bổ xuống đất)   cắm đất, nhấc lên
thân  nhón lên 2 px, ngả sau               hạ thấp 5 px            gồng, đứng lên
vệt   ánh lóe trên lưỡi ở 0.20s            CHOP: vệt dọc rộng + vết nứt/bụi trên đất
khựng 0.09s    rung 3 px
```

Điểm đọc hình: ánh lóe ở cuối chuẩn bị cho biết đòn sắp ra, giống cách quái báo đòn. Bụi đất khi chạm sàn giúp hiểu vì sao đứng yên.

**Quạt sắt** (0.26s)

```
0.00 ─ wind ─ 0.05 ──── slash ──── 0.15 ── recover ── 0.26
quạt  gập, -60°       mở xòe, quét -40° → +30°       gập lại
vệt   —               FAN: hình rẻ quạt mờ, nan quạt sáng
Đỡ    pose guard với quạt xòe che trước ngực. Phản đòn thành công: quạt lóe vàng, vệt FAN xoay 1 vòng
```

### 5.4 Hitstop và rung màn

- **Hitstop:** khi đòn thường trúng, dừng `Ninja` và quái bị trúng trong `hitstop` giây (không dừng cả game, để HUD và âm thanh vẫn chạy). Làm bằng biến đếm trong `Ninja._physics_process` và `Enemy._physics_process`: còn đếm thì bỏ qua cập nhật vật lý.
- **Rung màn:** dịch `Camera2D.offset` ngẫu nhiên giảm dần trong 0.1–0.15s. Tôn trọng một tùy chọn tắt rung sau này.
- Hai mục này dùng chung cho mọi vũ khí, nên làm trước Đại đao. Kiếm cũng có lợi (0.04s).

## 6. Đồ họa cho từng vũ khí

Theo [skill ninja-art-production](skills/ninja-art-production/SKILL.md): vẽ quay sang phải, alpha thật, đo điểm nắm trên ảnh nhận được, icon vẽ từ cùng ảnh.

| Món | Hình dáng | Vật liệu, màu | Dài so với kiếm gỗ |
| --- | --- | --- | --- |
| Kiếm Gỗ | Bản rộng, đầu tù | Gỗ mật | 1.0 |
| Kiếm Tre | Mảnh, đốt sáng, chuôi quấn | Tre xanh vàng | 1.0 |
| Côn Tre | Thẳng, 3 đốt rõ, hai đầu bọc vải | Tre ngả vàng, vải đất nung giống khăn | ~1.7 |
| Côn Lim | Thẳng, đầu bọc đồng | Gỗ lim sẫm, đồng xỉn | ~1.7 |
| Song Đoản Đá Suối | Lưỡi ngắn tam giác, chuôi quấn dây | Đá phiến xám xanh của suối | ~0.45 mỗi con |
| Đại Đao Mộc | Lưỡi to cong, chuôi dài | Gỗ sẫm, rêu ô-liu ở sống đao | ~1.5, bản gấp đôi |
| Quạt Sắt | Gập: thanh dẹt. Xòe: rẻ quạt 7 nan | Sắt sẫm, giấy ngà, viền ngọc giống dấu cổng | ~0.8 |

Màu lấy từ bảng của Rừng Bờ Suối để vũ khí ăn khớp với map: tre, đá phiến, rêu ô-liu, gỗ ấm, ngọc. Viền vũ khí đậm hơn thân một bậc để đọc được khi vung nhanh.

Pose thân cần thêm: `thrust` (Song đoản nhát 3), có thể dùng cho thương sau này. Quạt sắt cần biến thể ảnh xòe/gập, tức 2 ảnh.

## 7. Thay đổi mã cần làm

| Việc | File | Ghi chú |
| --- | --- | --- |
| Thêm `skill_scale` vào profile, `Ninja.skill_damage()` nhân thêm | `items/weapon_profile.gd`, `demo/ninja.gd` | Kiếm 1.0 nên không đổi số hiện tại |
| Cờ `breaks_armor` trên `Hitbox`, `Enemy._on_hit` bỏ qua giáp khi có cờ | `combat/hitbox.gd`, `enemies/enemy.gd` | Một dòng điều kiện |
| Chuỗi đòn: `combo`, `combo_window`, `combo_finisher_mult` + đếm nhát trong `Ninja` | `items/weapon_profile.gd`, `demo/ninja.gd` | Nhát cuối đổi knockback và sát thương |
| `lock_move` (Đại đao đứng yên khi chém) | như trên | Đặt `velocity.x = 0` trong lúc `Action.ATTACK` |
| `parry_window`, `parry_mana`, `block_push_scale`, `riposte_mult` | như trên | `Ninja` đọc từ profile thay cho hằng `PARRY_*` |
| Hitstop + rung màn | `demo/ninja.gd`, `enemies/enemy.gd`, `demo/forest.gd` (camera) | Dùng chung mọi vũ khí |
| `swing_keys`, `sweep_shape` và vẽ vệt theo hình | `items/weapon_profile.gd`, `demo/ninja.gd` | Vệt làm được trước khi có atlas tách vũ khí |
| Loại vũ khí: thêm `STAFF`, `DAGGERS`, `GREATBLADE`, `FAN` vào `WeaponProfile.Type` | `items/weapon_profile.gd` | Thêm khi làm món tương ứng |
| Món mới + `ItemDB` + nơi rơi đồ | `items/data/`, `items/item_db.gd`, `enemies/data/` | Giữ ID ổn định cho save |

## 8. Lộ trình

| Bước | Nội dung | Phụ thuộc | Kiểm tra |
| --- | --- | --- | --- |
| W1 | `skill_scale`, hitstop, rung màn, vệt theo hình | Không | Smoke test; kiếm cho cảm giác nặng hơn, số không đổi |
| W2 | Côn Tre (profile + món + rơi đồ). Vẽ tạm bằng mã (thanh dài + vệt LONG_ARC) | W1 | Hạ Nấm không bị chạm; đánh hụt Bọ thì bị húc |
| W3 | Song đoản + chuỗi 3 nhát + pose `thrust` | W1 | Chuỗi bỏ khi bấm muộn; nhát 3 đẩy lùi |
| W4 | Atlas tách vũ khí + `swing_keys` (bước 3 của tài liệu nhân vật) | Atlas mới | Ảnh chụp trong game cho từng vũ khí, hai hướng |
| W5 | Đại đao (`breaks_armor`, `lock_move`) | W1 | Ngắt được Bọ đang húc |
| W6 | Quạt sắt (thông số phản đòn theo profile) | W1 | Phản đòn trong 0.28s; đòn sau phản đòn ×2 |

W2 và W3 có thể chơi thử bằng hình vẽ tạm từ mã trước khi có atlas, để chốt số trước khi tốn công vẽ.

## 9. Cần chủ dự án chốt

1. Đợt 1 làm **Côn + Song đoản** như đề xuất, hay đổi Côn thành Thương (đâm thay vì quét)?
2. Chuỗi đòn chỉ cho Song đoản, hay mọi vũ khí đều có chuỗi 2–3 nhát?
3. Có giới hạn loại vũ khí theo nhân vật không (liên quan mục 3.5 tài liệu nhân vật)? Nếu chỉ có Ninja thì Ninja dùng được tất cả.
4. Nơi lấy vũ khí mới: quái rơi, rương trong map, hay mua/rèn ở làng?
