# Lộ trình: vũ khí, cảm giác đánh, nhân vật và trang phục

Loại: kế hoạch (plan). Cập nhật: 2026-12-01. Cập nhật file này mỗi khi một bước xong hoặc đổi thứ tự.

Thiết kế: [weapons](../design/weapons.md), [combat-feel](../design/combat-feel.md), [characters-equipment](../design/characters-equipment.md). Quyết định: [ADR](../adr/README.md).

Ký hiệu: ✅ xong · 🔶 đang làm · ⏸ chờ quyết định · ⬜ chưa làm.

## W. Vũ khí

Kế hoạch chi tiết W3–W7 (số liệu từng nhát, mã cần sửa, kiểm thử, rủi ro): [w3-w7-weapon-types.md](w3-w7-weapon-types.md).

| Bước | Nội dung | Phụ thuộc | Kiểm tra | Trạng thái |
| --- | --- | --- | --- | --- |
| W0 | `WeaponProfile`, Kiếm Gỗ/Tre dùng profile bằng hằng cũ (ADR-0002) | — | Smoke test; cảm giác đánh không đổi | ✅ `d192c8e` |
| W1 | `skill_scale` (ADR-0005), hitstop + rung màn (ADR-0006), vệt theo hình, giữ phím chém | W0 | `test_game_feel` | ✅ `25d9834` |
| W2 | Côn: profile + Côn Tre/Côn Lim + rơi đồ, hình tạm từ `art/weapon_art.gd` | W1, ADR-0008, duyệt mô hình v2 | `test_staff`, `check_balance`; ảnh chụp trong bản chạy | ✅ `6f9dae4` |
| W3.0 | Nền chung: trường mới `ComboStep`, cờ `Hitbox`, loại vũ khí, nơi lấy đồ tạm | W2 | Game mới có 4 vũ khí Thường trên đất | ✅ `b829fca` |
| W3 | Song đao: chuỗi 4 nhát, cầm hai tay | W3.0 | Chuỗi 4 nhát; nhát 4 đẩy lùi | ✅ Bộ đòn; hình hai thanh chờ duyệt |
| W4 | Lớp thân, tay trước và vũ khí rời; pose theo từng `ComboStep` | ADR-0003; atlas thân mới thuộc C2 | Ảnh chụp các vũ khí ở hai hướng | ⏸ Bản mẫu tách lớp đang chờ duyệt; atlas vẽ mới thuộc C2 |
| W5 | Thương + pose `thrust` (tạm dùng khung `slash`) | W3.0 | Trúng quái trên đường đâm; trượt quái trên cao | ✅ |
| W6 | Liềm: nhát 2 kéo quái về cách 28 px | W3.0 | Nấm cách 60 px bị kéo về 28 ± 4 px | ✅ |
| W7 | Đại đao: `breaks_armor`, `lock_move`, ánh lóe báo đòn | W3.0 | Ngắt được Bọ đang húc | ✅ Bộ đòn; ánh lóe chờ duyệt |
| W8 | Phẩm chất + hiệu ứng đặc biệt (ADR-0011): `WeaponEffect`, trạng thái trên quái, màu vệt theo món | W1, ADR-0011 và bộ đòn W3, W5, W6, W7 | Bảng kiểm trong weapon-quality.md | 🔶 Nền trạng thái, Kiếm Kim Trúc và Lôi Côn đã vào game |

## F. Cảm giác đánh

| Bước | Nội dung | Phụ thuộc | Kiểm tra | Trạng thái |
| --- | --- | --- | --- | --- |
| F1 | Hiệu ứng trúng đòn: tia, hạt theo vật liệu, số sát thương (ADR-0010) | W1 | Hạt không vượt 96; tắt được; không che dấu báo đòn | ✅ phương án B |
| F2 | Chuỗi đòn `ComboStep` (ADR-0009), kiếm 3 bước | W1 | Thứ tự bước, về bước 1, đòn kết ×1.3 | ✅ phương án A |
| F3 | Mục cài đặt: rung, khựng, hạt, số sát thương, kiểu máu | F1 | Bàn phím, cảm ứng và tải lại cài đặt | ✅ `6c4f006` |
| F4 | Âm thanh trúng đòn theo vật liệu | F1 | — | ⬜ |
| F5 | Đòn trên không | F2 | Chém khi nhảy và khi rơi, hai hướng | ⬜ |

## C. Nhân vật và trang phục

| Bước | Nội dung | Phụ thuộc | Kiểm tra | Trạng thái |
| --- | --- | --- | --- | --- |
| C1 | `ActorSkin` + `FrameData` thay hằng `FRAMES`, vẫn atlas cũ | — | Ảnh chụp trước/sau trùng nhau | ⬜ |
| C2 | Atlas thân không vũ khí + tay trước + vũ khí rời (ADR-0003) | C1 | Có/không vũ khí, đổi hai kiếm, hai hướng, đỡ, chém, lướt | ⏸ |
| C3 | Bảng màu áo (shader), nón rời, giày theo bảng màu | C2 | Menu xem trước khớp trong game | ⬜ |
| C4 | Lưu game có chuyển đổi phiên bản (ADR-0007) | — | Save v1 cũ tải không mất tiến trình | ⬜ |
| C5 | `CharacterData`, `CharacterDB` (ADR-0004) | C4 | — | ⏸ |
| C6 | Nhân vật thứ hai + chỗ đổi ở đèn hồi sinh | C2, C5 | Đổi, lưu, tải lại, chết rồi hồi sinh | ⏸ |

## Quyết định đang chờ

| ADR | Câu hỏi |
| --- | --- |
| [0008](../adr/0008-weapon-roster-wave-1.md) | Liềm một hay hai? Nguồn vũ khí? Giới hạn theo nhân vật? |
| [0004](../adr/0004-character-switch-at-checkpoint.md) | Trang bị, cấp chung hay riêng? Mở nhân vật bằng gì? |

## Nhật ký

- 2026-12-01: W0 xong (`d192c8e`). W1 xong: `skill_scale`, hitstop theo đối tượng, rung khi hạ quái, `art/slash_fx.gd`, `attack_buffer`. Tách tài liệu thành product / design / adr / plans / reviews / research.
- 2026-12-01: F1 (hiệu ứng trúng đòn, phương án B) và F2 (chuỗi đòn, phương án A) xong. Chụp kiểm trong bản chạy, chỉnh cỡ hạt/tia và vị trí số.
- 2026-12-01: Mô hình vũ khí bản 1 (`art/concepts/weapons_v1.png`, `art/weapon_art.gd`), chờ duyệt trước F3/W2.
- 2026-12-01: W2 xong: `staff.tres` (2 nhát), Côn Tre (Nấm thứ hai rơi) và Côn Lim (Bọ gác cổng rơi), vũ khí không phải kiếm vẽ bằng ảnh rời tại điểm nắm (`ActorArt.GRIPS`), icon túi dùng chính ảnh đó. Smoke test kiểm luật cân bằng cho từng profile.
- 2026-12-01: Mô hình bản 2 theo góp ý: Song đao, Thương, Đại đao, Liềm, bỏ Quạt sắt; 18 món theo 3 phẩm chất (`art/concepts/weapons_v2.png`). Thêm thiết kế phẩm chất và hiệu ứng (weapon-quality.md, ADR-0011).

- 2026-12-01: W8 đã tích hợp phẩm chất, màu vệt, trạng thái trên quái và hai món Hiếm dùng profile Kiếm/Côn. Bọ gác cổng rơi cả hai món, kể cả với save đã nhận phần thưởng cũ.
- 2026-12-01: F3 thêm tab Cài đặt và lưu lựa chọn riêng với tiến trình.
- 2026-12-01: W3.0 thêm bốn vũ khí Thường với đòn đầu theo bảng thiết kế để thử trong game mới. Chuỗi đòn hoàn chỉnh, món Tốt và nguồn đồ Tốt thuộc W3, W5, W6, W7.

- 2026-12-01: W3, W5, W6 và W7 có bộ đòn hoàn chỉnh, món Tốt và loot tạm. Bản mẫu W4, tư thế Thương và ánh lóe Đại đao chờ duyệt trước khi ghép vào game. Xem [rà soát W3–W7](../reviews/w3-w7/README.md).
