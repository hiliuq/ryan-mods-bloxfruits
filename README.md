# RYAN MODS — Blox Fruits Hub

Giao diện phong cách PHANTOM (tông đen `#070708`, accent trắng `#ededed`, logo `>_`, ảnh `preview.png`, liquid glass), thương hiệu RYAN MODS. Script Luau tự chứa, không cần key. Ảnh `preview.png` (ma trắng nền trong suốt) được tải từ repo này qua `game:HttpGet` + `getcustomasset`; nếu executor không hỗ trợ thì icon/menu dùng biểu tượng ma vector dự phòng (không còn ô đen).

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua?v=10"))()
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
- **Icon nổi (preview.png)**: khởi động chỉ hiện icon (dùng đúng `preview.png?v=10`, bỏ kiểm tra `IsLoaded` từng làm ảnh bị ẩn/thay bằng vector; chỉ fallback vector khi executor không có `getcustomasset`), kéo để di chuyển tự do, chạm để mở/ẩn menu. Ảnh icon/menu/header dùng đúng `preview.png` và giữ thẳng đứng.
- **Cuộn/vuốt v10**: tắt cuộn native/elastic để không kéo quá đà; cử chỉ kéo/vuốt được kiểm soát và kẹp chặt trong khoảng nội dung (không quán tính), vẫn dùng con lăn chuột, có nút mũi tên `^` / `v` để nhích từng đoạn; bị chặn khi có overlay/prompt/web hub. Kéo panel chỉ bằng chuột trên thanh tiêu đề.
- **Giao diện v10**: danh sách tab dọc bên trái theo thứ tự `1. FARM`, `2. NHIỆM VỤ`, ...; đã bỏ hoàn toàn ô/nút `UNLOAD` khỏi footer và 4 ô nổi Quick Bar (FARM/AIM/ESP/PANIC).
- Tắt: nút `X` (ẩn menu) hoặc `getgenv().RyanBF.stop()` (vẫn giữ hàm `stop()`).

## Cập nhật v10 — Sửa 7 lỗi/yêu cầu

1. **Gom quái & đánh thật**: nhân vật bị giữ tại điểm neo (không teleport tới từng quái, không dùng `Anchored`), mọi quái khớp bị kéo về đúng một điểm `anchor + look*4`, tự chọn điểm đứng gần mục tiêu nếu ngoài bán kính gom; trong lúc gom vẫn bắn remote M1 song song click/`VirtualUser` + Head expander + `Tool:Activate()` nên quái thực sự mất máu; khôi phục CFrame gốc của quái khi tắt/Panic/`stop()`.
2. **Sửa kéo quá đà khi vuốt/cuộn**: `ScrollingEnabled = false`, `ElasticBehavior.Never`, xử lý kéo/vuốt bằng `UserInputService` và kẹp theo `contentH`/`bodyH` (không quán tính, không văng), giữ con lăn chuột; thêm nút `^`/`v` nhích từng bước; chặn cuộn khi đang mở overlay/prompt/web hub.
3. **Bỏ Unload**: footer chỉ còn thanh trạng thái; vẫn giữ `stop()` và `getgenv().RyanBF.stop()`.
4. **Tab dọc**: bỏ lưới 4×2, thay bằng danh sách dọc 8 mục có số thứ tự ở cột trái, nội dung lệch sang phải.
5. **Bỏ Quick Bar**: xóa 4 ô nổi FARM/AIM/ESP/PANIC, phím F2 và toggle Quick Bar; giữ nút `PanicRestore` sau Panic Hide.
6. **Icon/menu khớp preview.png**: tải `preview.png?v=10` (fallback jsDelivr, kiểm tra chữ ký PNG), cache `ryan_mods_preview_v10.png`; dùng ảnh thật cho icon nổi, hero header và ảnh nền trang trí; bỏ `IsLoaded` gating và giữ ảnh thẳng đứng khớp preview.
7. **Dọn khu web và công cụ**: chỉ còn YouTube Hub (mở thẳng `youtube.com`) và Google Hub (thanh địa chỉ/tìm kiếm, GO, BACK/FWD/HOME/REFRESH/SWITCH, quick links, lịch sử); xóa TikTok, Reddit, Wiki/Trello, Calculator, Stopwatch, Countdown Timer, Base64/URL, Notepad và Open Custom URL.

**Giới hạn client-side/anti-cheat**: toàn bộ farm/combat/gom quái/hitbox/ESP/TP đều là thay đổi phía client; server Blox Fruits có thể từ chối, ghi đè vị trí/sát thương, kick hoặc anti-cheat phát hiện. Gom quái và remote M1 tốc độ cao dễ bị chú ý. **Giới hạn web**: Roblox không có webview thật trong game; Google Hub chỉ là overlay trình duyệt và mọi trang đều mở ngoài bằng `GuiService:OpenBrowserWindow` (nếu được hỗ trợ, có thể bị chặn hoặc không tồn tại) hoặc sao chép link bằng clipboard fallback. Không thể phát YouTube/xem Google ngay trong game.

## Cập nhật v9 (lịch sử — một số mục đã được thay đổi/xóa ở v10) — Ultra Combat, gom quái, YouTube/Google Hub & 50 tiện ích mới

- **Ultra Combat (Kill Aura + Ultra Fast Attack)**: thêm **Ultra Kill Aura (Auto Combat)**, **Ultra Fast Attack (200/s)** (nhịp remote M1 240 lần/giây kèm 3 lượt attack+hit mỗi nhịp, boost CombatFramework mạnh, fallback click), **Hitbox Super (Mega)** mở rộng Head/HumanoidRootPart/UpperTorso/LowerTorso/Torso (60/90/120/160) và tăng `hitboxMagnitude`/`increment`; **Auto Enable Combat** tự bật Kill Aura + Ultra Kill Aura + Ultra Fast Attack + Hitbox Super + Gather Mobs khi bật **Auto Farm Level** hoặc chọn **Kill Player**. Khi farm với ultra, nhân vật hạ sát mục tiêu (`+3` studs thay vì treo trên đầu `+23`), đánh liên tục bằng remote kèm click dự phòng nếu remote không gây sát thương; Kill Aura cũng tự đánh quanh nhân vật khi Farm/Boss/Scan Kill đang bật.
- **Gom quái nhiệm vụ (Gather Quest Mobs)** *(bản v9 cũ; v10 đã sửa lại thành gom về một điểm, nhân vật đứng yên và đánh thật)*: kéo toàn bộ quái còn sống đúng loại quest trong bán kính chọn (80–320) theo tốc độ chọn (60–300), giữ vị trí gốc và tự khôi phục khi tắt gom/Panic/`stop()`.
- **YouTube Hub & Google Hub (v10)**: khu web chỉ còn 2 mục. YouTube Hub mở thẳng `https://www.youtube.com/`. Google Hub là giao diện trình duyệt trong menu: thanh địa chỉ/tìm kiếm, GO, BACK/FWD/HOME/REFRESH/SWITCH, liên kết nhanh và lịch sử tìm kiếm. **Giới hạn nền tảng**: Roblox không nhúng webview/iframe hay phát YouTube/Google thật trong game; hub là overlay mô phỏng trình duyệt và mở URL qua `GuiService:OpenBrowserWindow` nếu client hỗ trợ, fallback sao chép link vào clipboard + thông báo trạng thái. Trên mobile/executor thiếu API, link mở ở trình duyệt ngoài (game có thể mất focus) hoặc chỉ copy được link.
- **31 chức năng tiện ích** (tab WORLD và SYS, tìm được bằng ô tìm kiếm chức năng): Web (YouTube Hub, Google Hub), HUD & hiển thị (6), Chia sẻ & sao chép (8), Công cụ & thông tin (7), Nhân vật & teleport (8). Đã **xóa hoàn toàn** khỏi script: TikTok, Reddit, Wiki/Trello, Calculator, Stopwatch, Countdown Timer, Base64/URL, Notepad, Open Custom URL và các mục Google Search/Images/Translate/Maps riêng lẻ (Google Hub đã bao gồm trình duyệt + liên kết nhanh).
- **Lưu ý trung thực v10**: Gather/Ultra Combat/Hitbox là thay đổi client-side; server có thể ghi đè vị trí/sát thương hoặc anti-cheat phát hiện (gom quái và gửi remote M1 dày đặc rất dễ bị chú ý); không có bypass anti-cheat server-side. v10 đã kiểm tra bằng `luac -p` và mock Roblox (31 hàng tiện ích, không còn Unload/Quick Bar/tính năng đã xóa, icon preview v10, tab dọc, cuộn kéo/vuốt không quá đà + nút mũi tên, gather một điểm + đứng yên + có click thật, Google Hub dạng trình duyệt + YouTube Hub mở youtube.com, 6 cấu hình màn hình/noasset), **chưa test trong Roblox thật**.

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
- **YouTube Hub / Google Hub không phải webview trong game**: Roblox chặn nhúng trang web/YouTube/webview; YouTube Hub chỉ mở thẳng `https://www.youtube.com/`, Google Hub là overlay trình duyệt (thanh địa chỉ/tìm kiếm, back/forward/home/refresh/switch, quick links, lịch sử) rồi mở URL bằng `GuiService:OpenBrowserWindow` (nếu được hỗ trợ) hoặc sao chép link vào clipboard (`setclipboard`). Một số executor/mobile không có `OpenBrowserWindow` hoặc `setclipboard`, hoặc chặn mở trình duyệt ngoài; không thể xem YouTube/Google thực sự bên trong game.
- Lưu profile/waypoint/runtime cần executor có `writefile`/`readfile`; nếu thiếu, dữ liệu chỉ giữ trong phiên hiện tại. File v8 (`ryan_mods_v8_profiles.json`, `ryan_mods_v8_state.json`, `ryan_mods_v8_waypoints.json`) được tái sử dụng; lịch sử web và thiết lập web nằm trong state. Ảnh icon/menu cần `game:HttpGet` + `getcustomasset` (fallback ma vector nếu thiếu). Notepad/Base64/URL/Calculator/Stopwatch/Timer/TikTok/Reddit/Wiki/Trello đã bị xóa ở v10.
- Với Matcha Hybrid nên tắt "Remote Quest Accept" (từng gây crash client dưới Matcha).
- Quest Submerged (lv 2600+) chỉ có toạ độ chỗ đánh quái, dùng remote accept cho vùng này.
