# Phân tích nhân vật, vũ khí và cơ chế đổi nhân vật / trang phục / vũ khí

Ngày: 2026-12-01. Nhánh: `feat/combat-items-skills`.

Tài liệu này ghi hiện trạng thiết kế và mã của Ninja cùng trang bị, rồi đề xuất cách làm ba cơ chế: đổi nhân vật, đổi trang phục và đổi vũ khí. Phần đồ họa theo [skill ninja-art-production](skills/ninja-art-production/SKILL.md).

## 1. Hiện trạng

### 1.1 Nhân vật

| Mặt | Hiện trạng | Nguồn |
| --- | --- | --- |
| Danh tính | Chỉ có Ninja. Tóc buộc, áo chàm, khăn đất nung, băng tay kem, kiếm gỗ bản rộng | `art/forest_actors.png` |
| Sprite | 8 ô trong atlas 1254×1254: `idle`, `run`, `jump`, `crouch`, `wind`, `slash`, `guard`, `dash`. Mỗi pose chỉ có **1 khung**. `fall`, `recover`, `hurt` dùng lại khung khác rồi xoay. Chạy chỉ lắc và nhún bằng mã | `art/actor_art.gd` `FRAMES` |
| Cách vẽ | `ActorArt.ninja()` vẽ bằng `_draw()` trên chính `Ninja`, cùng hàm dùng cho ô xem trước trong menu | `demo/ninja.gd:412`, `demo/game_menu.gd:355` |
| Chỉ số gốc | Hằng số trong `CharacterStats`: 5 công, 100 máu, 0 giáp, 245 tốc độ | `player/character_stats.gd` |
| Kỹ năng | 4 kỹ năng cố định trong hằng `Ninja.SKILLS` | `demo/ninja.gd:37` |
| Hình va chạm | Thân 24×38, ngồi 24×22, hurtbox 20×36. Đều là hằng | `demo/ninja.gd` |

Kết luận: "nhân vật" chưa phải dữ liệu. Danh tính, chỉ số gốc, kỹ năng và sprite đều nằm trong mã của `Ninja`, `CharacterStats` và `ActorArt`.

### 1.2 Vũ khí

| Mặt | Hiện trạng |
| --- | --- |
| Dữ liệu | `ItemData` với `slot = WEAPON`. Chỉ khác nhau ở `attack` và `color`. Kiếm Gỗ +5, Kiếm Tre +10 |
| Lối đánh | Mọi vũ khí đánh giống nhau. `ATTACK_TIME`, `ATTACK_ACTIVE_FROM/TO`, `ATTACK_SIZE`, `ATTACK_REACH`, knockback là hằng trong `Ninja` |
| Hình ảnh | Kiếm Gỗ **vẽ liền trong sprite thân**. Không cầm vũ khí: cắt vùng kiếm bằng đa giác (`Geometry2D.clip_polygons`). Kiếm Tre: vẽ lại đúng vùng kiếm gỗ rồi nhuộm màu xanh. Vệt chém là hình lưỡi liềm vẽ bằng mã, không theo vũ khí |
| Kỹ năng | Sát thương kỹ năng = `stats.attack × multiplier + flat`, nên ăn theo vũ khí. Hình dáng đòn không đổi |

Hệ quả:

- Vũ khí mới chỉ có thể là kiếm cùng dáng với Kiếm Gỗ, khác màu. Không thể làm côn, dao găm hay giáo vì không có vùng ảnh cho hình dáng khác.
- Đa giác cắt kiếm phủ cả phần sát tay, nên khi tháo vũ khí tay có thể mất mép hoặc còn dư vài pixel gỗ. Mỗi khi atlas đổi phải đo lại đa giác.
- Pose `run`, `crouch` và `dash` không có đa giác kiếm vì kiếm không lộ ra, nên vũ khí "biến mất" khi chạy. Người chơi khó nhận ra lúc chạy, nhưng chặn mọi vũ khí dài.

### 1.3 Trang phục

| Ô | Cách thể hiện hiện tại | Đánh giá |
| --- | --- | --- |
| Nón | Đa giác nón lá vẽ bằng mã, neo theo đỉnh vùng ảnh + pivot | Đọc được, nhưng vị trí đầu là ước lượng (`region.position.y + 38`), lệch khi pose cúi hoặc ngả |
| Áo | Một khóa áo 12×7 px màu của món đồ | Gần như không thấy. Áo chàm của sprite không đổi |
| Giày | Nhuộm xanh dải 17 px dưới cùng của sprite | Nhuộm cả nền đất, bóng và vạt quần nằm trong dải |

Trang phục hiện là dấu hiệu tạm. Không có lớp áo hay lớp thân riêng để thay.

### 1.4 Lưu game

- `Equipment.to_save()` lưu `{"<slot>": "<item id>"}`. Đọc lại bỏ qua ID lạ hoặc sai ô. Tốt, nên giữ.
- `SaveGame.VERSION = 1`. `read()` **bỏ cả file** khi khác phiên bản. Bất kỳ thay đổi cấu trúc nào ở đây cũng cần thêm bước chuyển đổi, nếu không người chơi mất tiến trình.

## 2. Gốc vấn đề

Cả ba cơ chế đều vướng cùng một chỗ: **sprite đang là một khối phẳng** gồm thân, áo và kiếm. Mọi phần "đổi" phải cắt hoặc vẽ đè lên khối đó. Muốn đổi thật thì cần:

1. Tách ảnh thành lớp có điểm neo theo từng khung.
2. Đưa "nhân vật" và "lối đánh của vũ khí" thành dữ liệu (`Resource`), giống cách `ItemData`, `SkillData`, `EnemyData` đã làm.

## 3. Đề xuất kiến trúc

### 3.1 Dữ liệu

```
CharacterData (Resource)            — mới, characters/data/*.tres
  id, display_name
  base_attack, base_health, base_armor, base_speed
  skills: Array[SkillData]          — thay hằng Ninja.SKILLS
  weapon_types: Array[WeaponType]   — loại vũ khí dùng được
  skin: ActorSkin                   — bộ ảnh mặc định
  palettes: Array[OutfitPalette]    — bảng màu trang phục có sẵn (tùy chọn)
  body_size, crouch_size, hurtbox_size

ActorSkin (Resource)                — mới, thay hằng FRAMES
  atlas: Texture2D
  frames: { pose: FrameData }

FrameData (Resource hoặc Dictionary)
  region: Rect2, pivot: Vector2     — như hiện nay
  grip: Vector2, grip_angle: float  — điểm nắm và góc vũ khí
  weapon_behind: bool               — vũ khí vẽ sau thân (chạy, lướt)
  head: Vector2, head_angle: float  — neo nón
  front_hand: Rect2                 — vùng tay trước, vẽ đè lên cán vũ khí

ItemData                            — mở rộng, giữ ID
  + weapon: WeaponProfile           — chỉ dùng khi slot = WEAPON
  + sprite: Texture2D / region      — ảnh món đồ trên người, cũng dùng làm icon
  + palette: OutfitPalette          — cho áo (đổi màu trang phục)

WeaponProfile (Resource)            — items/weapon_profile.gd, items/data/profiles/*.tres (đã làm)
  type: SWORD | STAFF | DAGGERS | ... 
  attack_time, active_from, active_to
  hitbox_size, hitbox_size_low, reach, knockback
  sweep_radius, sweep_arc, sweep_color   — vệt chém theo vũ khí
  grip_in_sprite: Vector2           — điểm nắm trên ảnh vũ khí
```

Ghi chú:

- `CharacterStats.compute()` nhận thêm `CharacterData` thay cho các hằng `BASE_*`. Công thức giữ nguyên.
- `Ninja._start_attack()` và `_update_hitboxes()` đọc `WeaponProfile` của vũ khí đang cầm, rơi về profile tay không khi ô trống. Kiếm Gỗ có profile đúng bằng hằng hiện tại, nên cảm giác đánh không đổi.
- `visual_pose()` đã dựa vào `ATTACK_ACTIVE_FROM/TO`. Đổi sang đọc từ profile để tư thế báo đòn, ra đòn và hồi khớp với vũ khí nhanh/chậm.

### 3.2 Vẽ nhân vật theo lớp

Thứ tự vẽ mỗi khung, mỗi lớp neo theo điểm của `FrameData`:

```
1. Vũ khí (nếu weapon_behind)       — xoay theo grip_angle, đặt tại grip
2. Thân (body)                       — ảnh nhân vật không cầm vũ khí
3. Lớp áo / bảng màu                 — shader đổi màu hoặc ảnh phủ
4. Nón                               — đặt tại head, xoay theo head_angle
5. Vũ khí (nếu không weapon_behind)
6. Tay trước (front_hand)            — vẽ lại từ atlas thân, che cán vũ khí
```

Lý do chọn cách này thay vì vẽ mỗi vũ khí trong mọi pose:

- Mỗi vũ khí chỉ cần **1 ảnh** quay sang phải, có điểm nắm. Pose quyết định vị trí và góc. Thêm vũ khí rẻ.
- Lớp "tay trước" giải quyết chỗ tay nắm cán mà không phải cắt đa giác.
- Lật trái/phải đã có sẵn qua `draw_set_transform` với `face`.

Giữ cách vẽ `_draw()` hiện tại, chỉ đổi `ActorArt.ninja()` thành `ActorArt.draw_actor(canvas, skin, pose, loadout, ...)` đọc dữ liệu. Ô xem trước trong menu dùng chung hàm nên tự cập nhật. Chuyển sang `Sprite2D` + `AnimationPlayer` chỉ đáng làm khi mỗi pose có nhiều khung; khi đó `FrameData` thành mảng khung kèm thời lượng.

### 3.3 Đổi trang phục

Hai mức, nên làm theo thứ tự:

| Mức | Cách làm | Chi phí ảnh | Khi nào dùng |
| --- | --- | --- | --- |
| A. Đổi màu | Shader đổi bảng màu: các màu áo chàm, khăn, băng tay của sprite thân được thay bằng bảng màu của món áo. Cần atlas thân dùng ít màu cố định cho mỗi vùng vải | Không thêm khung nào. Mỗi bảng màu là vài màu | Áo thường, biến thể màu, đồ hiếm |
| B. Ảnh phủ | Ảnh phủ riêng cho mỗi pose (giáp vai, áo choàng) neo theo pivot | 8 ảnh cho mỗi món | Áo có hình dáng khác hẳn |

Nón: 1 ảnh mỗi món, neo bằng `head` của từng khung. Giày: dùng bảng màu (vùng màu giày) thay cho nhuộm dải chân.

Có thể thêm **ô ngoại hình** (transmog) sau: món ở ô ngoại hình quyết định hình, món ở ô trang bị quyết định chỉ số. Lưu thêm một từ điển `appearance`. Không cần cho bản đầu.

### 3.4 Đổi vũ khí

- Đổi bằng menu như hiện nay (`Equipment.equip_from`). Mặc vũ khí đổi luôn `WeaponProfile`, vùng đánh, vệt chém và ảnh cầm tay.
- Không cho đổi khi đang ra đòn: `Equipment` đổi trong menu đã tạm dừng game, nên chỉ cần kiểm tra nếu sau này thêm phím đổi nhanh.
- Kiểm tra `CharacterData.weapon_types` khi mặc. Món không hợp hiện xám trong túi kèm lý do.

Đề xuất loại vũ khí cho bản tiếp theo, mỗi loại có cảm giác đánh riêng (chi tiết thông số, hoạt cảnh và cân bằng ở [design-weapons.md](design-weapons.md)):

| Loại | Ví dụ | Thời gian / vùng đánh so với kiếm | Điểm đọc hình |
| --- | --- | --- | --- |
| Kiếm (hiện có) | Kiếm Gỗ, Kiếm Tre | Chuẩn: 0.28s, 76×40, tầm 30 | Bản rộng hoặc mảnh có đốt |
| Côn | Côn Tre Dài | Chậm hơn ~30%, vùng dài ~1.4×, đẩy lùi mạnh | Cán dài thẳng, hai đầu bọc |
| Dao đôi | Dao Đá Suối | Nhanh hơn ~35%, vùng ngắn ~0.6×, sát thương thấp mỗi nhát | Hai lưỡi ngắn, mỗi tay một con |

Dao đôi cần thêm điểm nắm tay sau (`grip_back`). Nếu muốn giữ phạm vi nhỏ, làm Côn trước vì chỉ cần một điểm nắm.

Mốc vũ khí trong `ATTACK_*` hiện đang khớp với đòn của quái đã cân. Đổi profile là đổi gameplay, cần chạy lại smoke test và thử vực, Bọ Vỏ Cây, đỡ/phản đòn.

### 3.5 Đổi nhân vật

Ba hướng, chọn một:

| Hướng | Người chơi thấy | Mã cần đổi | Rủi ro |
| --- | --- | --- | --- |
| **1. Đổi tại đèn hồi sinh / làng (đề xuất)** | Đứng ở đèn, mở danh sách nhân vật, chọn người khác. Mỗi người có chỉ số gốc, kỹ năng và loại vũ khí riêng | `CharacterData`, `Ninja.apply_character()`, tab mới hoặc mục mới trong tab Nhân vật | Thấp. Không đổi giữa trận nên không cần cân bằng chuyển cảnh |
| 2. Đổi tức thì trong trận (tag) | Bấm phím, nhân vật khác xuất hiện, có hồi chiêu | Như hướng 1 + máu/mana riêng mỗi người, khung bất tử khi đổi, HUD hiện cả đội | Cao. Cân bằng lại mọi đòn, thêm phím, thêm UI |
| 3. Chỉ đổi ngoại hình | Một nhân vật, chọn bộ ảnh khác | Chỉ `ActorSkin` | Thấp nhất, nhưng không có lối chơi mới |

Với hướng 1, `Ninja` trở thành "người chơi" chung và nhận `CharacterData`:

```gdscript
func apply_character(data: CharacterData) -> void:
	character = data
	caster.set_skills(data.skills, roster_levels(data.id))
	_resize_body(data.body_size, data.crouch_size, data.hurtbox_size)
	_drop_incompatible_weapon()      # vũ khí sai loại về túi, hoặc dùng vũ khí riêng của nhân vật
	stats.recalc(equipment, data)
	queue_redraw()
```

Câu hỏi cần chủ dự án chốt:

1. **Trang bị dùng chung hay riêng từng nhân vật?** Đề xuất: túi chung, ô trang bị riêng. Đổi nhân vật thì mặc lại đúng bộ của người đó.
2. **Cấp và điểm kỹ năng chung hay riêng?** Đề xuất: cấp nhân vật chung (một thanh kinh nghiệm), cấp kỹ năng riêng vì mỗi người có bộ kỹ năng khác.
3. **Mở nhân vật mới bằng gì?** Ví dụ hoàn thành nhiệm vụ khu, hoặc gặp NPC ở làng.

### 3.6 Lưu game phiên bản 2

```json
{
  "version": 2,
  "character": "ninja",
  "unlocked_characters": ["ninja"],
  "roster": {
    "ninja": { "equipment": {"1": "wooden_sword"}, "skills": {...}, "palette": "indigo" }
  },
  "inventory": [...],
  "progression": {...}
}
```

Bắt buộc thêm hàm chuyển đổi `migrate_v1()` trong `SaveGame.read()`: gói `equipment` và kỹ năng cũ vào `roster.ninja`, đặt `character = "ninja"`. Không được để nhánh "khác phiên bản thì bỏ file" chạy với save v1. Cần thêm `CharacterDB` tra theo ID, cùng kiểu với `ItemDB`.

## 4. Sản xuất đồ họa

Theo skill: đối chiếu `art/forest_reference.png`, thử một pose trong viewport thật trước khi làm cả bộ.

| Việc | Khối lượng | Ghi chú |
| --- | --- | --- |
| Vẽ lại atlas Ninja **không cầm vũ khí** | 8 pose | Giữ tỉ lệ, baseline chân, pivot hiện tại. Tay vẫn ở tư thế nắm. Tách riêng "tay trước" mỗi pose có cầm vũ khí |
| Đo điểm nắm, góc vũ khí, neo đầu | 8 pose | Lấy từ đa giác kiếm hiện có làm điểm khởi đầu (trục đa giác ≈ góc kiếm) |
| Ảnh vũ khí rời | 1 ảnh mỗi món | Kiếm Gỗ: bản rộng, đầu tù, gỗ mật. Kiếm Tre: mảnh, đốt sáng, chuôi quấn. Icon vẽ từ cùng ảnh |
| Bảng màu áo | Vài màu mỗi bộ | Atlas thân cần vùng vải ít màu, không pha trộn khi xuống cỡ, để shader thay được |
| Nón rời | 1 ảnh mỗi món | Nón lá hiện vẽ bằng mã có thể giữ làm bản tạm |
| Nhân vật mới | 8 pose + tay trước | Cùng quy ước pose, pivot, điểm nắm để dùng chung vũ khí |

Khi tạo bằng công cụ ảnh: yêu cầu quay sang phải, thứ tự pose cố định, alpha thật, **không vẽ vũ khí**, mỗi ô chừa khoảng trống. Lưu prompt và nguồn dưới `art/`.

Rủi ro lớn nhất là atlas mới lệch dáng so với ảnh đã duyệt. Nên làm `idle` + `slash` trước, ghép với Kiếm Gỗ rời, chụp so với khung chém Nấm Lùn trong ảnh duyệt rồi mới làm tiếp.

## 5. Lộ trình đề xuất

| Bước | Nội dung | Kiểm tra |
| --- | --- | --- |
| 1 ✅ | `WeaponProfile`, Kiếm Gỗ/Tre dùng profile bằng hằng hiện tại. `Ninja` đọc profile | Smoke test qua; cảm giác đánh không đổi |
| 2 | `ActorSkin` + `FrameData` thay `FRAMES`, vẫn dùng atlas cũ và cách cắt kiếm cũ | Ảnh chụp trước/sau trùng nhau |
| 3 | Atlas thân không vũ khí + lớp tay trước + ảnh vũ khí rời, bỏ đa giác cắt | Có/không vũ khí, đổi hai kiếm, hai hướng, đỡ, chém, lướt |
| 4 | Bảng màu áo (shader), nón rời, giày theo bảng màu | Menu xem trước khớp trong game |
| 5 | Vũ khí loại mới (Côn) + profile riêng | Thử Bọ Vỏ Cây, vực, đỡ/phản đòn |
| 6 | `CharacterData`, `CharacterDB`, lưu game v2 + chuyển đổi v1 | Tải save v1 cũ không mất tiến trình |
| 7 | Nhân vật thứ hai + chỗ đổi tại đèn hồi sinh | Đổi qua lại, lưu, tải lại, chết rồi hồi sinh |

Bước 1 đã xong (2026-12-01): `items/weapon_profile.gd`, profile `sword` và `unarmed` (tạm bằng thông số kiếm), `Ninja.swing` chốt profile lúc bắt đầu đòn. Bước 2 không đổi gì người chơi thấy, có thể làm ngay. Bước 3 phụ thuộc atlas mới. Bước 6–7 chờ chủ dự án chốt các câu hỏi ở mục 3.5.
