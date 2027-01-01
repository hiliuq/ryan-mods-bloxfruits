# RYAN MODS — Blox Fruits Hub

Giao diện phong cách PHANTOM (tông đen `#070708`, accent trắng `#ededed`, logo `>_`, ảnh `preview.png`, liquid glass), thương hiệu RYAN MODS. Script Luau tự chứa, không cần key. Ảnh `preview.png` (ma trắng nền trong suốt) được tải từ repo này qua `game:HttpGet` + `getcustomasset`; nếu executor không hỗ trợ thì icon/menu dùng biểu tượng ma vector dự phòng (không còn ô đen).

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua?v=9"))()
```

File chính: `blox_fruits_ryan.lua`. Raw URL có thể bị cache vài phút sau mỗi lần push.

## Tính năng

- Auto Farm Level (3 sea, lv 1 → 2800+, gồm vùng Submerged), tự nhận quest và đánh quái.
- Remote quest accept (`CommF_:InvokeServer("StartQuest", ...)`) hoặc click hội thoại NPC.
- Remote M1 qua `Modules.Net` (`RE/RegisterAttack` / `RE/RegisterHit`), tự equip vũ khí melee, hoặc click/`VirtualUser` fallback.
- Auto Stats, Auto Haki (Buso), Auto Set Spawn, Auto Chests, Auto Grab Fruit, Anti AFK.
- **Đánh nhanh** (Fast Attack): nhịp remote M1 lên ~55 lần/giây, bỏ delay giữa attack/hit, boost CombatFramework mạnh hơn cho click fallback.
- **Quét quái sống**: quét toàn bộ `Workspace.Enemies`, chỉ nhận quái còn `Humanoid.Health > 0`, có `HumanoidRootPart` và toạ độ hợp lệ; bỏ qua quái chết/không có; tự chọn quái gần nhất theo quest hoặc quét & giết độc lập (350 studs).
- **Sửa vị trí quái**: dùng toạ độ sống của quái, lọc toạ độ rác (0/NaN/quá xa), khi chưa có quái thì đứng tại tâm `Workspace._WorldOrigin.EnemySpawns` thay vì toạ độ cứng cũ.
- **ESP**: Fruit, Player, NPC/Enemy, Chest (Highlight + tag tên/khoảng cách).
- **Teleport**: tới Player/NPC/Fruit gần nhất; mở ô **Teleport Target List** để chọn trong 8 mục tiêu gần nhất (đổi Player / NPC / Fruit, tự làm mới).
- **Aimbot + POV Aim**: khóa camera vào Player/NPC gần nhất và tự đánh khi trong tầm; bật **POV Aim** để nhìn góc nhìn thứ nhất từ đầu nhân vật vào mục tiêu, ẩn thân để không che camera.
- **Kill Aura**: tự đánh mọi quái sống trong bán kính 60 studs.
- **Tiện ích**: Fullbright, No Fog, Low Graphics (FPS), Infinite Jump, No Clip, Hide Other Players, chọn Walk Speed (120/220/320/480/650).
- **Icon nổi (preview.png)**: khởi động chỉ hiện icon, kéo để di chuyển tự do, chạm để mở/ẩn menu; menu cuộn dọc bằng **vuốt lên/xuống** (cảm ứng) hoặc con lăn chuột, có thanh cuộn riêng. Vuốt có ngưỡng phân biệt tap/kéo để không vô tình bật/tắt hàng khi đang cuộn; kéo panel chỉ bằng chuột trên thanh tiêu đề.
- Tắt: nút `X` (ẩn menu), `UNLOAD` hoặc `getgenv().RyanBF.stop()`.

## Cập nhật v9 — Ultra Combat, gom quái, YouTube/Google Hub & 50 tiện ích mới

- **Ultra Combat (Kill Aura + Ultra Fast Attack)**: thêm **Ultra Kill Aura (Auto Combat)**, **Ultra Fast Attack (200/s)** (nhịp remote M1 240 lần/giây kèm 3 lượt attack+hit mỗi nhịp, boost CombatFramework mạnh, fallback click), **Hitbox Super (Mega)** mở rộng Head/HumanoidRootPart/UpperTorso/LowerTorso/Torso (60/90/120/160) và tăng `hitboxMagnitude`/`increment`; **Auto Enable Combat** tự bật Kill Aura + Ultra Kill Aura + Ultra Fast Attack + Hitbox Super + Gather Mobs khi bật **Auto Farm Level** hoặc chọn **Kill Player**. Khi farm với ultra, nhân vật hạ sát mục tiêu (`+3` studs thay vì treo trên đầu `+23`), đánh liên tục bằng remote kèm click dự phòng nếu remote không gây sát thương; Kill Aura cũng tự đánh quanh nhân vật khi Farm/Boss/Scan Kill đang bật.
- **Gom quái nhiệm vụ (Gather Quest Mobs)**: kéo toàn bộ quái còn sống đúng loại quest trong bán kính chọn (80–320) về vòng tròn quanh nhân vật theo tốc độ chọn (60–300), giữ vị trí gốc và **tự khôi phục** khi tắt gom, Panic hoặc Unload; HUD trạng thái hiển thị số quái đang gom.
- **YouTube Hub & Google Hub**: overlay riêng trong menu với ô tìm kiếm, nút chuyển YouTube/Google, liên kết nhanh (Trending, Music, Movies, Live, Gaming, Tutorials, Home / Google, Images, Maps, Translate, News, Shopping, Reddit) và lịch sử tìm kiếm gần đây (tối đa 12, lưu trong runtime state). **Giới hạn nền tảng**: Roblox không cho nhúng iframe/webview hay phát YouTube/Google ngay trong game; hub mở link qua `GuiService:OpenBrowserWindow` nếu executor/client hỗ trợ, nếu không sẽ sao chép link vào clipboard và báo trạng thái. Trên nhiều thiết bị/mobile link mở ở trình duyệt ngoài (game có thể tạm dừng/mất focus), không phải cửa sổ xem phim trong game.
- **50 chức năng tiện ích mới** (hiện trong tab WORLD và SYS, tìm được bằng ô tìm kiếm chức năng):
  - **Web & tìm kiếm (12)**: YouTube Hub, Google Hub, TikTok Search, TikTok Trending, Google Search, Google Images, Google Translate, Google Maps, Reddit Search, Blox Fruits Wiki, Blox Fruits Trello, Open Custom URL.
  - **Chia sẻ & sao chép (8)**: Copy Loader, Copy Script Info, Copy Server Job ID, Copy Player List, Copy Coordinates, Copy Status, Copy Quest Info, Copy Waypoints.
  - **HUD & hiển thị (6)**: Info HUD nổi (FPS, ping, toạ độ, thời gian phiên, stopwatch, hẹn giờ), Camera FOV (70/85/100/120), Reset Camera, Hide Accessories, Mute Game Sounds, Minimal UI.
  - **Công cụ & thông tin (16)**: Start/Restart Stopwatch, Stopwatch Time (overlay + nút reset), Countdown Timer (báo âm thanh), Calculator (biểu thức + - * / % ^ và ngoặc), Random Picker, About Script, Server Info (Place ID, Job ID, players, ping, uptime, FPS, profile), Password Generator, Text Counter, Base64 Encode/Decode, URL Encode, UPPERCASE/lowercase Text, Save/Load Notepad (`ryan_mods_v9_note.txt`).
  - **Nhân vật & teleport (8)**: Freeze Character (neo HRP, tự bỏ neo khi tắt), Auto Clicker (~20 click/giây), Respawn Character, Teleport to Spawn, Teleport Quest Giver, Teleport Farm Spot, Teleport Nearest Boss, Teleport Nearest Chest.
- **Lưu ý trung thực v9**: Ultra Kill Aura/Ultra Fast Attack/Hitbox Super/Gather Mobs là thay đổi client-side; server có thể ghi đè vị trí/sát thương hoặc anti-cheat phát hiện (gửi remote M1 dày đặc và gom quái rất dễ bị chú ý). `GuiService:OpenBrowserWindow` có thể bị chặn/không tồn tại; copy link cần `setclipboard`. Notepad cần `writefile`/`readfile` để lưu bền, nếu thiếu chỉ giữ trong phiên. v9 đã kiểm tra bằng `luac -p` và mock Roblox (hồi quy toàn bộ v7/v8, 50 hàng tiện ích, auto-enable combat, Hitbox Super, gom quái + khôi phục, hub YouTube/Google + lịch sử, công cụ/overlay/HUD, 5 kích thước màn hình và `noasset`), **chưa test trong Roblox thật**.

## Cập nhật v8 — Trợ thủ farm/PVP thông minh, ESP nâng cao, waypoint, hồ sơ & giao diện đa ngôn ngữ

- **Farm bền bỉ**: **Auto Unstuck / Anti Void** tự kéo nhân vật khỏi tường kẹt hoặc rơi vực về điểm an toàn gần nhất (ngưỡng tương đối, không phá vùng Submerged); **Smart Quest** tự chọn quest ít quái/gần/hiệu quả nhất trong biển hiện tại; **Multi-Target Farm** ưu tiên cụm quái đông trong bán kính chọn trước (40/60/80/120/160) và đánh kèm mục tiêu phụ; **Boss Timer** đếm ngược hồi sinh boss (mặc định 120 giây, đổi được) sau khi hạ boss; **Thống kê Farm** hiện số quái đã hạ, quest hoàn thành, thời gian chạy và có nút đặt lại.
- **Chiến đấu / PVP**: **Aim Prediction** với hệ số dự đoán, **FOV Circle** (bật/tắt, đổi kích thước 24–600), **Aim Smoothing**, **Max Angle** giới hạn góc khóa mục tiêu; **Auto Dodge** né đòn khi địch sắp đánh; **Auto Ken** (Observation); **Combo Sequencer** với preset có sẵn, độ trễ giữa skill và ô nhập chuỗi phím tùy chỉnh (`Z,X,V,...`); **Target Filter** bỏ qua đồng đội / vùng an toàn và ưu tiên mục tiêu (gần nhất / HP thấp / boss); danh sách trắng/đen tên mục tiêu.
- **ESP nâng cao**: Highlight + billboard cho Player/NPC/Boss/Chest/Fruit, thanh HP, trạng thái (sống/chết/HP thấp), khoảng cách, **Tracer** nối từ tâm màn hình tới mục tiêu, màu riêng cho player/NPC/boss/chest; **Fruit Alert** báo tên trái mới xuất hiện kèm lịch sử và âm thanh; **Auto Chest / Auto Fruit thông minh** ưu tiên theo khoảng cách và giá trị.
- **Dịch chuyển & tiện ích**: **Waypoint System** lưu danh sách tọa độ theo tên (lưu ra file JSON), teleport tới waypoint hoặc xóa; **Click TP** chạm vào thế giới để dịch chuyển tới điểm raycast; **Capability Diagnostics** kiểm tra nhanh executor (writefile/readfile, HTTP, mouse, keypress, getcustomasset…); **Low FX** tự giảm hiệu ứng khi FPS thấp.
- **Giao diện & điều khiển**: chuyển ngôn ngữ **Tiếng Việt / English** ngay trong menu; **Config Profiles** lưu/đọc cấu hình theo tên (file JSON); lưu trạng thái runtime và waypoint giữa các lần chạy; **Quick Bar** nút nổi nhanh bật/tắt các chức năng thường dùng khi ẩn menu; **Panic Hide** (RightShift hoặc nút Panic) tắt ngay mọi hành động, ẩn menu/icon và hiện nút khôi phục; **Tìm kiếm chức năng** theo tên; phím tắt **RightCtrl** bật/tắt menu, **RightShift** panic, **F2** bật/tắt Quick Bar; bảng **Hotkeys** và **Diagnostics**.
- **Lưu ý trung thực**: các file lưu cần executor hỗ trợ `writefile`/`readfile`; nếu không, cấu hình chỉ tồn tại trong phiên. Các chức năng client (Anti Void/Unstuck, Aim Prediction, Auto Dodge, Auto Ken, Combo Sequencer, Click TP, ESP/Tracer, Fruit Alert, Anti Stun/Fling, No Cooldown, Instant TP, Anti Kick, Super Attack/Hitbox) có thể bị server ghi đè hoặc anti-cheat phát hiện; không có gì đảm bảo bypass anti-cheat server-side. v8 đã kiểm tra bằng `luac -p` và mock Roblox (layout 5 kích thước màn hình, có/không `getcustomasset`, farm hồi quy v7 + Smart Quest/Multi-Target, ngôn ngữ, tìm kiếm, waypoint, thống kê, profile, ESP/FOV, Anti Void, Click TP, Quick Bar/Panic, Fruit Alert), **chưa test trong Roblox thật**.

## Cập nhật v7 — Sửa farm, căn giữa menu, icon sáng và vuốt mượt

- **Sửa Auto Farm không chạy**: tracker tiếng Việt dạng `Đánh bại 6 Khỉ (0/6)` trước đây không khớp `trackerMatchesMob` nên script tưởng chưa có quest và lặp `StartQuest` liên tục, đứng yên. Nay nhận diện mục tiêu đa ngôn ngữ (`Defeat` / `Đánh bại` / dòng tiến độ `x/y`), có bảng tên quái Việt–Anh cho các quái đầu game, fallback quét quái sống gần điểm farm khi tên model bị đổi, chống kẹt tiến độ (tự hủy/nhận lại nếu đánh 2 quái mà tiến độ không tăng), và **tự chuyển sang click attack + Head expander** nếu Remote M1 không gây sát thương.
- **Menu luôn ở giữa & vừa mọi màn hình**: bỏ toạ độ cố định góc trái; panel tính theo `ScreenGui.AbsoluteSize` (fallback `Camera.ViewportSize`), căn giữa bằng `Anchor 0.5/0.5`, tự co chiều rộng/cao và chế độ compact cho màn hình thấp; thanh tab, footer, nút UNLOAD và hộp danh sách đều nằm gọn trong panel.
- **Icon nổi không còn nền đen**: `preview.png` được thay bằng ma trắng nền trong suốt, tải qua URL có `?v=7` và tên file cache mới `ryan_mods_preview_v7.png`; khi ảnh chưa tải/không có `getcustomasset` sẽ hiện ma vector trắng thay vì ô đen, khi ảnh tải xong (`IsLoaded`) mới chuyển sang ảnh.
- **Vuốt xuống mượt**: bật lại cuộn cảm ứng gốc của `ScrollingFrame` (`ScrollingEnabled = true`, thanh cuộn ẩn, tự nhiên như menu Roblox) thay cho xử lý touch thủ công dễ bị game nuốt sự kiện; con lăn chuột vẫn hoạt động, đổi tab reset về đầu trang, thanh cuộn riêng bám theo `CanvasPosition`.
- Lưu ý trung thực: vẫn chỉ kiểm tra bằng `luac -p` và mock Roblox (layout nhiều kích thước màn hình, icon có/không `getcustomasset`, farm với tracker tiếng Việt + remote M1, nhận quest khi chưa có tracker); chưa test trong Roblox thật.

## Cập nhật v6 — Phe Pirate/Marine, siêu đánh nhanh, tab cố định & 15 chức năng mới

- **Phân biệt phe Pirate / Marine**: tự nhận phe từ `LocalPlayer.Team` / `TeamColor` / attribute, hoặc chọn thủ công `AUTO / PIRATE / MARINE`; có fallback theo vị trí đảo. Level 1–9 phe Pirate nhận `BanditQuest1` tại Bandit Quest Giver và farm Bandit, phe Marine nhận `MarineQuest` tại Marine Starter — không còn tele nhầm sang phe đối diện.
- **Super Attack (Ultra Fast)**: nhịp remote M1 tăng lên ~130 lần/giây (2 lượt attack+hit mỗi nhịp), boost CombatFramework mạnh hơn, ưu tiên Kill Aura trước aimbot/farm.
- **Hitbox Expander**: mở rộng Head + HumanoidRootPart của quái đang sống (mặc định 35, chọn 20/35/50/80), tăng bán kính quét và số hit phụ; tự khôi phục kích thước gốc khi tắt.
- **15 chức năng mới**: Super Attack, Hitbox Expander (+ cỡ hitbox), Auto PvE Skills, Auto Equip Melee, Anti Stun/Ragdoll, Anti Fling, No Cooldown (Boost), Auto Dash, High Jump (+ Jump Power 50/100/150/250/400), Instant Teleport, Anti Kick, Auto Rejoin on Death, Faction Mode, Teleport Island, Server Hop (server ít người).
- **Giao diện tab cố định**: thanh 8 tab FARM / QUEST / PVP / ESP / TP / CHAR / WORLD / SYS nằm cố định dưới tiêu đề; chỉ vùng nội dung của tab hiện tại cuộn (vuốt hoặc con lăn chuột), chuyển tab mượt và reset vị trí cuộn; thêm tab Island vào ô Teleport.
- **Ảnh preview.png**: thay toàn bộ emoji/ảnh ma 👻 (nền panel, header, icon nổi) bằng `preview.png`; icon nổi vẫn kéo được và chạm để mở/ẩn menu.
- Lưu ý trung thực: các chức năng phía client (Anti Stun/Fling, No Cooldown, Instant TP, Anti Kick, Super Attack/Hitbox) có thể bị server ghi đè hoặc anti-cheat phát hiện; chưa test trong Roblox thật.

## Cập nhật v5 — Sửa vuốt/cuộn & gom danh sách

- **Chống chạm nhầm khi vuốt**: phân biệt tap và kéo bằng ngưỡng di chuyển 10px; khi đang vuốt sẽ tạm khóa click các hàng (toggle/action) để không vô tình bật/tắt hoặc teleport.
- **Không kéo panel khi chạm**: kéo di chuyển menu chỉ áp dụng với chuột trên thanh tiêu đề; vuốt cảm ứng chỉ cuộn vùng nội dung.
- **Ô danh sách dùng chung**: danh sách teleport và kill player được gom vào một hộp nổi chỉ hiện khi nhấn **Teleport Target List** hoặc **Kill Player (Select Target)**, có nút đổi loại, làm mới và đóng; không còn 8 hàng luôn hiển thị trong menu nên khó chạm nhầm.
- **Danh sách teleport**: chọn Player / NPC / Fruit / Island, 8 mục tiêu gần nhất, tự làm mới mỗi 0,7 giây khi hộp đang mở.
- **Danh sách kill player**: 8 player gần nhất kèm HP và khoảng cách, tự làm mới mỗi 0,7 giây; chạm để bám mục tiêu và auto đánh.

## Cập nhật v4 — PVP, Thế giới & Stealth

- **Menu chia mục**: FARM, REQUEST, PVP, ESP, TELEPORT, CHARACTER, WORLD, SYSTEM.
- **PVP / AIM KILL**: mở ô **Kill Player (Select Target)** để chọn player trong danh sách 8 dòng (kèm HP, khoảng cách, tự làm mới) rồi **Kill Player**: teleport bám mục tiêu, auto đánh nhanh liên tục (~55 M1/s), tự đổi profile, có nút STOP riêng; thêm Auto Combo, Auto Ken, Low HP Escape, Anti Knockback, Bounty Hunter.
- **Walk Speed**: bật/tắt riêng, chọn mức 120/220/320/480/650.
- **Fly**: bay theo WASD/Space/Shift hoặc nút Fly Up / Fly Down cho mobile, có tốc độ cấu hình.
- **Invisibility**: ẩn toàn bộ parts nhân vật (LocalTransparencyModifier + Transparency), tự khôi phục khi tắt.
- **Time Stop**: đóng băng HRP/Humanoid của player/enemy khác trên client kèm hiệu ứng màu; **Time Rewind**: quay lại vị trí ~5 giây trước.
- **Boss Farm / Auto Collect / Rejoin Server** và các tiện ích Fullbright, No Fog, Low Graphics, Infinite Jump, No Clip, Hide Players.
- **Stealth / Anti-Scan**: ẩn GUI vào `gethui`/`protect_gui`/`syn.protect_gui`, đổi tên ngẫu nhiên, bọc callback bằng `newcclosure`, tắt log khi bật stealth, tự bảo vệ lại GUI định kỳ.
- Lưu ý trung thực: Time Stop/Invisibility là thay đổi phía client, server có thể ghi đè; không có cơ chế nào đảm bảo 100% bypass anti-cheat server-side.

## Build lại file chính

```bash
cat source/head.lua source/data.lua source/body.lua > blox_fruits_ryan.lua
```

`source/data.lua` được sinh bởi `source/gen_data.py` từ bảng quest/level/vị trí.

## Giới hạn

- Chưa test trong Roblox thật; mọi thứ mới chỉ kiểm tra bằng `luac -p` và mock Roblox. Tên remote, cấu trúc tracker và tên quái có thể đổi theo bản cập nhật game.
- Chức năng phía client (Anti Stun/Fling, No Cooldown, Instant TP, Anti Kick, Super Attack/Hitbox, Hitbox Super, Ultra Kill Aura, Ultra Fast Attack, Gather Quest Mobs, Aim Prediction, Auto Dodge, Auto Ken, Click TP, ESP/Tracer, Fruit Alert, Anti Void/Unstuck) có thể bị server ghi đè hoặc anti-cheat phát hiện; script không đảm bảo bypass anti-cheat server-side.
- **YouTube Hub / Google Hub không phải webview trong game**: Roblox chặn nhúng trang web/YouTube; hub chỉ tìm kiếm và mở link ngoài qua `GuiService:OpenBrowserWindow` (nếu được hỗ trợ) hoặc sao chép link vào clipboard. Một số executor/mobile không có `OpenBrowserWindow` hoặc `setclipboard`.
- Lưu profile/waypoint/runtime/notepad cần executor có `writefile`/`readfile`; nếu thiếu, dữ liệu chỉ giữ trong phiên hiện tại. File v8 (`ryan_mods_v8_profiles.json`, `ryan_mods_v8_state.json`, `ryan_mods_v8_waypoints.json`) được tái sử dụng; ghi chú v9 dùng `ryan_mods_v9_note.txt`, lịch sử web nằm trong state.
- Với Matcha Hybrid nên tắt "Remote Quest Accept" (từng gây crash client dưới Matcha).
- Quest Submerged (lv 2600+) chỉ có toạ độ chỗ đánh quái, dùng remote accept cho vùng này.
