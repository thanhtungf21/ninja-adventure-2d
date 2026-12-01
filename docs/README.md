# Tài liệu dự án

Tài liệu chia theo **loại**, để biết sửa ở đâu khi mở rộng.

| Thư mục | Chứa gì | Khi nào sửa |
| --- | --- | --- |
| [product/](product/) | Thiết kế gameplay, tiêu chí nghiệm thu: game *là gì* | Khi đổi phạm vi hoặc trải nghiệm mục tiêu |
| [design/](design/) | Thiết kế hệ thống: phân tích, dữ liệu, thông số, cách làm | Khi thiết kế thay đổi; ghi ngày cập nhật ở đầu file |
| [adr/](adr/) | Bản ghi quyết định: mỗi file một quyết định, không sửa sau khi chấp nhận | Khi có quyết định mới hoặc đổi quyết định cũ (viết ADR mới) |
| [plans/](plans/) | Lộ trình, bước, trạng thái, quyết định đang chờ | Mỗi khi xong một bước |
| [reviews/](reviews/) | Rà soát một phần đã làm, kết quả kiểm thử | Sau mỗi đợt rà soát |
| [research/](research/) | Nghiên cứu, tham chiếu bên ngoài | Khi có nguồn mới |
| [skills/](skills/) | Skill cho agent về đồ họa và thiết kế bản đồ | Khi quy trình đổi |

## Mục lục

**Sản phẩm**
- [Thiết kế gameplay](product/game-design.md)
- [Tiêu chí nghiệm thu](product/acceptance.md)

**Thiết kế**
- [Thiết kế kỹ thuật](design/technical-design.md)
- [Kho đồ, trang bị, bản đồ, kỹ năng, quái](design/inventory-skills-enemies.md)
- [Nhân vật, trang phục, đổi trang bị](design/characters-equipment.md)
- [Vũ khí: loại, thông số, hoạt cảnh, cân bằng](design/weapons.md)
- [Phẩm chất vũ khí và hiệu ứng đặc biệt](design/weapon-quality.md)
- [Cảm giác đánh: chuỗi đòn, hitstop, hiệu ứng trúng đòn](design/combat-feel.md)

**Quyết định** — [danh sách ADR](adr/README.md)

**Kế hoạch**
- [Kế hoạch triển khai chung (M1–M4)](plans/implementation-plan.md)
- [Lộ trình vũ khí, cảm giác đánh, nhân vật](plans/roadmap-characters-weapons.md)
- [Kế hoạch chi tiết W3–W7: Song đao, Thương, Liềm, Đại đao](plans/w3-w7-weapon-types.md)

**Rà soát** — [Chiến đấu và kỹ năng](reviews/review-combat.md)

**Nghiên cứu** — [Định hướng đồ họa](research/art-direction-research.md)

**Skill** — [Đồ họa Ninja Adventure 2D](skills/ninja-art-production/SKILL.md) · [Thiết kế bản đồ Ninja Adventure 2D](skills/ninja-map-design/SKILL.md)

## Quy ước

- Tiếng Việt, câu ngắn, bảng cho số liệu. Tên trong mã giữ nguyên tiếng Anh, đặt trong `backtick`.
- Thiết kế ghi *vì sao* và *thông số*; kế hoạch ghi *khi nào* và *trạng thái*; ADR ghi *chọn gì*. Không lặp nội dung giữa ba loại, dẫn liên kết thay vì chép.
- Đổi tên hoặc chuyển file thì sửa mọi liên kết tới nó (README gốc, AGENTS.md, skill).
