# RYAN MODS — Blox Fruits Hub

Giao diện phong cách PHANTOM (tông đen `#070708`, accent trắng `#ededed`, logo `>_`, ảnh `preview.png`, liquid glass), thương hiệu RYAN MODS. Script Luau tự chứa, không cần key. Từ v12.8 icon nổi và hero header ưu tiên `preview.png` trong workspace (nếu có), rồi ngay `rbxassetid://125256012917795` công khai, sau đó mới tới cache base64/tải repo, `rbxthumb` và ma trắng vector vẽ cục bộ nên không còn ô đen; có thể ghi đè bằng `getgenv().RYAN_PREVIEW_ID`. Từ v12.5 mọi thay đổi cấu hình được tự lưu và khôi phục khi vào game; từ v12.6 Farm LV đánh hoàn toàn bằng code, không spam click màn hình. Từ v12.8 có **Fruit Rain** (mưa đủ loại trái, mặc định fake, tùy chọn Real) và **Fake Blox Fruit** (fake trái đang dùng/kho, multi-select, permanent, Apply/Eat/Store/Load/Drop/Clear).

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua?v=12.8"))()
```

File chính: `blox_fruits_ryan.lua`. Raw URL có thể bị cache vài phút sau mỗi lần push.

## Tính năng

- Auto Farm Level (3 sea, lv 1 → 2800+, gồm vùng Submerged), tự nhận quest và đánh quái.
- Remote quest accept (`CommF_:InvokeServer("StartQuest", ...)`) hoặc click hội thoại NPC.
- Remote M1 qua `Modules.Net` (`RE/RegisterAttack` / `RE/RegisterHit`), tự equip vũ khí melee; nếu tắt Remote M1 hoặc remote không gây sát thương thì fallback đánh bằng code qua `CombatFramework`/`Tool:Activate()`, không click màn hình.
- Auto Stats, Auto Haki (Buso), Auto Set Spawn, Auto Chests, Auto Grab Fruit, Anti AFK.
- **Tự lưu cấu hình (v12.5)**: mọi thay đổi toggle/cycle/action tự lưu ngay và khôi phục khi khởi động lại, kể cả khi tắt `Auto Execute / Save Config`.
- **Đánh nhanh** (Fast Attack): nhịp remote M1 lên ~55 lần/giây, bỏ delay giữa attack/hit, boost CombatFramework mạnh hơn cho fallback đánh bằng code.
- **Quét quái sống**: quét toàn bộ `Workspace.Enemies`, chỉ nhận quái còn `Humanoid.Health > 0`, có `HumanoidRootPart` và toạ độ hợp lệ; bỏ qua quái chết/không có; tự chọn quái gần nhất theo quest hoặc quét & giết độc lập (350 studs).
- **Sửa vị trí quái**: dùng toạ độ sống của quái, lọc toạ độ rác (0/NaN/quá xa), khi chưa có quái thì đứng tại tâm `Workspace._WorldOrigin.EnemySpawns` thay vì toạ độ cứng cũ.
- **ESP**: Fruit, Player, NPC/Enemy, Chest (Highlight + tag tên/khoảng cách).
- **Teleport**: tới Player/NPC/Fruit gần nhất; mở ô **Teleport Target List** để chọn trong 8 mục tiêu gần nhất (đổi Player / NPC / Fruit, tự làm mới).
- **Aimbot + POV Aim**: khóa camera vào Player/NPC gần nhất và tự đánh khi trong tầm; bật **POV Aim** để nhìn góc nhìn thứ nhất từ đầu nhân vật vào mục tiêu, ẩn thân để không che camera.
- **Kill Aura**: tự đánh mọi quái sống trong bán kính 60 studs.
- **Tiện ích**: Fullbright, No Fog, Low Graphics (FPS), Infinite Jump, No Clip, Hide Other Players, chọn Walk Speed (120/220/320/480/650).
- **Icon nổi / logo**: dùng ảnh `preview.png` đã upload công khai lên Roblox với asset ID `125256012917795`, không cần upload hay nhập ID khi chạy. Thứ tự ưu tiên v12.8: `getgenv().RYAN_PREVIEW_ID` → `preview.png` trong workspace (qua `getcustomasset`) → ngay `rbxassetid://125256012917795` → cache base64/tải repo (chỉ khi asset công khai bị tắt) → `rbxthumb` sau 6 giây → ma trắng vector vẽ bằng Frame nên không bao giờ ra ô đen. Muốn đổi ảnh khác thì đặt `getgenv().RYAN_PREVIEW_ID = "rbxassetid://<IMAGE_ASSET_ID>"` trước khi chạy loader. Kéo icon để di chuyển tự do, chạm để mở/ẩn menu. Icon/header/ma trang trí giữ thẳng đứng.
- **Fruit Rain (v12.8)**: bật trong tab FARM, chọn `MIX` (đủ loại) hoặc một trái cụ thể từ 44 trái (gồm Dragon East/West, Leopard, Venom, Gas, Tiger, Yeti, Kitsune, Spirit, Phoenix, T-Rex...); chế độ mặc định **Fake**, có tùy chọn **Real**. Trái rơi 3 quả/lượt quanh nhân vật, có vật lý rơi/đáp, nhãn tên, giữ ~45–90 giây, tối đa 40 quả. Actions: Ăn trái đã rơi, Nhặt vào túi đồ, Cất trái đã rơi. Fake mất khi rejoin/cleanup; Real chỉ báo thành công khi mua được trái thật từ stock và xác minh có tool thật mới, không xác minh được thì fallback fake.
- **Fake Blox Fruit (v12.8)**: chọn 1 trái hoặc nhiều trái (prompt dấu phẩy, có alias Kilo/Chop/Door/Soul/Revive/Falcon/Barrier/Rumble...), target **Equipped** hoặc **Stored**, toggle **Permanent**. Actions: **Apply**, **Eat Selected**, **Store Selected**, **Load Stored**, **Drop Selected**, **Clear Fake Data**. Ăn/Apply fake sẽ thay trái đang dùng bằng fake tool, mở full mastery 400 + energy 100000, và với trái charged (Dragon/East/West, Venom, Gas, Tiger, Yeti, Kitsune, Spirit, Phoenix...) bật đầy rage/nộ + thanh Rage UI. Dữ liệu fake chỉ trong phiên; Clear/Panic/stop/rejoin sẽ dọn và khôi phục `DevilFruit` cũ, không xóa trái thật.
- **Cuộn/vuốt v10**: tắt cuộn native/elastic để không kéo quá đà; cử chỉ kéo/vuốt được kiểm soát và kẹp chặt trong khoảng nội dung (không quán tính), vẫn dùng con lăn chuột, có nút mũi tên `^` / `v` để nhích từng đoạn; bị chặn khi có overlay/prompt/web hub. Kéo panel chỉ bằng chuột trên thanh tiêu đề.
- **Giao diện v10**: danh sách tab dọc bên trái theo thứ tự `1. FARM`, `2. NHIỆM VỤ`, ...; đã bỏ hoàn toàn ô/nút `UNLOAD` khỏi footer và 4 ô nổi Quick Bar (FARM/AIM/ESP/PANIC).
- Tắt: nút `X` (ẩn menu) hoặc `getgenv().RyanBF.stop()` (vẫn giữ hàm `stop()`).

## Cập nhật v12.8 — Fruit Rain & Fake Blox Fruit, ảnh preview công khai 125256012917795

### 1) Ảnh `preview.png` trên Roblox & loader mới
- Asset ảnh `125256012917795` đã được đặt **công khai**; loader v12.8 dùng ngay `rbxassetid://125256012917795` cho icon nổi và hero header thay vì chờ tải base64/HTTP như trước.
- Thứ tự ưu tiên đầy đủ: `getgenv().RYAN_PREVIEW_ID` → `preview.png` trong workspace qua `getcustomasset` → `rbxassetid://125256012917795` → cache base64/`ryan_mods_preview_v12_8.png`/tải repo (chỉ khi tắt asset công khai) → `rbxthumb://type=Asset&id=125256012917795&w=420&h=420` sau 6 giây → ma trắng vector. Ảnh chỉ hiện khi `IsLoaded`; lỗi tải vẫn giữ ma vector, không ô đen.
- Loader mới: `loadstring(game:HttpGet("https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua?v=12.8"))()`.

### 2) Fruit Rain (Mưa trái Blox Fruit)
- Engine `S.v12Fruit` với catalog **44 trái** đầy đủ common → mythical, gồm **Dragon (East)**, **Dragon (West)**, **Dragon**, **Leopard**, **Venom**, **Gas**, **Tiger**, **Yeti**, **Kitsune**, **Spirit**, **Phoenix**, **T-Rex**, **Mammoth**, **Dough**, **Shadow**, **Control**... và alias tên cũ (`Kilo→Rocket`, `Chop→Blade`, `Door→Portal`, `Soul→Spirit`, `Revive→Ghost`, `Falcon→Eagle`, `Barrier→Creation`, `Rumble→Lightning`).
- Chọn **MIX (All Fruits)** theo trọng số rarity hoặc chọn một trái cụ thể; chế độ mặc định **Fake**, có tùy chọn **Real**.
- Mưa 3 trái mỗi lượt (~0,55 giây), rơi có vật lý và đáp gần mặt đất, nhãn tên, giữ ~90 giây, tối đa 40 trái; tự dọn khi tắt mưa nhưng giữ lại trái fake đã thả riêng.
- Hành động trên trái đã rơi: **Eat Fallen Fruit** (ăn), **Pick Up Fallen Fruit** (nhặt vào Backpack), **Store Fallen Fruit** (cất). Trái fake mất khi rejoin/cleanup; trái thật tồn tại qua server.
- **Real mode** chỉ mua từ stock Blox Fruit Dealer (thường hoặc Mirage), kiểm tra giá/Beli, ưu tiên `PurchaseRawFruit` rồi fallback `PurchaseFruit`/`BuyFruit`, và chỉ xác nhận khi thấy tool trái thật mới xuất hiện; không xác minh được thì báo lỗi và fallback ra trái fake, không giả vờ thành công. Trái thật rơi có thể nhặt vào Backpack, ăn qua `EatRemote("Eat")` hoặc cất qua `StoreFruit`.
- Tool fake có `Tool` + `Handle`, `EatRemote`, `DropRemote`, `LeftClickRemote`, `Level`/`Mastery` 400, attribute `OriginalName`, `Fruit`, `IsPhysical`, `FakeFruit`, `RyanFakeFruit`, `Permanent`/`IsPermanent`/`HasPermanent`, `Charged`. Khi mưa bật, script tự trang bị tool phù hợp, `Activate()` và xoay vòng phím chiêu `Z, X, C, V, F`.

### 3) Fake Blox Fruit
- Chọn một trái qua cycle hoặc **Select Multiple (comma)** để chọn nhiều trái (chuẩn hóa alias, bỏ trùng, báo tên không hợp lệ).
- Target **Equipped** hoặc **Stored**; toggle **Permanent Mode**. **Apply**/**Eat Selected** thay trái đang dùng/đã ăn bằng fake tool; với multi-select, trái đầu thành active, các trái còn lại được cất vào kho fake. Target Stored đưa toàn bộ lựa chọn vào kho fake. **Store Selected** cất trái fake đang có hoặc (khi target Stored và có trái thật cùng loại) gọi `StoreFruit` cho trái thật; **Load Stored** lấy từ kho fake trước, nếu không có mới thử `LoadFruit` từ kho thật; **Drop Selected** thả trái fake thành vật phẩm rơi; **Clear Fake Data** xóa toàn bộ fake, khôi phục `DevilFruit` cũ và không đụng trái thật.
- Ăn/Apply fake mở full mastery 400 cho fruit tools, energy 100000, và với trái charged bật rage/nộ đầy (`Rage=100`, `RageBar=1`, `RageFull=true`, `Fury=100`) cùng thanh Rage UI. Tool fake được theo dõi trong registry phiên, tự dọn khi boot lại/Panic/stop/Clear.
- Các trường `fruitRain*`/`fakeFruit*` được thêm vào `profileFields` và tự lưu/khôi phục; dữ liệu tool/kho/drop fake thì chỉ tồn tại trong phiên.

### 4) Kiểm tra v12.8 (trung thực)
- `luac -p` PASS cho `head.lua`, `data.lua`, `body.lua` và `blox_fruits_ryan.lua` đã build.
- Mock Roblox PASS qua 9 cấu hình: `955x430`, `1280x720`, `800x600`, `640x360`, `1024x768`, `1080x1920`, `430x932`, `955x430 noasset`, `955x430 workspace`; harness reload/persistence PASS thêm ở `955x430` và `955x430 noasset`.
- Test v12.8 bao phủ: catalog 44 trái + alias + MIX đa dạng; fake tool attrs; fakeEat mastery/energy/rage thanh UI; multi prompt + alias + làm sạch; target Stored; Apply/Eat/Store/Load/Drop/Clear; fake rain 3 trái/lượt, cap 40, vật lý rơi/đáp, tắt mưa chỉ dọn nguồn rain và giữ fakeDrop; fake drop ăn/nhặt/cất; Real mode mua stock thường/Mirage, out-of-stock, thiếu Beli, không xác minh được, reject và fallback fake, nhặt/ăn/cất trái thật; Panic/cleanup chỉ xóa fake và khôi phục `DevilFruit`, không phá trái thật; preview workspace ưu tiên `getcustomasset`, mặc định dùng `rbxassetid://125256012917795`, `noasset` vẫn dùng asset công khai rồi `rbxthumb` sau 6 giây và không tải HTTP `preview.png`.
- **Chưa test trong Roblox/Blox Fruits thật.** Remote server (`GetFruits`, `PurchaseRawFruit`, `StoreFruit`, `LoadFruit`, `EatRemote`), quyền hiển thị ảnh công khai với tài khoản khác, cơ chế fake client-side và anti-cheat vẫn phụ thuộc game/executor thực tế; không có gì đảm bảo server chấp nhận fake fruit hoặc thao tác mua/cất thật.

## Cập nhật v12.6 — Bỏ spam click ở Farm LV, đánh bằng code; tự lưu cấu hình & dọn System (gồm v12.4 → v12.6; thứ tự ưu tiên ảnh được cập nhật ở v12.8)

### 1) Farm LV không còn spam click màn hình (v12.6)
- Đã xóa hoàn toàn `clickAttack()` và mọi lệnh `mouse1click` / `VirtualUser:ClickButton1` dùng để đánh; Farm LV không còn bơm click chuột trái vào màn hình.
- Thay bằng đường đánh bằng code: ưu tiên `remoteSwing()` bắn trực tiếp `Modules.Net` `RE/RegisterAttack` + `RE/RegisterHit` (nhịp cao, 3 repeat khi bật Ultra Fast), fallback `localCodeSwing()` gọi controller attack của `CombatFramework` + `Tool:Activate()` khi tắt Remote M1 hoặc remote không gây sát thương.
- Farm LV, gom quái, Kill Aura, Aimbot, Kill Player, Silent Aim, V11/V12 training/mastery/aimbot/trial và defend relic đều dùng đường code, không click.
- Đổi **Auto Clicker** thành **Auto Attack (Code)** / **Tự đánh (Code)**; vẫn dùng key `autoClicker` để tương thích cấu hình cũ.
- Thao tác chuột còn lại chỉ là click chọn hội thoại NPC (fallback nhận nhiệm vụ) và chuột phải Anti-AFK (`ClickButton2`), không liên quan cơ chế đánh.

### 2) Tự lưu & khôi phục cấu hình (v12.5)
- Mọi toggle/cycle/action đổi giá trị đều gọi `saveRuntime()` ngay; khi khởi động lại script luôn đọc `rt.config` kể cả khi `autoSaveConfig` đang tắt.
- Bổ sung lưu các trường còn thiếu: `webhookUrl`, `fruitWhitelist`, `fruitBlacklist`, `teleMode`, `teleSeaTarget`, cùng FPS/icon size, camera FOV, speed/jump, combo, faction, hitbox size, stat index và lựa chọn teleport.
- Cần executor có `writefile`/`readfile`; nếu thiếu thì cấu hình chỉ tồn tại trong phiên.

### 3) Ảnh preview nhúng sẵn, FPS/icon size & dọn System (v12.4)
- Nhúng `preview.png` dạng base64 vào script, ghi cache `ryan_mods_preview_v12_6.png`; thứ tự ưu tiên: `getgenv().RYAN_PREVIEW_ID` → `preview.png` trong workspace → cache/embedded → tải từ repo → `rbxassetid://125256012917795` → ma trắng vector. (Từ v12.8, cache đổi thành `ryan_mods_preview_v12_8.png` và `rbxassetid://125256012917795` được ưu tiên ngay sau workspace preview, trước cache/tải repo.)
- Thêm **FPS Counter** (bật/tắt), **FPS Text Size** (10–32) và **Menu Icon Size** (38–88); FPS và icon nổi cập nhật ngay khi đổi, lưu vào cấu hình.
- Dọn tab SYSTEM: bỏ web hub (YouTube/Google Hub) và các ô copy/text/tiện ích rườm rà, còn 21 ô gọn (9 hiển thị, 2 copy, 2 công cụ, 8 nhân vật/teleport); bỏ White Screen, Account Logger, Kick Low FPS khỏi feature/state.

### 4) Kiểm tra v12.6 (trung thực)
- `luac -p` PASS cho `head.lua`, `data.lua`, `body.lua` và `blox_fruits_ryan.lua`.
- Mock Roblox PASS qua 7 cấu hình: `955x430`, `955x430 noasset`, `1280x720`, `800x600`, `640x360`, `1024x768`, `1080x1920`.
- Test Farm LV xác nhận `mouseClicks` không tăng, có gửi `RE/RegisterAttack` + `RE/RegisterHit`, quái chết và tracker cập nhật; test fallback khi tắt Remote M1 cũng không click và dùng `CombatFramework`; test Auto Attack (Code) không click; test khởi động lại khôi phục đúng state đã lưu dù `autoSaveConfig = false`.
- **Chưa test trong Roblox/Blox Fruits thật**; hành vi server (remote, sát thương, cooldown, anti-cheat) vẫn phụ thuộc game thực tế.

## Cập nhật v12.3 — Nhúng sẵn Image Asset ID của preview.png

1. **Không cần người dùng upload hay nhập ID nữa**: `preview.png` đã được upload lên Roblox dưới dạng **Image** (`AssetTypeId = 1`, ID `125256012917795`, thumbnail trạng thái `Completed`). Script nhúng thẳng `rbxassetid://125256012917795` làm mặc định cho icon nổi và hero header, giống cách các script khác nhúng asset ID sẵn.
2. **Vẫn ghi đè được**: đặt `getgenv().RYAN_PREVIEW_ID = "rbxassetid://<IMAGE_ID_KHAC>"` trước khi chạy loader để dùng ảnh Roblox khác.
3. **Ba lớp fallback**: `rbxassetid://125256012917795` → nếu quá 6 giây chưa `IsLoaded` thì thử `rbxthumb://type=Asset&id=125256012917795&w=420&h=420` (4 giây) → nếu vẫn lỗi thì bỏ ảnh, giữ ma trắng vector vẽ cục bộ. Khi ảnh mặc định được dùng, script không gọi HTTP tải `preview.png` hay `getcustomasset`.
4. **Lưu ý quyền ảnh**: ảnh trên Roblox cần được phép hiển thị với tài khoản khác thì người dùng khác mới tải được; nếu asset bị hạn chế với họ, giao diện vẫn hiện ma vector dự phòng. **Chưa test trong Roblox thật.**

## Cập nhật v12.2 — Hiển thị ảnh preview.png cho icon/logo kèm vector dự phòng

### 1) Cách dùng `preview.png` làm logo/icon
Roblox **không nhận trực tiếp link `https://...`** trong `ImageLabel.Image`; ảnh phải là asset Roblox (`rbxassetid://`) hoặc asset local do executor cấp qua `getcustomasset`.

1. **Chắc chắn nhất — upload ảnh lên Roblox**: vào Creator Dashboard → Development Items → Images / Decals, upload `preview.png`, lấy **Image Asset ID**, rồi đặt trước khi chạy script:
   ```lua
   getgenv().RYAN_PREVIEW_ID = "rbxassetid://<IMAGE_ASSET_ID>"
   -- hoặc chỉ số ID: getgenv().RYAN_PREVIEW_ID = "<IMAGE_ASSET_ID>"
   ```
   Lưu ý chọn **Image ID** (không phải Decal ID) và ảnh phải qua kiểm duyệt/hiển thị được với tài khoản đang chơi. Asset ID được ưu tiên trước mọi cách khác.
2. **Tự động qua executor**: nếu executor có `getcustomasset`, script thử lần lượt: `preview.png` trong workspace → file cache `ryan_mods_preview_v12_2.png` → tải `preview.png?v=12.2` từ GitHub raw (fallback jsDelivr), kiểm tra chữ ký PNG, ghi file bằng `writefile` rồi gọi `getcustomasset`.
3. **Dự phòng**: ma trắng vector vẽ cục bộ luôn nằm dưới; ảnh chỉ được bật khi `ImageLabel.IsLoaded == true`, sau đó mới ẩn ma vector. Nếu ảnh không tải được (executor thiếu hàm, mạng lỗi, asset sai) thì sau 6 giây ảnh bị bỏ và icon vẫn là ma vector, không có ô đen.

### 2) Kiểm tra v12.2 (trung thực)
- `luac -p` PASS; mock Roblox `955x430` có `getcustomasset` (tải `preview.png`, cache, bật `IconImage`/`HeroPreview` và ẩn vector khi `IsLoaded`) PASS; `955x430 noasset` (không gọi HTTP ảnh, dùng vector) PASS; các kích thước màn hình khác vẫn PASS.
- **Chưa test trong Roblox/Blox Fruits thật**; hành vi tải ảnh phụ thuộc executor và việc asset Roblox đã được kiểm duyệt/hiển thị hay chưa.

## Cập nhật v12.1 — Sửa icon vector, menu, farm trên đầu quái, web hub trong menu, Fruit Rain & 50 chức năng (151–200)

### 1) Sửa lỗi người dùng nêu
1. **Hết spam chạm làm menu bật/tắt liên tục**: icon nổi mở menu khi thả tay, chặn sự kiện trùng Touch + MouseButton1 trong 0,12 giây, khóa chống nhấp liên tiếp 0,35 giây; thêm cổng chung `L._panelTweenUntil` cho lúc đóng/mở (0,24–0,30 giây) nên phím RightCtrl hoặc chạm lặp không đóng/mở dồn dập; menu đóng xong mới hiện lại icon, không còn kẹt trạng thái giữa chừng.
2. **Menu rộng và dài hơn**: panel tự tính khoảng **60% chiều rộng × 94% chiều cao** màn hình (giới hạn tối thiểu 288×240, tự căn giữa, chế độ compact cho màn hình thấp); các overlay danh sách/web dùng đúng chiều cao panel.
3. **YouTube Hub / Google Hub giống trình duyệt hơn**: tải HTML bằng `game:HttpGet` và hiển thị ngay trong menu (tiêu đề trang, nội dung văn bản cuộn được, thumbnail YouTube qua `getcustomasset`), thanh địa chỉ/tìm kiếm, nút BACK / FWD / HOME / REFRESH / SWITCH / OPEN EXT, liên kết nhanh, lịch sử; gõ từ khóa sẽ tạo URL tìm kiếm YouTube/Google và hiển thị kết quả dạng chữ. Google search có fallback DuckDuckGo khi trang Google trả quá ít chữ. **Giới hạn**: Roblox không có webview thật nên không phát được video YouTube/không render CSS/hình ảnh như trình duyệt; `OPEN EXT` mới mở trang thật bằng `GuiService:OpenBrowserWindow` (hoặc sao chép link nếu thiếu API).
4. **Icon không còn đen**: bỏ hoàn toàn phụ thuộc ảnh `preview.png`/`getcustomasset` cho icon nổi, hero header và ma trang trí; tất cả dùng ma trắng vector vẽ cục bộ nên executor nào cũng thấy icon.
5. **Đã xóa hoàn toàn ???1 — Gallery 18+**: gỡ hàng ???1, mật khẩu, overlay, API và toàn bộ mã liên quan khỏi script; xóa các thư mục ảnh và file nén liên quan trên máy.
6. **Farm đứng ngay trên đầu quái**: `farmStandPoint` lấy vị trí `Head` của quái, tính khoảng cách từ HumanoidRootPart lên đầu và cộng nửa chiều cao đầu (kẹp 0,4–3 studs để không bị Head Expander 50 studs đẩy quá cao) + 3,5 studs, tối thiểu 7 studs / tối đa 80; tùy chọn **Custom Farm Distance X/Y/Z** cộng thêm offset; nhân vật đứng trên đầu quái thay vì sát thân nên quái melee khó chạm tới.

### 2) Tính năng mới
- **Mưa trái ác quỷ (Devil Fruit Rain)**: bật trong tab FARM, chọn loại trái (40 trái từ Rocket đến Gas). Khi bật, script tạo hiệu ứng quả rơi phía client quanh nhân vật, tìm trái ác quỷ thật trong túi/Character (tên khớp loại đã chọn hoặc chứa "Fruit"), tự trang bị, kích hoạt `Tool:Activate()`, gọi thử `EatFruit` và luân phiên bấm đủ 5 phím chiêu `Z, X, C, V, F` liên tục để dùng mọi chiêu của trái đã ăn; tắt sẽ dọn các quả rơi ảo. **Giới hạn**: quả rơi chỉ là Part trang trí phía client (không phải fruit event server thật), script không tạo ra trái thật nếu túi không có; việc ăn/dùng chiêu phụ thuộc server chấp nhận, có thể bị anti-cheat/cooldown chặn.
- **50 chức năng 151–200** (mỗi mục có hàng toggle/cycle/action trong tab tương ứng, lưu vào profile):
  - **Dragon Update & Prehistoric Island (151–162)**: Auto Find/Teleport Prehistoric Island, Auto Dojo Quests, Auto Collect Dragon Eggs / Dinosaur Bones, Auto Defend Relic/Volcano, Auto Draco Race V2/V3 & V4 Trial, Auto Craft Dragonheart/Dragonstorm, Auto Farm Blaze Ember, ESP Prehistoric Island, ESP Dragon Eggs.
  - **Advanced Sea Events & Leviathan (163–173)**: Auto Find Frozen Dimension, Auto Bribe Spy, Auto Freeze Hydra Island, Auto Pull Leviathan Heart, Auto Repair Boat, Auto Dodge Sea Beast Roar, Auto Farm Ship Raid / Haunted Shipwreck, Auto Buy Beast Hunter Boat, Auto Craft Shark Anchor / Monster Magnet.
  - **Material Farming & Crafting (174–185)**: Auto Farm Vampire Fang, Dragon Scale, Magma Ore, Fish Tail, Mini Tusk, Mystic Droplet, Radioactive Material, Scrap Metal, Demonic Wisp; Auto Craft Scrolls; Auto Farm Observation Haki V2; Auto Farm Buso Haki Stage 5.
  - **Kaitun Mode & Multi-Account (186–192)**: Full Auto Kaitun Mode (bật dây chuyền Auto Farm/Quest/Chest/Fruit/Stats/Haki/Combat/Best Fruit/Unstuck/Kick Low FPS), Auto Choose Best Fruit, Auto Unlock All Fighting Styles, Auto Unlock All Swords, Auto Farm Beli/Fragments Target, Auto Account Status Logger (ghi `ryan_mods_account_log.txt`), Auto Kick on Low FPS/Error.
  - **Micro-Settings & Bypass (193–200)**: Custom Farm Distance X/Y/Z (native offset, tương thích trên xuống), Custom Attack Delay (0–0,2 giây), Auto Bypass Anti-Cheat Teleport (chia nhỏ bước khi teleport), Auto Reset Character on Stuck, Auto Dodge Boss Skills, Fruit Whitelist/Blacklist Filter (`Fruit Whitelist/Blacklist (comma)`), Bounty Target Filter (Low HP/High Bounty/Nearest), Auto Spectate Players.
- **Cơ chế v12**: engine `S.v12` chạy trong vòng lặp phụ (`tick`), Heartbeat (`fast`) và vòng lặp riêng (`loop`), gồm quét đối tượng theo tên, teleport/tween, tương tác `ProximityPrompt`, gọi remote thử `CommF_`, `local`/gather; khi bật Kaitun sẽ tự bật chuỗi tự động hóa; khi Panic sẽ tắt các toggle v12, đóng web hub và khôi phục camera. `saveRuntime`/profile lưu toàn bộ toggle/cycle/offset mới.

### 3) Kiểm tra v12.1 (trung thực)
- Đã build lại `blox_fruits_ryan.lua` và kiểm tra cú pháp `luac -p` (PASS).
- Đã chạy mock Roblox mở rộng cho v12.1 qua các cấu hình `955x430`, `1280x720`, `1024x768`, `800x600`, `640x360`, `1080x1920`, `955x430 noasset`: đủ 150 chức năng v11 + 50 chức năng v12 id 151–200, hàng toggle/cycle/action, xác nhận đã xóa sạch ???1 khỏi UI/state/defs/profile/network, icon dùng ma vector không gọi `preview.png`/`getcustomasset`, Fruit Rain ăn/trang bị/kích hoạt/phím chiêu, web hub render YouTube/Google/thumbnail/lịch sử/BACK-FWD-HOME-REFRESH-SWITCH-OPEN EXT, debounce icon/menu trước spam chạm/phím, panel ~60%×94%, điểm farm trên đầu quái + offset, Panic tắt v12, Kaitun/logger/kick FPS.
- **Chưa test trong Roblox/Blox Fruits thật.** Các hành vi phụ thuộc server (remote quest/vũ khí/tộc/raid, eat fruit, skill keys, fruit rain, teleport, anti-cheat) chỉ là client-side best-effort; tên NPC/remote có thể khác thực tế. Không có bypass anti-cheat server-side; không nên dùng công khai hoặc quá lộ liễu.

## Cập nhật v11 — Sửa icon đen, điểm đứng gom quái an toàn & bộ 150 chức năng

### 1) Icon/logo hiển thị đúng ảnh `preview.png`
- Tìm ra nguyên nhân ô đen: `UIGradient` từng gắn trực tiếp vào `RyanIcon` (và `panel`/`statusBox`), mà Roblox áp gradient lên cả các đối tượng con nên ảnh `IconImage`/`HeroPreview` bị tô tối.
- v11 tách gradient sang lớp nền riêng (`IconBg`, `PanelBg`, `StatusBg`) nằm dưới; v12.1 bỏ hẳn ảnh preview phụ thuộc `getcustomasset` cho icon và vẽ ma trắng vector trực tiếp; v12.2 đưa ảnh preview trở lại dưới dạng lớp tùy chọn có `RYAN_PREVIEW_ID`/`getcustomasset` và luôn giữ ma vector làm dự phòng khi ảnh chưa `IsLoaded`.

### 2) Điểm đứng gom quái an toàn
- Trước đây nhân vật đứng ngay cao độ quái nên bị quái melee đánh chết. v11 lưu `gatherGround` (mặt đất) và `gatherAnchor` cao hơn mặt đất mặc định **24 studs** (chọn được 12/18/24/32/40 qua hàng **Gather Safe Height**), mọi quái vẫn bị kéo về **một điểm chung** `gatherPoint` trên mặt đất; nhân vật được giữ cố định tại `gatherAnchor` và vẫn đánh thật bằng remote M1 + click/`Tool:Activate()`; tắt gom/Panic/`stop()` khôi phục CFrame gốc của quái.

### 3) Bộ 150 chức năng (9 nhóm, hiển thị trong tab tương ứng + tìm kiếm)
Mọi mục đều có hàng bật/tắt hoặc hàng thao tác trong menu (mục nào đã có từ v10 được nối đúng chức năng cũ thay vì tạo trùng):

- **Nhóm 1 — AUTO FARM & LEVELING (1–30)**: Auto Farm Level; Auto Farm Nearest Mobs; Auto Farm Boss; Auto Farm All Bosses; Auto Farm Elite Hunter; Auto Farm Cake Prince / Dough King; Auto Farm Rip_Indra; Auto Farm Darkbeard; Auto Farm Soul Reaper; Auto Farm Tyrant / Raid Boss; Auto Farm Mastery (Fruit/Gun/Sword); Auto Farm Bone (Haunted Castle); Auto Farm Ectoplasm; Auto Farm Cocoa / Conjured Cocoa; Auto Farm Candy / Holiday Events; Auto Farm Sea Beasts; Auto Farm Leviathan; Auto Farm Terror Shark; Auto Farm Piranha / Shark; Auto Farm Ghost Ship / Pirate Raid; Auto Quest (nhận/trả nhiệm vụ); Auto New World (nhiệm vụ qua Sea 2); Auto Third Sea (nhiệm vụ qua Sea 3); Auto Bartilo Quest; Auto Colosseum Puzzle; Auto Saber Quest; Auto Pole (1st & 2nd Form); Auto Saw / Shark Saw; Auto Warden Sword; Auto Swan Glasses.
- **Nhóm 2 — WEAPONS, SWORDS & FIGHTING STYLES (31–54)**: Auto Superhuman; Auto Death Step; Auto Sharkman Karate; Auto Electric Claw; Auto Dragon Talon; Auto Godhuman; Auto Sanguine Art; Auto Cursed Dual Katana (CDK); Auto True Triple Katana (TTK); Auto Hallow Scythe; Auto Tushita; Auto Yama; Auto Rengoku; Auto Buddy Sword; Auto Canvander; Auto Spikey Trident; Auto Dark Dagger; Auto Soul Guitar; Auto Kabucha; Auto Acidum Rifle; Auto Serpent Bow; Auto Buy Legendary Swords (Dealer); Auto Upgrade Weapons (Blacksmith); Auto Enchant Weapons (Dragon Talon Sage).
- **Nhóm 3 — RACE AWAKENING & TRIALS (55–67)**: Auto Race V2; Auto Race V3; Auto Mirage Island; Auto Look Moon; Auto Find Blue Gear; Auto Temple of Time; Auto Race V4 Trial; Auto Kill Players in Trial; Auto Train Race V4; Auto Buy Gears; Auto Reroll Race; Auto Cyborg Puzzle; Auto Ghoul Race.
- **Nhóm 4 — DEVIL FRUITS & RAIDS (68–80)**: Auto Random Fruit (Gacha); Auto Store Fruit; Auto Grab / Bring Fruit; Fruit Sniper; Auto Eat Fruit; Auto Drop Fruit; Auto Buy Microchip; Auto Start Raid; Auto Next Island (Raid); Kill Aura; Auto Awaken Fruit; Auto Law Raid (Order); Auto Dough Raid / Phoenix Raid.
- **Nhóm 5 — COMBAT & PVP (81–98)**: Fast Attack; Super Fast Attack; Bring Mobs (Gather); Auto Haki (Buso); Auto Ken Haki (Observation); Infinite Ken Dodge; Aimbot Skill; Aimbot Gun / Tap; Silent Aim; Auto Bounty Hunt; Auto Hop Server Bounty; Auto Enable PvP; Auto Safe Mode (Low HP); Auto Spam Skills (Combo); Auto Equip Weapon; Hitbox Expander; No Stun; Anti-Knockback.
- **Nhóm 6 — MOVEMENT & TELEPORT (99–113)**: Teleport to Islands; Teleport to NPCs; Teleport to Players; Teleport to Sea 1 / Sea 2 / Sea 3; Tween Speed Control; Walk Speed Modifier; Jump Power Modifier; Infinite Geppo; No Clip; Walk on Water; Fly Mode; Boat Speed / Fly Boat; Auto Sail / Drive Boat; Teleport to Kitsune Island; Auto Collect Azure Ember.
- **Nhóm 7 — ESP & VISUALS (114–125)**: ESP Players; ESP Chests; ESP Devil Fruits; ESP Flowers; ESP Mirage Island; ESP Kitsune Island; ESP Frozen Dimension; ESP Sea Beasts / Leviathan; ESP Bosses / Elite Hunters; ESP Berry Bushes; Fullbright; Remove Fog / Dark Screen.
- **Nhóm 8 — ITEMS, CHESTS & UTILITIES (126–138)**: Auto Farm Chests; Auto Farm Chests Hop; Auto Collect Berries; Auto Craft Aura Colors; Auto Buy Haki Colors; Auto Active Haki Buttons; Auto Pray / Try Luck; Auto Roll Bones; Auto Trade / Accept Trade; Auto Stats; Auto Redeem Codes; Auto Open Devil Fruit Shop; Auto Open Inventory / Title Specialist.
- **Nhóm 9 — SERVER, SECURITY & PERFORMANCE (139–150)**: Server Hop (Random); Hop Low Player Server; Rejoin Server; Job ID Joiner; Auto Hop Full Moon; Auto Hop Legendary Sword / Haki Color; Anti-AFK; White Screen Mode; FPS Booster / Low Graphics; Remove Damage Counter / Particles; Webhook Notification; Auto Execute / Save Config.

- **Cơ chế v11 bổ sung**: engine riêng `S.v11` xử lý các nhóm farm/boss/sự kiện, quest chain/NPC/vũ khí/tộc, fruit/raid, combat/PvP, movement, ESP mở rộng (Highlight + billboard dùng lại hệ ESP), tiện ích, server/security; `Auto Quest/Auto New World/Auto Third Sea` có luồng chạy quest riêng; `Webhook Notification` gửi thông báo qua `request`/`syn.request` (fallback `HttpGet`); `Auto Execute / Save Config` tự lưu toàn bộ toggle vào file runtime và tự khôi phục khi bật lại; `S.runV11` xử lý các hàng thao tác như Teleport Sea, Job ID, Webhook URL, Fruit Shop, Inventory.
- **Lưu ý trung thực về 150 chức năng**: đây là script client-side, không có mã server. Các mục farm quái/boss/sự kiện, ESP, teleport, movement, combat, fruit/raid dùng quét `Workspace`, `CommF_:InvokeServer`, remote `Modules.Net`, `ProximityPrompt`, UI game và `TeleportService` theo cơ chế quan sát được; một số chuỗi quest/vũ khí/tộc phức tạp (Bartilo, Saber, Godhuman, CDK/TTK, Race V2–V4, Law/Dough Raid…) chỉ có thể **best-effort** bằng remote/NPC/tên đối tượng và có thể không hoàn tất nếu server kiểm tra điều kiện, tên remote/NPC thay đổi hoặc executor thiếu quyền. Không có bypass anti-cheat server-side.

**Giới hạn client-side/anti-cheat (v11)**: toàn bộ farm/combat/gom quái/hitbox/ESP/TP/race/raid đều là thay đổi phía client; server Blox Fruits có thể từ chối remote, ghi đè vị trí/sát thương, kick hoặc phát hiện anti-cheat. Gom quái, remote M1 tốc độ cao, teleport liên tục và đổi server tự động rất dễ bị chú ý; không nên dùng ở mức quá lộ liễu. Chưa test trong Roblox thật; v11 đã kiểm tra bằng `luac -p` và mock Roblox (cả 6 cấu hình `955x430`, `800x600`, `1280x720`, `430x932`, `640x480`, `1024x768 noasset`): icon không còn bị `UIGradient` tô đen, điểm gom cao hơn mặt đất ≥10 studs và giữ cố định, đủ 150 id chức năng 1..150 + hàng thao tác, các toggle/cycle/action v11 hoạt động, ESP Flowers tạo highlight, White Screen/Particles/Webhook/Profile fields hoạt động, toàn bộ hồi quy v7–v10 đạt.

**Giới hạn nền tảng web**: Roblox **không nhúng webview thật** và không phát YouTube/xem Google trực tiếp trong game. YouTube Hub chỉ mở ngoài `https://www.youtube.com/`; Google Hub là overlay mô phỏng trình duyệt (thanh địa chỉ/tìm kiếm, GO/BACK/FORWARD/HOME/REFRESH/SWITCH, quick links, lịch sử) rồi mở URL ngoài bằng `GuiService:OpenBrowserWindow` nếu client hỗ trợ, fallback sao chép link vào clipboard (`setclipboard`) + trạng thái. Một số executor/mobile không có các API này hoặc chặn mở trình duyệt ngoài.

## Cập nhật v10 (lịch sử) — Sửa 7 lỗi/yêu cầu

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
- **Icon nổi không còn nền đen**: `preview.png` được thay bằng ma trắng nền trong suốt ở v7; từ v12.1 icon/ma trang trí được vẽ vector trực tiếp, không phụ thuộc `getcustomasset`/HTTP nên không còn ô đen.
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
- Lưu profile/waypoint/runtime cần executor có `writefile`/`readfile`; nếu thiếu, dữ liệu chỉ giữ trong phiên hiện tại. File v8 (`ryan_mods_v8_profiles.json`, `ryan_mods_v8_state.json`, `ryan_mods_v8_waypoints.json`) được tái sử dụng; lịch sử web và thiết lập web nằm trong state. Từ v12.8 icon/menu ưu tiên `rbxassetid://125256012917795` công khai (hoặc `getcustomasset` cho `preview.png` trong workspace); `game:HttpGet`/cache base64 chỉ còn là fallback khi tắt asset công khai, cuối cùng là ma vector. Notepad/Base64/URL/Calculator/Stopwatch/Timer/TikTok/Reddit/Wiki/Trello đã bị xóa ở v10.
- Với Matcha Hybrid nên tắt "Remote Quest Accept" (từng gây crash client dưới Matcha).
- Quest Submerged (lv 2600+) chỉ có toạ độ chỗ đánh quái, dùng remote accept cho vùng này.
- v11: 150 chức năng là bộ triển khai client-side best-effort; các chuỗi quest/vũ khí/tộc và raid phức tạp phụ thuộc remote/NPC/điều kiện server thực tế. Lưu cấu hình tự động cần `writefile`/`readfile`; webhook cần executor có `request`/`syn.request`/`HttpGet`. Không có webview thật trong Roblox; chỉ overlay + `GuiService:OpenBrowserWindow`/clipboard fallback.
- v12.1: web hub trong menu chỉ là trình đọc HTML/text + thumbnail (không phát video, không phải webview thật); Fruit Rain dùng Part trang trí phía client và phụ thuộc trái thật trong túi/server chấp nhận chiêu; 50 chức năng 151–200 và farm trên đầu quái là client-side best-effort, có thể bị server ghi đè/anti-cheat phát hiện. ???1 Gallery 18+ đã bị xóa hoàn toàn khỏi script và máy.
- v12.8: Fruit Rain/Fake Blox Fruit là thay đổi client-side best-effort; fake tool/kho/drop chỉ tồn tại trong phiên, server có thể không nhận fake fruit hoặc từ chối remote. Chế độ Real chỉ mua/cất/nhặt/ăn bằng remote thật khi xác minh được tool thật xuất hiện; nếu server đổi tên/shape stock hoặc remote, script fallback fake và báo lỗi thay vì xác nhận sai. Ảnh `125256012917795` đã công khai nhưng khả năng hiển thị vẫn phụ thuộc tài khoản/executor; còn ma vector dự phòng. Chưa test live trong Roblox/Blox Fruits.
