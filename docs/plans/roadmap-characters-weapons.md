# Lộ trình: vũ khí, cảm giác đánh, nhân vật và trang phục

Loại: kế hoạch (plan). Cập nhật: 2026-12-01. Cập nhật file này mỗi khi một bước xong hoặc đổi thứ tự.

Thiết kế: [weapons](../design/weapons.md), [combat-feel](../design/combat-feel.md), [characters-equipment](../design/characters-equipment.md). Quyết định: [ADR](../adr/README.md).

Ký hiệu: ✅ xong · 🔶 đang làm · ⏸ chờ quyết định · ⬜ chưa làm.

## W. Vũ khí

| Bước | Nội dung | Phụ thuộc | Kiểm tra | Trạng thái |
| --- | --- | --- | --- | --- |
| W0 | `WeaponProfile`, Kiếm Gỗ/Tre dùng profile bằng hằng cũ (ADR-0002) | — | Smoke test; cảm giác đánh không đổi | ✅ `d192c8e` |
| W1 | `skill_scale` (ADR-0005), hitstop + rung màn (ADR-0006), vệt theo hình, giữ phím chém | W0 | `test_game_feel` | ✅ |
| W2 | Côn Tre: profile + món + rơi đồ, vẽ tạm bằng mã | W1, ADR-0008 | Hạ Nấm không bị chạm; đánh hụt Bọ thì bị húc | ⏸ |
| W3 | Song đoản + pose `thrust` | F2, ADR-0008 | Chuỗi bỏ khi bấm muộn; nhát 3 đẩy lùi | ⏸ |
| W4 | Atlas tách vũ khí + `swing_keys` (= C3) | Atlas mới, ADR-0003 | Ảnh chụp từng vũ khí, hai hướng | ⏸ |
| W5 | Đại đao: `breaks_armor`, `lock_move` | W1 | Ngắt được Bọ đang húc | ⬜ |
| W6 | Quạt sắt: thông số phản đòn theo profile | W1 | Phản đòn trong 0.28s; đòn sau phản đòn ×2 | ⬜ |

## F. Cảm giác đánh

| Bước | Nội dung | Phụ thuộc | Kiểm tra | Trạng thái |
| --- | --- | --- | --- | --- |
| F1 | Hiệu ứng trúng đòn: tia, hạt theo vật liệu, số sát thương (ADR-0010) | W1 | Hạt không vượt 96; tắt được; không che dấu báo đòn | ⏸ chọn phương án A/B/C |
| F2 | Chuỗi đòn `ComboStep` (ADR-0009), kiếm 3 bước | W1 | Thứ tự bước, về bước 1, nấm không bị khóa chết | ⏸ chọn phương án A/B/C |
| F3 | Mục cài đặt: rung, khựng, hạt, số sát thương, kiểu máu | F1 | Bàn phím + cảm ứng | ⬜ |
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
| [0008](../adr/0008-weapon-roster-wave-1.md) | Côn + Song đoản, hay Thương? Nguồn vũ khí? Giới hạn theo nhân vật? |
| [0009](../adr/0009-combo-chains.md) | Chuỗi cho mọi vũ khí, chỉ dao, hay chỉ khi trúng? |
| [0010](../adr/0010-hit-feedback-material-particles.md) | Hiệu ứng A / B / C? |
| [0004](../adr/0004-character-switch-at-checkpoint.md) | Trang bị, cấp chung hay riêng? Mở nhân vật bằng gì? |

## Nhật ký

- 2026-12-01: W0 xong (`d192c8e`). W1 xong: `skill_scale`, hitstop theo đối tượng, rung khi hạ quái, `art/slash_fx.gd`, `attack_buffer`. Tách tài liệu thành product / design / adr / plans / reviews / research.
