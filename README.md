# RYAN MODS — Blox Fruits Hub

Giao diện phong cách PHANTOM (tông đen `#070708`, accent trắng `#ededed`, logo `>_`, ma 👻, liquid glass), thương hiệu RYAN MODS. Script Luau tự chứa, không cần key, không HTTP ngoài.

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua"))()
```

File chính: `blox_fruits_ryan.lua`. Raw URL có thể bị cache vài phút sau mỗi lần push.

## Tính năng

- Auto Farm Level (3 sea, lv 1 → 2800+, gồm vùng Submerged), tự nhận quest và đánh quái.
- Remote quest accept (`CommF_:InvokeServer("StartQuest", ...)`) hoặc click hội thoại NPC.
- Remote M1 qua `Modules.Net` (`RE/RegisterAttack` / `RE/RegisterHit`), tự equip vũ khí melee, hoặc click/`VirtualUser` fallback.
- Auto Stats, Auto Haki (Buso), Auto Set Spawn, Auto Chests, Auto Grab Fruit, Anti AFK.
- **Đánh nhanh** (Fast Attack): tăng nhịp remote M1 lên ~42 lần/giây và boost CombatFramework cho click fallback.
- **ESP**: Fruit, Player, NPC/Enemy, Chest (Highlight + tag tên/khoảng cách).
- **Teleport**: tới Player gần nhất, NPC gần nhất, Fruit gần nhất.
- **Aimbot**: khóa camera vào Player/NPC gần nhất và tự đánh khi trong tầm.
- **Icon ma 👻 nổi**: khởi động chỉ hiện icon, kéo để di chuyển tự do, chạm để mở/ẩn menu; menu có cuộn dọc (vuốt hoặc con lăn chuột).
- Tắt: nút `X` (ẩn menu), `UNLOAD` hoặc `getgenv().RyanBF.stop()`.

## Build lại file chính

```bash
cat source/head.lua source/data.lua source/body.lua > blox_fruits_ryan.lua
```

`source/data.lua` được sinh bởi `source/gen_data.py` từ bảng quest/level/vị trí.

## Giới hạn

- Chưa test trong Roblox thật; tên remote, cấu trúc tracker và tên quái có thể đổi theo bản cập nhật game.
- Với Matcha Hybrid nên tắt "Remote Quest Accept" (từng gây crash client dưới Matcha).
- Quest Submerged (lv 2600+) chỉ có toạ độ chỗ đánh quái, dùng remote accept cho vùng này.
