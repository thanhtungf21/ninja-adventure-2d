# Phân tích: kho đồ, trang bị, bản đồ, nâng cấp kỹ năng và quái

Ngày 2026-12-01 · **Đã duyệt phương án A và triển khai đủ bước 1–7** · Dựa trên code sau đợt [rà soát chiến đấu](../reviews/review-combat.md). Kết quả và các điểm lệch so với đề xuất ở [mục 9](#9-kết-quả-triển-khai).

## 0. Tóm tắt

| Hạng mục | Đề xuất chính | Ảnh hưởng tới code hiện tại |
| --- | --- | --- |
| Chỉ số | Thêm `CharacterStats`: chỉ số gốc + trang bị → sát thương, máu tối đa, giáp, tốc độ | `Ninja.SPEED`, `MAX_HEALTH`, `ATTACK_DAMAGE` đang là hằng số, phải đổi sang đọc từ Stats |
| Thang số | Nhân mọi số máu và sát thương lên 10 lần | Giáp giảm theo phần trăm cần số đủ lớn. Với máu 5 và sát thương 1, giáp không có chỗ để tác dụng |
| Kho đồ | `ItemData` (Resource) + `Inventory` (túi 24 ô) + `Equipment` (4 ô) | Mới hoàn toàn. Mảnh Vỏ Cây trở thành vật phẩm trong túi |
| Bản đồ | `AreaMap` theo khu, ô đã khám phá, điểm đánh dấu | Mới. Hiện có một màn ngang dài 1540px |
| Kỹ năng | Mỗi kỹ năng có 5 cấp, mỗi cấp là một `SkillLevel`. Nâng bằng điểm kỹ năng | `SkillData` thêm mảng cấp. `SkillCaster.unlocked` đổi thành `levels` |
| Quái | `EnemyData` + lớp `Enemy` chung + **poise** (chịu đòn). Thêm Nấm Lùn là quái dễ nhất | Tách `Beetle` thành lớp con của `Enemy` |
| Giao diện | Một màn tạm dừng có 4 tab: Nhân vật, Túi, Kỹ năng, Bản đồ | Mới. HUD giữ nguyên |

**Rủi ro lớn nhất:** tốc độ từ giày làm hỏng thiết kế vực. Theo mô phỏng ở mục 1.4, với code trước đợt này (đã có coyote time), nhảy thường suýt qua được vực mà không cần Lướt Gió. Chỉ cần giày +5% tốc độ là qua được. Đã sửa: vực rộng 260px, giày tối đa +15%.

## 1. Chỉ số và trang bị

### 1.1 Bốn ô trang bị

| Ô | Chỉ số chính | Chỉ số phụ (tùy chọn) |
| --- | --- | --- |
| Vũ khí | Sát thương | Tốc đánh |
| Nón | Máu, giáp | — |
| Áo | Máu, giáp (nhiều hơn nón) | — |
| Giày | Tốc độ di chuyển (%) | — |

Đúng như yêu cầu: sát thương chỉ đến từ vũ khí, máu và giáp đến từ nón và áo, tốc độ đến từ giày. Cột chỉ số phụ để trống cho bản đầu.

### 1.2 Công thức

Thang số mới (nhân 10): người chơi có 100 máu gốc, 10 sát thương gốc. Bọ Vỏ Cây có 40 máu và đánh 10.

```
attack      = base_attack + weapon.attack
max_health  = base_health + hat.health + armor.health
armor       = hat.armor + armor.armor
move_speed  = BASE_SPEED * (1 + min(boots.speed_pct, SPEED_CAP))

Sát thương người chơi gây ra:
  đánh thường = attack * 1.0
  kỹ năng     = attack * skill_level.multiplier + skill_level.flat

Sát thương người chơi nhận:
  taken = max(1, round(raw * 100 / (100 + armor)))
```

- **Giáp tính theo phần trăm**, không trừ thẳng. 20 giáp giảm khoảng 17%, 100 giáp giảm 50%. Giáp càng cao càng ít hiệu quả nên không bao giờ miễn nhiễm. Trừ thẳng (`raw - armor`) dễ thành miễn nhiễm hoàn toàn khi quái đánh nhỏ.
- **Đổi máu tối đa khi thay đồ:** máu tối đa tăng thì máu hiện tại tăng theo phần chênh lệch. Máu tối đa giảm thì máu hiện tại bị cắt xuống. Không cho thay đồ để hồi máu.
- **Kỹ năng ăn theo vũ khí**, nên đổi vũ khí tốt hơn thì kỹ năng cũng mạnh lên. Hồi Khí nên hồi theo phần trăm máu tối đa (ví dụ 20%) thay vì số cố định.

### 1.3 Vật phẩm mẫu bản đầu

| Vật phẩm | Ô | Chỉ số | Nguồn |
| --- | --- | --- | --- |
| Kiếm Gỗ | Vũ khí | +0 (mặc định) | Có sẵn |
| Kiếm Tre | Vũ khí | +5 sát thương | Rơi từ Bọ Vỏ Cây |
| Nón Vải | Nón | +10 máu, +5 giáp | Rơi từ Nấm Lùn |
| Áo Vải | Áo | +20 máu, +10 giáp | Phần thưởng nhiệm vụ |
| Giày Cỏ | Giày | +8% tốc độ | Rương trong rừng |
| Mảnh Vỏ Cây | Nguyên liệu | Xếp chồng tối đa 99 | Bọ Vỏ Cây |
| Bình Máu Nhỏ | Tiêu hao | Hồi 30 máu | Rơi ngẫu nhiên |

### 1.4 Rủi ro: tốc độ và vực

Vực rộng 212px. Thân nhân vật rộng 24px nên khoảng phải bay thật sự chỉ còn khoảng **188px**. Mô phỏng với trọng lực 1180 và vận tốc nhảy 420:

| Tốc độ | Nhảy từ mép | Nhảy trễ trong coyote time |
| --- | --- | --- |
| 245 (gốc) | 172px | 188px (vừa chạm ngưỡng) |
| +5% | 180px | 197px (**qua vực**) |
| +10% | 189px | 207px |
| +15% | 197px | 216px |

Coyote time thêm ở đợt trước đã đẩy nhảy thường sát ngưỡng qua vực. Bộ kiểm thử không bắt được vì nó nhảy từ một vị trí cố định, không nhảy trễ ở mép. Cần làm cả hai:

1. **Nới vực ra khoảng 260px** (`GAP_END` từ 1062 lên khoảng 1110). Khi đó khoảng bay thật là 236px, đủ chỗ cho giày +15%. Nhảy kèm lướt vẫn qua thoải mái (khoảng 270px).
2. **Giới hạn tổng tốc độ cộng thêm `SPEED_CAP = 15%`.** Mọi vực hoặc khoảng cách bắt buộc dùng kỹ năng phải tính theo tốc độ tối đa này.
3. Thêm một mục kiểm thử: nhảy trễ tối đa ở mép với tốc độ tối đa vẫn phải rơi vực.

## 2. Kho đồ

### 2.1 Dữ liệu

```
ItemData (Resource)
  id, display_name, description, icon
  kind: EQUIPMENT | MATERIAL | CONSUMABLE | QUEST
  slot: WEAPON | HAT | ARMOR | BOOTS        (chỉ khi EQUIPMENT)
  attack, health, armor, speed_pct          (cộng vào Stats)
  stack_max: 1 cho trang bị, 99 cho nguyên liệu
  rarity: COMMON | RARE                      (chỉ đổi màu viền, không đổi luật)
  level_required

Inventory (Node)          túi 24 ô, mỗi ô { item: ItemData, count: int } hoặc trống
  add(item, n) -> phần thừa không vừa túi
  remove(item, n), move(a, b), swap(a, b), count_of(item)
  signal changed(index)

Equipment (Node)          { WEAPON, HAT, ARMOR, BOOTS } -> ItemData
  equip(bag_index): đổi chỗ với món đang mặc
  unequip(slot): trả về túi, thất bại nếu túi đầy
  signal changed(slot)

CharacterStats (Node)     nghe Equipment.changed, tính lại chỉ số, phát signal stats_changed
```

- Bản đầu, mỗi món là một `ItemData` cố định. Nếu sau này có chỉ số ngẫu nhiên thì thêm `ItemInstance` bọc `ItemData`. Chưa cần làm ngay.
- **Nhặt đồ:** quái rơi vật phẩm theo bảng rơi `LootTable` (danh sách món kèm tỉ lệ) gắn trong `EnemyData`. Vật phẩm rơi nằm trên đất, đi qua là nhặt. Túi đầy thì món vẫn nằm đó và hiện thông báo "Túi đầy".
- **Nhiệm vụ:** Mảnh Vỏ Cây thành vật phẩm loại QUEST trong túi, nên tiến độ 0/3 bằng `inventory.count_of(shard)`. Khi trả nhiệm vụ thì gọi `remove()`. Cách này khớp với mô tả trong [technical-design.md](technical-design.md).
- **Bản lưu:** chỉ lưu `id` và `count` của từng ô, cùng `id` của 4 ô trang bị. Khi tải mà gặp `id` không còn tồn tại thì bỏ qua món đó và ghi log.

### 2.2 Thao tác

| Thao tác | Bàn phím | Cảm ứng |
| --- | --- | --- |
| Mở và đóng | Tab (hoặc I) | Nút túi trên HUD |
| Di chuyển chọn | Phím mũi tên hoặc WASD | Chạm vào ô |
| Mặc hoặc dùng | Enter hoặc J | Chạm lần hai, hoặc nút "Mặc" |
| Tháo ra | Enter trên ô trang bị | Nút "Tháo" |
| Vứt | X, có hỏi xác nhận nếu là trang bị | Nút "Vứt" |
| Chuyển tab | Q / E | Chạm vào tab |

## 3. Bản đồ người chơi

- **Dữ liệu:** mỗi khu có một `AreaData` gồm tên, kích thước thật, danh sách ô lưới (ví dụ ô 240×180px), các lối nối sang khu khác và các điểm đánh dấu cố định (NPC, cổng, rương).
- **Khám phá:** nhân vật đi vào ô nào thì ô đó được đánh dấu đã khám phá. Ô chưa đến thì vẽ mờ (sương mù). Lưu danh sách ô đã khám phá theo từng khu.
- **Điểm đánh dấu:** vị trí người chơi (mũi tên theo hướng nhìn), NPC nhiệm vụ, cổng, checkpoint, vật phẩm nhiệm vụ đang rơi. Chỉ hiện điểm đánh dấu trong ô đã khám phá, trừ mục tiêu nhiệm vụ đang làm.
- **Hai mức:** bản đồ thế giới (Làng ↔ Rừng, chỉ có các khối và đường nối) và bản đồ khu (ô lưới chi tiết). Bản đầu chỉ có hai khu nên chỉ cần bản đồ khu. Bản đồ thế giới để sau.
- **Bản đồ nhỏ góc màn hình:** không cần ở bản đầu. Màn hiện tại là một dải ngang, một thanh tiến độ mỏng trên HUD là đủ.
- Không bắt người chơi phải tìm mua bản đồ như một số game metroidvania. Bản đầu ngắn 5–10 phút nên cho tự vẽ khi khám phá.

## 4. Nâng cấp kỹ năng

### 4.1 Dữ liệu

```
SkillLevel (Resource)
  multiplier, flat          sát thương = attack * multiplier + flat
  mana_cost, cooldown
  extra: Dictionary         chỉ số riêng từng loại: số phi tiêu, khoảng lướt, % hồi máu...
  required_player_level
  cost_points

SkillData
  levels: Array[SkillLevel]   cấp 1 nằm ở levels[0], tối đa 5 cấp

SkillCaster
  levels: Dictionary  id -> cấp hiện tại (0 = chưa học)
  upgrade(id) -> Result: OK | MAX_LEVEL | NOT_ENOUGH_POINTS | LEVEL_TOO_LOW
```

`is_unlocked(id)` trở thành `levels[id] > 0`. Lướt Gió vẫn mở bằng mảnh: nhặt mảnh là đặt cấp 1.

### 4.2 Nguồn điểm

Đề xuất: **giết quái nhận kinh nghiệm, lên cấp nhân vật nhận 1 điểm kỹ năng.** Mỗi cấp kỹ năng còn yêu cầu cấp nhân vật tối thiểu, để người chơi không dồn hết điểm vào một kỹ năng quá sớm. Cách khác là nâng bằng nguyên liệu tại NPC ở làng, đúng tinh thần "về làng học kỹ năng" trong [game-design.md](../product/game-design.md). Hai cách có thể kết hợp: điểm để nâng cấp 1–3, thêm nguyên liệu cho cấp 4–5.

### 4.3 Bảng cấp mẫu

| Kỹ năng | Cấp 1 | Cấp 3 | Cấp 5 |
| --- | --- | --- | --- |
| Lướt Gió | 156px, 10 mana, hồi 0.8s | 175px, 8 mana | 195px, 6 mana, hồi 0.6s, miễn sát thương lâu hơn |
| Chém Xoáy | ×1.5 sát thương, 15 mana, hồi 3s | ×1.9 | ×2.4, vùng chém rộng hơn 20% |
| Phi Tiêu | ×1.0, 1 phi tiêu | ×1.2, 2 phi tiêu xòe | ×1.4, 3 phi tiêu, xuyên 1 mục tiêu |
| Hồi Khí | 20% máu, 25 mana, hồi 8s | 25% | 30%, hồi 6s |

Khoảng lướt tăng theo cấp cũng ảnh hưởng tới thiết kế vực. Mọi vực bắt buộc dùng kỹ năng phải tính theo **cấp 1**, không theo cấp tối đa.

## 5. Quái đa dạng hơn

### 5.1 Khung chung

```
EnemyData (Resource)
  max_health, damage, move_speed, detect_range, attack_range
  windup_time, active_time, recover_time
  attack_cooldown           thời gian chờ tối thiểu giữa hai đòn
  poise                     chịu được bao nhiêu sát thương trước khi bị ngắt đòn
  armored_phases            các giai đoạn không bị ngắt (ví dụ CHARGE của Bọ Vỏ Cây)
  hitstun_time, knockback_resist
  xp, loot: LootTable

Enemy (CharacterBody2D)     máy trạng thái chung, Health, Hurtbox, Hitbox, xử lý poise
  ├─ Mushroom               Nấm Lùn: húc ngắn
  ├─ Beetle                 Bọ Vỏ Cây: lao
  └─ ForestBird (sau này)   Chim Rừng: bổ nhào từ trên cao
```

```
PATROL ──thấy mục tiêu──▶ CHASE ──vào tầm đánh và hết attack_cooldown──▶ WINDUP ──▶ ATTACK ──▶ RECOVER ──▶ CHASE
  ▲                                                                       │           │
  │                         bị ngắt đòn (poise về 0)                      ▼           ▼
  └── mất mục tiêu ◀── COOLDOWN ◀────────────────────────────────────── HITSTUN ◀────┘
```

### 5.2 Cơ chế ngắt đòn (cancel)

- Mỗi đòn trúng trừ poise của quái. Poise về 0 (hoặc nhỏ hơn 0) thì quái **bị ngắt đòn**:
  1. Hủy đòn đang chuẩn bị (WINDUP) hoặc đang ra (ATTACK), tắt Hitbox ngay.
  2. Chuyển sang HITSTUN trong `hitstun_time` và bị đẩy lùi.
  3. Sau HITSTUN là COOLDOWN: **quên ý định tấn công**, không được ra đòn trong `attack_cooldown` giây, chỉ đi theo hoặc lùi. Nhờ vậy quái không đánh trả ngay sau khi tỉnh.
  4. Hồi đầy poise khi rời HITSTUN.
- Giai đoạn nằm trong `armored_phases` vẫn nhận sát thương nhưng không bị ngắt. Bọ Vỏ Cây khi đang lao là ví dụ.
- Giữ cơ chế chống khóa cứng hiện có: sau khi bị ngắt có một khoảng ngắn không bị ngắt tiếp (hiện tại là `STAGGER_GRACE` 0.8s).

### 5.3 Nấm Lùn: quái dễ nhất

| Thông số | Nấm Lùn | Bọ Vỏ Cây (so sánh) |
| --- | --- | --- |
| Máu | 20 (2 đòn thường) | 40 |
| Sát thương | 8 | 10 |
| Tốc độ đi | 30px/s | 57px/s (lao 308px/s) |
| Tầm phát hiện | 90px | 113px |
| Chuẩn bị đòn | **0.9s**, phồng to và đổi màu, dấu "!" | 0.52s |
| Ra đòn | Húc ngắn 40px, 0.25s | Lao 0.36s |
| Hồi sau đòn | 1.0s, đứng yên, mở người | 0.45s |
| Chờ giữa hai đòn | 2.0s | 0s |
| Poise | **0**: đòn nào trúng cũng ngắt | Cứng người khi lao |
| Kinh nghiệm, đồ rơi | 5 XP, 30% Nón Vải | 12 XP, Mảnh Vỏ Cây và 20% Kiếm Tre |

Người chơi học được ba bài từ Nấm Lùn: nhìn dấu hiệu báo đòn, đánh khi nó đang chuẩn bị để ngắt, và đỡ hoặc phản đòn với một đòn chậm. Đặt 2 con ở khu đầu rừng, trước Bọ Vỏ Cây.

### 5.4 Bậc độ khó về sau

| Bậc | Quái | Bài học |
| --- | --- | --- |
| 1 | Nấm Lùn | Báo đòn chậm, ngắt đòn dễ |
| 2 | Bọ Vỏ Cây | Cứng người khi lao: phải đỡ, né hoặc lướt |
| 3 | Chim Rừng | Bổ nhào chéo ở độ cao đầu người: **ngồi để né**, đánh khi nó hạ xuống |

Chim Rừng là cách tự nhiên để thao tác ngồi có tác dụng. Đây là việc còn mở từ đợt trước.

## 6. Giao diện (theo luồng ui-flow)

**1. Loại task:** REVIEW và đề xuất. Chưa sửa code giao diện.

**2. Ngữ cảnh:** người chơi PC (bàn phím), sau này là điện thoại (cảm ứng, màn ngang 960×540 logic). Mở màn này giữa các trận để: so sánh và mặc đồ tốt hơn, nâng kỹ năng, xem mình đang ở đâu và mục tiêu ở đâu. Hành động chính: **chọn món → thấy hơn hay kém → mặc**.

**3. Skill đã nạp:** `ui-ux-pro-max` (đã nạp từ đợt trước, áp các nguyên tắc: không chỉ dựa vào màu, vùng chạm ≥ 44px, điều hướng bàn phím, tương phản). Không có `design:design-critique`, `design:accessibility-review`, `mobile-native`.

**4. Tham khảo:**

| Nguồn | Pattern | Vì sao hiệu quả | Áp dụng |
| --- | --- | --- | --- |
| [Inventory UI design guide (abratabia)](https://www.abratabia.com/game-ui-design/inventory-ui.php) | Khi chọn món mà ô tương ứng đã có đồ thì hiện ngay chênh lệch chỉ số. Trên cảm ứng, chạm để mở chi tiết thay cho rê chuột | So sánh là quyết định chính của màn này | Ô chi tiết luôn hiện "+5 sát thương ▲" hoặc "−3 giáp ▼" so với đồ đang mặc |
| [Inventory and crafting systems players enjoy (StraySpark)](https://www.strayspark.studio/blog/inventory-crafting-system-players-enjoy) | Màu xanh cho tăng, đỏ cho giảm, kèm số chênh lệch | Đọc nhanh | Dùng màu, kèm mũi tên và dấu +/− để không chỉ dựa vào màu |
| [Last Epoch forum: tooltip observations](https://forum.lastepoch.com/t/tooltip-observations/27400) | Người chơi phàn nàn tooltip che mất lưới đồ | Tooltip nổi đè lên vùng đang thao tác | Đặt ô chi tiết ở vị trí cố định bên phải, không nổi theo con trỏ |
| [Hollow Knight: map and discovery](https://saschb2b.github.io/game-mechanics/games/hollow-knight/map-and-discovery) · [A.V. Club](https://www.avclub.com/hollow-knights-ingenious-map-system-ensures-theres) | Bản đồ chỉ ghi lại nơi đã đi, điểm đánh dấu quan trọng nổi bật | Bản đồ thành nhật ký đường đi, khuyến khích khám phá | Sương mù theo ô, chỉ mục tiêu nhiệm vụ được hiện trước |
| [Game Developer: enemy attacks and telegraphing](https://gamedeveloper.com/design/enemy-attacks-and-telegraphing) · [Angeline Era devlog: poise and clarity](https://han-tani.itch.io/angeline-era/devlog/500239/005-combat-system-1-poise-and-clarity) | Báo đòn bằng nhiều kênh (dáng, màu, âm thanh). Luật poise phải rõ ràng, ít chỉ số | Người chơi mới đọc được đòn và hiểu vì sao ngắt được | Nấm Lùn báo đòn bằng dáng, màu và dấu "!". Poise chỉ có ba mức: 0, có, cứng người |

**5. Phân tích:**

| Hiện tại | Tham khảo làm thế nào | Khoảng cách | Mức độ |
| --- | --- | --- | --- |
| Không có túi và trang bị | Lưới túi kèm ô nhân vật, so sánh khi chọn | Thiếu toàn bộ | Cao |
| Chỉ số nằm trong hằng số | Bảng chỉ số cập nhật khi đổi đồ | Người chơi không thấy đồ thay đổi gì | Cao |
| Không có bản đồ | Bản đồ khu có sương mù và điểm đánh dấu | Màn hiện tại ngắn nên chưa cấp thiết. Cần khi có làng và nhiều khu | Vừa |
| Kỹ năng không có cấp | Bảng kỹ năng có cấp và xem trước cấp sau | Thiếu tiến trình | Vừa |
| HUD không có lối vào menu | Nút hoặc phím mở menu, hiện nhắc trên HUD | Người chơi không biết có menu | Thấp |
| Chưa có màn tạm dừng | Mở menu thì dừng game | Mở túi giữa trận sẽ bị đánh | Vừa |

Vấn đề tiếp cận cần giữ: điều hướng hoàn toàn bằng bàn phím; ô đang chọn có viền dày và sáng, không chỉ đổi màu; chữ tối thiểu 13px trên khung 960×540; ô túi tối thiểu 44px để sau này chạm được.

**6. Đề xuất:** ba phương án giao diện ở mục 7.

**7. Checklist B7:**

- [x] B1–B5. Dừng ở B5 vì đây là phân tích
- [x] Đã tính điều hướng bàn phím, viền ô đang chọn, không chỉ dựa vào màu
- [ ] Reduced-motion: chưa thiết kế hoạt ảnh mở menu
- [ ] Màn hình hẹp / điện thoại: mới đặt kích thước tối thiểu, chưa có bản cảm ứng
- [x] Trạng thái rỗng: ô túi trống, ô trang bị trống hiện hình mờ của loại đồ, túi đầy có thông báo
- [ ] Chưa kiểm thử vì chưa có code

## 7. Phương án giao diện

### A. Một màn tạm dừng, 4 tab (khuyến nghị)

```
┌──────────────────────────────────────────────────────────────┐
│ [Nhân vật]  Túi   Kỹ năng   Bản đồ               Q ◀  ▶ E   │
├───────────────────────┬──────────────────────────────────────┤
│        [Nón]          │  ▢ ▢ ▢ ▢ ▢ ▢     Kiếm Tre (Vũ khí)   │
│  [Vũ khí] (NV) [Áo]    │  ▢ ▣ ▢ ▢ ▢ ▢     Sát thương 15       │
│        [Giày]         │  ▢ ▢ ▢ ▢ ▢ ▢       ▲ +5 so với đang  │
│ Sát thương 10 → 15 ▲  │  ▢ ▢ ▢ ▢ ▢ ▢       mặc               │
│ Máu 100  Giáp 0       │                  [Enter] Mặc [X] Vứt │
│ Tốc độ 245            │                                      │
└───────────────────────┴──────────────────────────────────────┘
```

- **Người chơi thấy:** Tab mở menu, game dừng. Tab Nhân vật gộp ô trang bị và lưới túi trên cùng một màn, nên chọn món là thấy ngay so sánh và bảng chỉ số đổi theo. Tab Túi xem toàn bộ, kể cả nguyên liệu và đồ tiêu hao. Tab Kỹ năng hiện 4 ô kèm cấp và nút nâng cấp. Tab Bản đồ hiện bản đồ khu.
- **Công sức:** lớn nhất trong ba phương án. Ước khoảng 3–4 ngày cho giao diện, chưa tính phần dữ liệu.
- **Rủi ro:** thấp. Đây là kiểu menu người chơi đã quen. Dừng game nên không có lỗi bị đánh khi đang mặc đồ.

### B. Cửa sổ nổi, game vẫn chạy

- **Người chơi thấy:** I mở túi, C mở nhân vật, M mở bản đồ, mỗi cái một cửa sổ nhỏ đè lên game. Game không dừng.
- **Công sức:** trung bình.
- **Rủi ro:** cao với bản chơi đơn. Đang mở túi vẫn bị đánh, phím điều khiển nhân vật và phím điều hướng menu tranh nhau, khó dùng trên màn điện thoại nhỏ.

### C. Tối giản cho bản chơi thử

- **Người chơi thấy:** không có lưới túi. Nhặt đồ tốt hơn thì hỏi "Mặc ngay? (Enter)". Bản đồ chỉ là thanh tiến độ trên HUD. Kỹ năng nâng tại NPC trong làng.
- **Công sức:** nhỏ, khoảng 1 ngày.
- **Rủi ro:** không mở rộng được khi số đồ tăng, cuối cùng vẫn phải làm A.

**Khuyến nghị: A**, làm theo thứ tự dưới đây. Mỗi bước đều chơi được trước khi sang bước sau.

| Bước | Nội dung | Kiểm thử |
| --- | --- | --- |
| 1 | Nới vực, `SPEED_CAP`, nhân thang số lên 10 lần | Nhảy trễ ở tốc độ tối đa vẫn rơi vực, các mục cũ vẫn đạt |
| 2 | `EnemyData`, `Enemy`, poise, ngắt đòn. Thêm Nấm Lùn, tách Bọ Vỏ Cây | Đánh khi Nấm Lùn chuẩn bị đòn thì nó hủy đòn và không đánh lại trong 2s |
| 3 | `ItemData`, `Inventory`, `Equipment`, `CharacterStats`, đồ rơi | Mặc đồ đổi đúng chỉ số. Túi đầy thì đồ vẫn nằm trên đất |
| 4 | Màn tạm dừng: tab Nhân vật và Túi | Làm được hết bằng bàn phím |
| 5 | Kinh nghiệm, cấp nhân vật, cấp kỹ năng, tab Kỹ năng | Nâng cấp đổi đúng mana, hồi chiêu và sát thương |
| 6 | `AreaData`, khám phá, tab Bản đồ | Đi tới đâu ô mở tới đó |
| 7 | Lưu tiến trình: túi, trang bị, cấp, bản đồ | Thoát rồi mở lại giữ nguyên |

## 8. Quyết định đã chốt

| Câu hỏi | Quyết định (2026-12-01) |
| --- | --- |
| Phương án giao diện | A: một màn tạm dừng có 4 tab |
| Mở menu có dừng game không | Có (mặc định theo đề xuất) |
| Nhân thang số lên 10 lần | Có (mặc định theo đề xuất) |
| Nguồn điểm nâng kỹ năng | Kinh nghiệm → cấp nhân vật → điểm kỹ năng. Chưa dùng nguyên liệu |
| Giới hạn tốc độ từ giày | +15%, vực nới lên 260px |
| Bản đồ thế giới | Để sau. Bản đầu chỉ có bản đồ khu |

Chủ dự án chọn phương án A. Các mục còn lại lấy theo đề xuất vì chưa có ý kiến khác, đổi được sau.

## 9. Kết quả triển khai

### File mới

| File | Vai trò |
| --- | --- |
| `items/item_data.gd`, `items/data/*.tres` | `ItemData` và 7 vật phẩm mẫu |
| `items/inventory.gd` | Túi 24 ô, xếp chồng, `add()` trả phần không vừa |
| `items/equipment.gd` | 4 ô trang bị, mặc từ túi (đổi chỗ với món cũ), tháo về túi |
| `items/pickup.gd` | Vật phẩm rơi trên đất |
| `player/character_stats.gd` | Chỉ số gốc + trang bị, xem trước khi đổi đồ, công thức giáp |
| `player/progression.gd` | Kinh nghiệm, cấp, điểm kỹ năng |
| `skills/skill_level.gd` | Số liệu từng cấp kỹ năng |
| `enemies/enemy_data.gd`, `enemies/enemy.gd` | Dữ liệu và bộ não chung của quái, poise, ngắt đòn |
| `enemies/mushroom.gd`, `enemies/data/*.tres` | Nấm Lùn, dữ liệu Nấm Lùn và Bọ Vỏ Cây |
| `world/area_map.gd` | Ô khám phá của bản đồ khu |
| `ui/palette.gd` | Màu dùng chung cho HUD và menu, vẽ icon vật phẩm tạm |
| `demo/game_menu.gd` | Màn tạm dừng 4 tab |

### Khác với đề xuất

- **Sát thương gốc 5, Kiếm Gỗ +5.** Nhân vật bắt đầu với Kiếm Gỗ nên vẫn là 10 sát thương, nhưng để rõ "sát thương đến từ vũ khí". Kiếm Tre +10, tổng 15.
- **Đồ rơi chắc chắn để demo đủ cả 4 ô trang bị:** Nấm Lùn 1 rơi Nón Vải, Nấm Lùn 2 rơi Giày Cỏ, Bọ Vỏ Cây nhiệm vụ rơi Mảnh Vỏ Cây và Kiếm Tre, Bọ canh cổng rơi Áo Vải. Mỗi con chỉ rơi món chắc chắn ở lần chết đầu. Bình Máu Nhỏ rơi ngẫu nhiên (35% với Nấm Lùn, 50% với Bọ Vỏ Cây).
- **Vật phẩm trên đất không mất khi người chơi chết.** Khi hồi sinh, quái sống lại, trừ Bọ Vỏ Cây nhiệm vụ đã bị hạ.
- **Nhặt Mảnh Vỏ Cây mở Lướt Gió ngay** như demo cũ. Chưa có NPC ở làng để trả nhiệm vụ.
- **Bắt đầu với 1 điểm kỹ năng** để thử nâng cấp ngay. Mỗi cấp nhân vật cần `30 × cấp` kinh nghiệm. Nấm Lùn cho 10, Bọ Vỏ Cây cho 25.
- **Nấm Lùn 1 đặt ở x 230**, bên trái bậc đá thấp. Dưới bậc đá chỉ còn 19px nên quái không đứng được ở đó.
- **Bản đồ chỉ vẽ dải từ y 250 trở xuống**, bỏ phần trời trống để địa hình to và dễ đọc hơn.
- **Thông báo ngắn (toast)** dưới thanh trên: nhặt đồ, túi đầy, lên cấp, mở khóa kỹ năng.
- **Chưa làm:** nút cảm ứng, bản đồ thế giới, Chim Rừng.

### Lưu tiến trình (bước 7)

| Mục | Cách làm |
| --- | --- |
| File | `user://save.json`, JSON có `version`. Bản web nằm trong bộ nhớ của trình duyệt theo địa chỉ trang |
| Khi nào lưu | Tự lưu cuối khung hình mỗi khi túi, trang bị, cấp, cấp kỹ năng, đồ trên đất hoặc ô bản đồ thay đổi, kể cả khi menu đang mở. Lưu thêm khi đóng cửa sổ |
| Nội dung | Túi (`id`, `count` từng ô), trang bị (`id` từng ô), cấp, kinh nghiệm, điểm, cấp từng kỹ năng, chuỗi ô đã khám phá, đồ trên đất, quái đã rơi đồ chắc chắn, Bọ Vỏ Cây nhiệm vụ đã hạ |
| Không lưu | Máu, mana, hồi chiêu, vị trí, quái thường (luôn sống lại như khi hồi sinh) |
| Khi tải | Đứng ở điểm hồi sinh nếu đã có Lướt Gió, không thì ở đầu màn. Hiện thông báo "Đã tải tiến trình đã lưu" |
| An toàn | Ghi ra file `.tmp` rồi đổi tên, ghi hỏng thì bản cũ còn nguyên và hiện "Không lưu được tiến trình" một lần. File hỏng, sai phiên bản hoặc mã lạ thì bỏ qua và ghi log |
| Chơi lại | R giữa màn tải lại bản lưu (giống về điểm hồi sinh). R ở màn hoàn thành xóa bản lưu và chơi từ đầu |

Khác [thiết kế kỹ thuật](technical-design.md): bản đó định lưu ít hơn và luôn tiếp tục ở làng. Demo chưa có làng và có kho đồ, nên lưu thêm đồ trên đất và quái đã hạ để không mất đồ khi thoát. Chưa có menu Chơi mới / Tiếp tục; khi có màn khởi động thì thay R bằng hai nút đó, Chơi mới hỏi xác nhận.

File mới: `save/save_game.gd` (đọc, ghi, xóa), `items/item_db.gd` (tìm vật phẩm theo `id`). Mỗi thành phần có cặp `to_save()` / `load_save()`: `Inventory`, `Equipment`, `Progression`, `SkillCaster`, `AreaMap`. `Enemy.retire()` cho quái nằm xuống mà không rơi đồ.

### Điều khiển trong menu

| Phím | Tác dụng |
| --- | --- |
| Tab | Mở menu (tab Nhân vật) hoặc đóng |
| M | Mở hoặc đóng tab Bản đồ |
| Q / E | Tab trước / sau |
| Mũi tên, WASD | Di chuyển ô chọn |
| Enter, J | Mặc, dùng, tháo, nâng cấp kỹ năng |
| X | Vứt (trang bị phải bấm hai lần, vật phẩm nhiệm vụ không vứt được) |
| Esc | Đóng |

### Kiểm thử

`tests/smoke.gd` chạy headless với Godot 4.7.2, **97/97 mục đạt**. Phần mới gồm:

- Nấm Lùn tiến lại và báo đòn. Đánh trúng lúc nó chuẩn bị thì nó hủy đòn và không ra đòn trong 90 frame sau đó. Nó đánh 8 máu.
- Nhặt đồ vào túi. Mặc Nón Vải: +10 máu tối đa, +5 giáp, máu hiện tại tăng theo. Tháo ra thì máu tối đa giảm và máu hiện tại bị cắt. Giày +8% tốc độ, giới hạn +15%. Bình máu hồi 30 và bị trừ khỏi túi.
- Công thức giáp: 100 giáp giảm một nửa, không giáp nhận đủ, tối thiểu 1.
- Bọ Vỏ Cây đang lao vẫn mất máu nhưng không bị ngắt. Kiếm Tre nâng sát thương lên 15, kỹ năng ăn theo.
- Nâng Phi Tiêu lên cấp 2 tốn 1 điểm, hồi chiêu đổi thành 1.1s. Cấp 3 cần cấp nhân vật 3. Hết điểm thì không nâng được. Phi Tiêu cấp 3 ném 2 phi tiêu.
- Tab mở menu và dừng game. Nhân vật không di chuyển khi menu mở. Q/E đổi tab. Dùng bình máu trong túi. Bản đồ đánh dấu ô đã đi và có cổng. M mở và đóng bản đồ.
- Túi đầy thì đồ nằm lại trên đất, không tháo đồ được. Có chỗ trống thì nhặt tiếp.
- Ở tốc độ tối đa, nhảy trễ 0, 3 và 5 frame sau khi rời mép đều rơi vực. Nhảy kèm lướt ở tốc độ gốc vẫn qua vực 260px.
- Bản lưu (bước 7): túi, trang bị, chỉ số, cấp, kinh nghiệm, điểm, cấp kỹ năng, ô bản đồ, Bọ Vỏ Cây nhiệm vụ đã hạ và đồ trên đất đều giữ nguyên sau khi tải lại màn. Tải lại thì đứng ở điểm hồi sinh, đầy máu. Mã vật phẩm lạ bị bỏ qua, số lượng bị cắt theo chồng tối đa, đồ sai ô bị từ chối. File hỏng thì bắt đầu ván mới. R sau màn hoàn thành xóa bản lưu.

Đã chụp từng tab và sửa ba chỗ: chữ mô tả túi bị cắt, bản đồ thừa phần trời, nhãn điểm kỹ năng trên HUD thiếu chữ "điểm".

### Checklist ui-flow (B6–B7)

- [x] Dùng màu chung trong `ui/palette.gd`, HUD cũ chuyển sang dùng chung
- [x] Điều hướng hoàn toàn bằng bàn phím. Ô đang chọn có viền dày và dấu góc, không chỉ đổi màu
- [x] So sánh chỉ số có dấu +/−, mũi tên ▲▼ và màu
- [x] Trạng thái rỗng: ô trống, ô trang bị trống ghi tên loại, túi đầy có thông báo
- [ ] Reduced-motion: menu không có hoạt ảnh chuyển, chưa cần
- [ ] Màn hình nhỏ và cảm ứng: ô túi 48–58px đủ chạm, nhưng chưa có nút cảm ứng mở menu và chưa thử trên điện thoại
