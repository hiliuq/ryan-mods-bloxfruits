--[[
  Ryan Blox Fruits Hub
  Keyless, self-contained Blox Fruits automation menu.
  - Auto Farm Level  : teleport + quest accept + remote M1 (or click fallback)
  - Auto Stats / Haki / Set Spawn / Chests / Fruit grab / Anti AFK
  Runs in any Luau executor with standard Roblox APIs (Instance, task, getgenv optional).

  Unload: button in the window header, or getgenv().RyanBF.stop()
]]

local env = (type(getgenv) == "function" and getgenv()) or _G
if env.RyanBF and type(env.RyanBF.stop) == "function" then pcall(env.RyanBF.stop) end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local Workspace = workspace

local SEA_PLACES = {
    [2753915549] = 1, [85211729168715] = 1, -- First Sea (old + new place ids)
    [4442272183] = 2, [79091703265657] = 2, -- Second Sea
    [7449423635] = 3, [100117331123089] = 3, -- Third Sea
}

local STAT_LIST = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }
local SPEED_LIST = { 120, 220, 320, 480, 650 }
local HITBOX_SIZES = { 20, 35, 50, 80 }
local AURA_RADII = { 60, 100, 150, 250 }
local FLY_SPEEDS = { 60, 120, 200, 320, 500 }
local JUMP_POWERS = { 50, 100, 150, 250, 400 }
local FACTIONS = { "auto", "pirate", "marine" }

local S = {
    running = true,
    sea = SEA_PLACES[game.PlaceId] or 1,
    level = 0,
    status = "Starting...",
    -- feature toggles
    autoFarm = false,
    remoteQuest = true,
    remoteM1 = true,
    fastAttack = false,
    superAttack = false,
    hitboxExpand = false,
    hitboxSize = 35,
    autoEquipMelee = false,
    autoSkillPve = false,
    antiStun = false,
    antiFling = false,
    noCooldown = false,
    highJump = false,
    jumpPower = 100,
    instantTp = false,
    antiKick = false,
    autoDash = false,
    autoRejoinDeath = false,
    factionMode = "auto",
    aimbotNpc = false,
    aimbotPlayer = false,
    povAim = false,
    espFruit = false,
    espPlayer = false,
    espNpc = false,
    espChest = false,
    autoScanKill = false,
    autoBoss = false,
    autoCollect = false,
    killAura = false,
    autoCombo = false,
    autoKen = false,
    lowHpEscape = false,
    antiKnockback = false,
    bountyHunter = false,
    killTargetName = nil,
    walkSpeedOn = false,
    fly = false,
    invisible = false,
    timeStop = false,
    stealth = true,
    fullbright = false,
    noFog = false,
    lowGraphics = false,
    infJump = false,
    noClip = false,
    hidePlayers = false,
    teleMode = "player",
    auraRadius = 60,
    pveSkillIndex = 0,
    lastPveSkill = -1e9,
    autoHaki = false,
    autoStats = false,
    autoChest = false,
    autoFruit = false,
    autoSpawn = false,
    antiAfk = true,
    spawnDone = false,
    -- tuning
    statIndex = 1,
    statPoints = 1,
    speedIndex = 3,
    speed = SPEED_LIST[3],
    flySpeed = 60,
    flyVertical = 0,
    flyVerticalAt = -1e9,
    flyJumpAt = -1e9,
    lowHpThreshold = 30,
    attackRate = 10,
    comboIndex = 0,
    -- runtime flags
    quiet = false,      -- no root writes while a CommF_ invoke is in flight
    invokeBusy = false,
    lastQuestResult = "-",
    warnAt = {},
    spotPick = {},
    chestHandled = {},
    fruitBlock = {},
    fighting = false,
}
-- Quest data reconciled against the live game (Matcha live decompile, Oct 2026;
-- Submerged area from the Dec 2026 client). Do not edit by hand: gen_data.py builds it.
local Pos = {
    Submerged1Spot = Vector3.new(11106, -2058, 9154),
    Submerged2Spot = Vector3.new(10655, -2018, 9254),
    Submerged3Spot = Vector3.new(10699, -1988, 9995),
    Submerged4Spot = Vector3.new(11110, -1950, 10128),
    Submerged5Spot = Vector3.new(9577, -1928, 9936),
    cakeLand1 = Vector3.new(-2021.32, 37.86, -12029.23),
    cakeLand1Wait1 = Vector3.new(-2299.21, 112.6, -12210.75),
    cakeLand1Wait2 = Vector3.new(-1649.28, 195.72, -12314.08),
    cakeLand2 = Vector3.new(-1927.75, 37.86, -12842.92),
    cakeLand2Wait1 = Vector3.new(-1738.96, 143.87, -12935.42),
    cakeLand2Wait2 = Vector3.new(-2248.69, 53.57, -12849.23),
    chocolate1 = Vector3.new(237.92, 24.8, -12201.14),
    chocolate1Wait1 = Vector3.new(80.22, 73.51, -12310.81),
    chocolate1Wait2 = Vector3.new(684.82, 45.34, -12421.76),
    chocolate2 = Vector3.new(147.05, 24.86, -12778.49),
    chocolate2Wait1 = Vector3.new(48.8, 75.13, -12763.81),
    coldSide = Vector3.new(-6229.27, 82.05, -4851.89),
    coldSideWait1 = Vector3.new(-5867.03, 88.63, -4385.88),
    coldSideWait2 = Vector3.new(-6310.69, 35.63, -5882.5),
    colosseum = Vector3.new(-1578.9, 7.5, -2984.3),
    colosseumWait1 = Vector3.new(-1940.03, 49.12, -2894.37),
    colosseumWait2 = Vector3.new(-1300.48, 7.51, -3243.32),
    desert = Vector3.new(896.93, 6.5, 4388.77),
    desertWait1 = Vector3.new(1054.99, 52.5, 4490.5),
    desertWait2 = Vector3.new(1528.99, 14.51, 4395.69),
    factory = Vector3.new(634.46, 73.29, 919.02),
    factoryWait1 = Vector3.new(828.24, 140.36, 1182.37),
    factoryWait2 = Vector3.new(628.62, 73.18, -5.86),
    factoryWait3 = Vector3.new(-45.62, 149.66, -301.97),
    fountain = Vector3.new(5254.86, 38.56, 4049.82),
    fountainWait1 = Vector3.new(5633.07, 103.08, 4059.29),
    fountainWait2 = Vector3.new(5685.56, 66.35, 4825),
    graveyard = Vector3.new(-5493.04, 48.7, -794.38),
    graveyardWait1 = Vector3.new(-5722.79, 126.26, -752.72),
    graveyardWait2 = Vector3.new(-6038.78, 6.63, -1297.6),
    greatTree = Vector3.new(2479.55, 74.3, -6786.71),
    greatTreeWait1 = Vector3.new(2613.79, 131.61, -7825.64),
    greatTreeWait2 = Vector3.new(3550.92, 155.81, -7354.19),
    greenZone = Vector3.new(-2442.94, 73.24, -3219.45),
    greenZoneWait1 = Vector3.new(-2947.85, 111.16, -2979.32),
    greenZoneWait2 = Vector3.new(-1846.47, 90.45, -3207.15),
    hauntedCastle1 = Vector3.new(-9484.23, 142.17, 5563.99),
    hauntedCastle2 = Vector3.new(-9513.78, 172.17, 6077.79),
    hauntedCastleWait1 = Vector3.new(-8891, 223.03, 6137.75),
    hauntedCastleWait2 = Vector3.new(-10079.95, 237.5, 5913.72),
    hauntedCastleWait3 = Vector3.new(-9502.4, 172.17, 6049.03),
    hauntedCastleWait4 = Vector3.new(-9545.33, 60.32, 6341.16),
    hauntedShip1 = Vector3.new(1037.82, 125.28, 32909.95),
    hauntedShip1Wait1 = Vector3.new(1257.26, 125.67, 33093.13),
    hauntedShip1Wait2 = Vector3.new(612.15, 125.28, 33049.17),
    hauntedShip1Wait3 = Vector3.new(943.62, 40.67, 32827.61),
    hauntedShip2 = Vector3.new(971.4, 125.28, 33248.01),
    hauntedShip2Wait1 = Vector3.new(1212.3, 125.8, 33078.4),
    hauntedShip2Wait2 = Vector3.new(1201.9, 181.2, 33296.9),
    hauntedShip2Wait3 = Vector3.new(671.5, 181.2, 33291),
    hotSide = Vector3.new(-5400.93, 29.39, -5376.38),
    hotSideWait1 = Vector3.new(-5700.74, 135.59, -5696.33),
    hotSideWait2 = Vector3.new(-5227.32, 79.8, -4910.44),
    hydra1 = Vector3.new(6737.77, 127.56, -715.37),
    hydra1Wait = Vector3.new(6744.37, 115.45, -792.37),
    hydra2 = Vector3.new(6651.94, 546.71, 260.22),
    hydra2Wait = Vector3.new(6762.3, 565.2, 271.6),
    hydra3 = Vector3.new(5211.85, 1004.13, 757.35),
    hydra3Wait = Vector3.new(4563.77, 1002.4, 824.84),
    iceCream = Vector3.new(-821.24, 65.88, -10963.49),
    iceCreamWait = Vector3.new(-875.19, 184.15, -11124.79),
    jungle = Vector3.new(-1602.35, 36.91, 150.99),
    jungleWait1 = Vector3.new(-1448.19, 50.91, 64.35),
    jungleWait2 = Vector3.new(-1192.02, 7.83, -448.82),
    magma = Vector3.new(-5316.38, 11.38, 8510.77),
    magmaWait1 = Vector3.new(-5401.39, 23.07, 8506.53),
    magmaWait2 = Vector3.new(-5775.68, 118.91, 8802.16),
    mansion = Vector3.new(-13231.25, 332.44, -7626.68),
    mansionWait1 = Vector3.new(-13448.1, 416.3, -7780.96),
    mansionWait2 = Vector3.new(-13878.98, 569.46, -7089.08),
    marineFortress = Vector3.new(-5036.22, 28.71, 4325.45),
    marineFortressWait1 = Vector3.new(-4819.73, 20.71, 4359.87),
    marineFortressWait2 = Vector3.new(-4950.39, 71.41, 4166.69),
    northPole = Vector3.new(-1159.84, 61, -14495.45),
    northPoleWait1 = Vector3.new(-1357.6, 83.3, -14704.45),
    northPoleWait2 = Vector3.new(-822.36, 80.32, -14390.73),
    peanut = Vector3.new(-2104.58, 38.17, -10191.75),
    peanutWait = Vector3.new(-2049.21, 165.51, -10335.04),
    pirateStarter = Vector3.new(1059.3719, 15.4495, 1550.4231),
    pirateStarterWait = Vector3.new(1045.9626, 27.0025, 1550.4231),
    pirateVillage = Vector3.new(-1140.03, 4.81, 3828.47),
    pirateVillageWait1 = Vector3.new(-1233.49, 115.64, 3985.23),
    pirateVillageWait2 = Vector3.new(-1142.35, 84.96, 4297.03),
    port = Vector3.new(-449.36, 108.63, 5946.07),
    portWait1a = Vector3.new(-128.02, 57.04, 5759.62),
    portWait1b = Vector3.new(-646.17, 57.04, 5583.4),
    portWait2a = Vector3.new(-778.57, 143.02, 6048.03),
    portWait2b = Vector3.new(-232.7, 152.3, 6283.1),
    prison = Vector3.new(5305.62, 1.72, 474.79),
    prisonWait1 = Vector3.new(5200.82, 88.71, 481.99),
    prisonWait2 = Vector3.new(5426.98, 88.71, 988.44),
    roseKingdom = Vector3.new(-424.07, 73.14, 1835.97),
    roseKingdomWait1 = Vector3.new(-713.92, 39.31, 2375.86),
    roseKingdomWait2 = Vector3.new(351.33, 39.31, 2327.74),
    roseKingdomWait3 = Vector3.new(-959.84, 80.5, 1691.61),
    roseKingdomWait4 = Vector3.new(-1096.17, 80.65, 1155.03),
    sea1First = Vector3.new(-2711.6, 24.55, 2105.27),
    sea1FirstWait = Vector3.new(-2834.22, 41.8, 2152.38),
    sky1 = Vector3.new(-4841.94, 717.73, -2623.45),
    sky1Wait1 = Vector3.new(-4959.59, 365.07, -2911.46),
    sky1Wait2 = Vector3.new(-5223.22, 449.34, -2397.63),
    sky3 = Vector3.new(-4725.1, 845.34, -1956.55),
    sky3Wait = Vector3.new(-4240.59, 1112.88, -403.66),
    sky4 = Vector3.new(-7861.91, 5545.56, -376.38),
    sky4Wait = Vector3.new(-7688.82, 5600.79, -441.55),
    sky5 = Vector3.new(-7899.52, 5636.03, -1409.42),
    sky5Wait1 = Vector3.new(-7638.64, 5637.14, -1421.99),
    sky5Wait2 = Vector3.new(-7838.8, 5680.52, -1793.07),
    snow = Vector3.new(605.73, 401.65, -5371.18),
    snowWait1 = Vector3.new(536.02, 433.39, -5482.01),
    snowWait2 = Vector3.new(1269.49, 454.57, -5143.11),
    tiki1 = Vector3.new(-16543.93, 55.75, -173.82),
    tiki1Wait = Vector3.new(-16228.02, 145.37, -231.54),
    tiki1Wait2 = Vector3.new(-16753.2, 126.94, -278.5),
    tiki2 = Vector3.new(-16538.69, 55.75, 1051.88),
    tiki2Wait = Vector3.new(-16498.12, 131.81, 1051.74),
    tiki3 = Vector3.new(-16665.98, 105.31, 1576.49),
    tiki3Wait1 = Vector3.new(-16537.67, 158.94, 1311.88),
    tiki3Wait2 = Vector3.new(-16847.48, 122.17, 1727.21),
    turtleCenter = Vector3.new(-12683.65, 390.92, -9900.57),
    turtleCenterWait1 = Vector3.new(-12055.72, 428.33, -10385.56),
    turtleCenterWait2 = Vector3.new(-13294.97, 520.51, -9900.41),
    turtleEntrance = Vector3.new(-10583.8, 331.83, -8757.94),
    turtleEntranceWait = Vector3.new(-10568.57, 477.29, -8832.32),
    underwater = Vector3.new(61402.79, 24.94, 1636.15),
    underwaterWait1 = Vector3.new(60792.92, 48.74, 1361.48),
    underwaterWait2 = Vector3.new(61928.16, 48.74, 1331.06),
    wano = Vector3.new(-3053.98, 239.87, -10147.38),
    wanoWait1 = Vector3.new(-3044.49, 29.76, -9787.32),
    wanoWait2 = Vector3.new(-3435.25, 275.76, -10480.77),
    winter = Vector3.new(1382.2, 87.34, -1294.29),
    winterCastle = Vector3.new(5670.71, 28.4, -6479.92),
    winterCastleWait1 = Vector3.new(5924.53, 70.64, -6202.01),
    winterCastleWait2 = Vector3.new(5431.28, 75.24, -6812.18),
    winterWait1 = Vector3.new(1332.85, 104.47, -1313.92),
    winterWait2 = Vector3.new(1200.95, 144.64, -1550.89),
}

local GiverSpots = {
    CakeLand1 = { "cakeLand1" },
    CakeLand2 = { "cakeLand1" },
    CakeLand3 = { "cakeLand2" },
    CakeLand4 = { "cakeLand2" },
    Chocolate1 = { "chocolate1" },
    Chocolate2 = { "chocolate1" },
    Chocolate3 = { "chocolate2" },
    Chocolate4 = { "chocolate2" },
    ColdSide1 = { "coldSide" },
    ColdSide2 = { "coldSide" },
    ColosseumIsland1 = { "colosseum" },
    ColosseumIsland2 = { "colosseum" },
    DesertIsland1 = { "desert" },
    DesertIsland2 = { "desert" },
    Factory1 = { "factory" },
    Factory2 = { "factory" },
    FountainIsland1 = { "fountain" },
    FountainIsland2 = { "fountain" },
    Graveyard1 = { "graveyard" },
    Graveyard2 = { "graveyard" },
    GreatTree1 = { "greatTree" },
    GreatTree2 = { "greatTree" },
    GreenZone1 = { "greenZone" },
    GreenZone2 = { "greenZone" },
    HauntedCastle1 = { "hauntedCastle1" },
    HauntedCastle2 = { "hauntedCastle1" },
    HauntedCastle3 = { "hauntedCastle2" },
    HauntedCastle4 = { "hauntedCastle2" },
    HauntedShip1 = { "hauntedShip1" },
    HauntedShip2 = { "hauntedShip1" },
    HauntedShip3 = { "hauntedShip2" },
    HauntedShip4 = { "hauntedShip2" },
    HotSide1 = { "hotSide" },
    HotSide2 = { "hotSide" },
    Hydra1 = { "hydra1" },
    Hydra2 = { "hydra2" },
    Hydra3 = { "hydra3" },
    Hydra4 = { "hydra3" },
    IceCream1 = { "iceCream" },
    IceCream2 = { "iceCream" },
    Jungle1 = { "jungle" },
    Jungle2 = { "jungle" },
    MagmaIsland1 = { "magma" },
    MagmaIsland2 = { "magma" },
    Mansion1 = { "mansion" },
    Mansion2 = { "mansion" },
    MarineFortress = { "marineFortress" },
    NorthPole1 = { "northPole" },
    NorthPole2 = { "northPole" },
    Peanut1 = { "peanut" },
    Peanut2 = { "peanut" },
    PirateStarter1 = { "pirateStarter" },
    PirateVillage1 = { "pirateVillage" },
    PirateVillage2 = { "pirateVillage" },
    Port1 = { "port" },
    Port2 = { "port" },
    PrisonIsland1 = { "prison" },
    PrisonIsland2 = { "prison" },
    RoseKingdom1 = { "roseKingdom" },
    RoseKingdom2 = { "roseKingdom" },
    Sea1First = { "sea1First" },
    SkyIsland1 = { "sky1" },
    SkyIsland2 = { "sky1" },
    SkyIsland3 = { "sky3" },
    SkyIsland4 = { "sky4" },
    SkyIsland5 = { "sky5" },
    SkyIsland6 = { "sky5" },
    Snow1 = { "snow" },
    Snow2 = { "snow" },
    Tiki1Quest1 = { "tiki1" },
    Tiki1Quest2 = { "tiki1" },
    Tiki2Quest1 = { "tiki2" },
    Tiki2Quest2 = { "tiki2" },
    Tiki3Quest1 = { "tiki3" },
    Tiki3Quest2 = { "tiki3" },
    TurtleCenter1 = { "turtleCenter" },
    TurtleCenter2 = { "turtleCenter" },
    TurtleEntrance1 = { "turtleEntrance" },
    TurtleEntrance2 = { "turtleEntrance" },
    UnderWaterIsland1 = { "underwater" },
    UnderWaterIsland2 = { "underwater" },
    Wano1 = { "wano" },
    Wano2 = { "wano" },
    WinterCastle1 = { "winterCastle" },
    WinterCastle2 = { "winterCastle" },
    WinterIsland1 = { "winter" },
    WinterIsland2 = { "winter" },
}

local FarmSpots = {
    CakeLand1 = { "cakeLand1Wait1" },
    CakeLand2 = { "cakeLand1Wait2" },
    CakeLand3 = { "cakeLand2Wait1" },
    CakeLand4 = { "cakeLand2Wait2" },
    Chocolate1 = { "chocolate1Wait1" },
    Chocolate2 = { "chocolate1Wait2" },
    Chocolate3 = { "chocolate2Wait1" },
    Chocolate4 = { "chocolate2Wait1" },
    ColdSide1 = { "coldSideWait1" },
    ColdSide2 = { "coldSideWait2" },
    ColosseumIsland1 = { "colosseumWait1" },
    ColosseumIsland2 = { "colosseumWait2" },
    DesertIsland1 = { "desertWait1" },
    DesertIsland2 = { "desertWait2" },
    Factory1 = { "factoryWait1" },
    Factory2 = { "factoryWait2", "factoryWait3" },
    FountainIsland1 = { "fountainWait1" },
    FountainIsland2 = { "fountainWait2" },
    Graveyard1 = { "graveyardWait1" },
    Graveyard2 = { "graveyardWait2" },
    GreatTree1 = { "greatTreeWait1" },
    GreatTree2 = { "greatTreeWait2" },
    GreenZone1 = { "greenZoneWait1" },
    GreenZone2 = { "greenZoneWait2" },
    HauntedCastle1 = { "hauntedCastleWait1" },
    HauntedCastle2 = { "hauntedCastleWait2" },
    HauntedCastle3 = { "hauntedCastleWait3" },
    HauntedCastle4 = { "hauntedCastleWait4" },
    HauntedShip1 = { "hauntedShip1Wait1", "hauntedShip1Wait2" },
    HauntedShip2 = { "hauntedShip1Wait3" },
    HauntedShip3 = { "hauntedShip2Wait1" },
    HauntedShip4 = { "hauntedShip2Wait2" },
    HotSide1 = { "hotSideWait1" },
    HotSide2 = { "hotSideWait2" },
    Hydra1 = { "hydra1Wait" },
    Hydra2 = { "hydra2Wait" },
    Hydra3 = { "hydra3Wait" },
    Hydra4 = { "hydra3Wait" },
    IceCream1 = { "iceCreamWait" },
    IceCream2 = { "iceCreamWait" },
    Jungle1 = { "jungleWait1" },
    Jungle2 = { "jungleWait2" },
    MagmaIsland1 = { "magmaWait1" },
    MagmaIsland2 = { "magmaWait2" },
    Mansion1 = { "mansionWait1" },
    Mansion2 = { "mansionWait2" },
    MarineFortress = { "marineFortressWait1", "marineFortressWait2" },
    NorthPole1 = { "northPoleWait1" },
    NorthPole2 = { "northPoleWait2" },
    Peanut1 = { "peanutWait" },
    Peanut2 = { "peanutWait" },
    PirateStarter1 = { "pirateStarterWait" },
    PirateVillage1 = { "pirateVillageWait1" },
    PirateVillage2 = { "pirateVillageWait2" },
    Port1 = { "portWait1a", "portWait1b" },
    Port2 = { "portWait2a", "portWait2b" },
    PrisonIsland1 = { "prisonWait1" },
    PrisonIsland2 = { "prisonWait2" },
    RoseKingdom1 = { "roseKingdomWait1", "roseKingdomWait2" },
    RoseKingdom2 = { "roseKingdomWait3", "roseKingdomWait4" },
    Sea1First = { "sea1FirstWait" },
    SkyIsland1 = { "sky1Wait1" },
    SkyIsland2 = { "sky1Wait2" },
    SkyIsland3 = { "sky3Wait" },
    SkyIsland4 = { "sky4Wait" },
    SkyIsland5 = { "sky5Wait1" },
    SkyIsland6 = { "sky5Wait2" },
    Snow1 = { "snowWait1" },
    Snow2 = { "snowWait2" },
    Submerged1 = { "Submerged1Spot" },
    Submerged2 = { "Submerged2Spot" },
    Submerged3 = { "Submerged3Spot" },
    Submerged4 = { "Submerged4Spot" },
    Submerged5 = { "Submerged5Spot" },
    Tiki1Quest1 = { "tiki1Wait" },
    Tiki1Quest2 = { "tiki1Wait2" },
    Tiki2Quest1 = { "tiki2Wait" },
    Tiki2Quest2 = { "tiki2Wait" },
    Tiki3Quest1 = { "tiki3Wait1" },
    Tiki3Quest2 = { "tiki3Wait2" },
    TurtleCenter1 = { "turtleCenterWait1" },
    TurtleCenter2 = { "turtleCenterWait2" },
    TurtleEntrance1 = { "turtleEntranceWait" },
    TurtleEntrance2 = { "turtleEntranceWait" },
    UnderWaterIsland1 = { "underwaterWait1" },
    UnderWaterIsland2 = { "underwaterWait2" },
    Wano1 = { "wanoWait1" },
    Wano2 = { "wanoWait2" },
    WinterCastle1 = { "winterCastleWait1" },
    WinterCastle2 = { "winterCastleWait2" },
    WinterIsland1 = { "winterWait1" },
    WinterIsland2 = { "winterWait2" },
}

local QuestGiver = { -- key = { giverKey, questIndex }
    CakeLand1 = { "CakeQuest1", 1 },
    CakeLand2 = { "CakeQuest1", 2 },
    CakeLand3 = { "CakeQuest2", 1 },
    CakeLand4 = { "CakeQuest2", 2 },
    Chocolate1 = { "ChocQuest1", 1 },
    Chocolate2 = { "ChocQuest1", 2 },
    Chocolate3 = { "ChocQuest2", 1 },
    Chocolate4 = { "ChocQuest2", 2 },
    ColdSide1 = { "IceSideQuest", 1 },
    ColdSide2 = { "IceSideQuest", 2 },
    ColosseumIsland1 = { "ColosseumQuest", 1 },
    ColosseumIsland2 = { "ColosseumQuest", 2 },
    DesertIsland1 = { "DesertQuest", 1 },
    DesertIsland2 = { "DesertQuest", 2 },
    Factory1 = { "Area2Quest", 1 },
    Factory2 = { "Area2Quest", 2 },
    FountainIsland1 = { "FountainQuest", 1 },
    FountainIsland2 = { "FountainQuest", 2 },
    Graveyard1 = { "ZombieQuest", 1 },
    Graveyard2 = { "ZombieQuest", 2 },
    GreatTree1 = { "MarineTreeIsland", 1 },
    GreatTree2 = { "MarineTreeIsland", 2 },
    GreenZone1 = { "MarineQuest3", 1 },
    GreenZone2 = { "MarineQuest3", 2 },
    HauntedCastle1 = { "HauntedQuest1", 1 },
    HauntedCastle2 = { "HauntedQuest1", 2 },
    HauntedCastle3 = { "HauntedQuest2", 1 },
    HauntedCastle4 = { "HauntedQuest2", 2 },
    HauntedShip1 = { "ShipQuest1", 1 },
    HauntedShip2 = { "ShipQuest1", 2 },
    HauntedShip3 = { "ShipQuest2", 1 },
    HauntedShip4 = { "ShipQuest2", 2 },
    HotSide1 = { "FireSideQuest", 1 },
    HotSide2 = { "FireSideQuest", 2 },
    Hydra1 = { "DragonCrewQuest", 1 },
    Hydra2 = { "DragonCrewQuest", 2 },
    Hydra3 = { "VenomCrewQuest", 1 },
    Hydra4 = { "VenomCrewQuest", 2 },
    IceCream1 = { "IceCreamIslandQuest", 1 },
    IceCream2 = { "IceCreamIslandQuest", 2 },
    Jungle1 = { "JungleQuest", 1 },
    Jungle2 = { "JungleQuest", 2 },
    MagmaIsland1 = { "MagmaQuest", 1 },
    MagmaIsland2 = { "MagmaQuest", 2 },
    Mansion1 = { "DeepForestIsland", 1 },
    Mansion2 = { "DeepForestIsland", 2 },
    MarineFortress = { "MarineQuest2", 1 },
    NorthPole1 = { "CandyQuest1", 1 },
    NorthPole2 = { "CandyQuest1", 2 },
    Peanut1 = { "NutsIslandQuest", 1 },
    Peanut2 = { "NutsIslandQuest", 2 },
    PirateStarter1 = { "BanditQuest1", 1 },
    PirateVillage1 = { "BuggyQuest1", 1 },
    PirateVillage2 = { "BuggyQuest1", 2 },
    Port1 = { "PiratePortQuest", 1 },
    Port2 = { "PiratePortQuest", 2 },
    PrisonIsland1 = { "PrisonerQuest", 1 },
    PrisonIsland2 = { "PrisonerQuest", 2 },
    RoseKingdom1 = { "Area1Quest", 1 },
    RoseKingdom2 = { "Area1Quest", 2 },
    Sea1First = { "MarineQuest", 1 },
    SkyIsland1 = { "SkyQuest", 1 },
    SkyIsland2 = { "SkyQuest", 2 },
    SkyIsland3 = { "SkyExp1Quest", 1 },
    SkyIsland4 = { "SkyExp1Quest", 2 },
    SkyIsland5 = { "SkyExp2Quest", 1 },
    SkyIsland6 = { "SkyExp2Quest", 2 },
    Snow1 = { "SnowMountainQuest", 1 },
    Snow2 = { "SnowMountainQuest", 2 },
    Submerged1 = { "SubmergedQuest1", 1 },
    Submerged2 = { "SubmergedQuest1", 2 },
    Submerged3 = { "SubmergedQuest2", 1 },
    Submerged4 = { "SubmergedQuest2", 2 },
    Submerged5 = { "SubmergedQuest3", 2 },
    Tiki1Quest1 = { "TikiQuest1", 1 },
    Tiki1Quest2 = { "TikiQuest1", 2 },
    Tiki2Quest1 = { "TikiQuest2", 1 },
    Tiki2Quest2 = { "TikiQuest2", 2 },
    Tiki3Quest1 = { "TikiQuest3", 1 },
    Tiki3Quest2 = { "TikiQuest3", 2 },
    TurtleCenter1 = { "DeepForestIsland2", 1 },
    TurtleCenter2 = { "DeepForestIsland2", 2 },
    TurtleEntrance1 = { "DeepForestIsland3", 1 },
    TurtleEntrance2 = { "DeepForestIsland3", 2 },
    UnderWaterIsland1 = { "FishmanQuest", 1 },
    UnderWaterIsland2 = { "FishmanQuest", 2 },
    Wano1 = { "ForgottenQuest", 1 },
    Wano2 = { "ForgottenQuest", 2 },
    WinterCastle1 = { "FrostQuest", 1 },
    WinterCastle2 = { "FrostQuest", 2 },
    WinterIsland1 = { "SnowQuest", 1 },
    WinterIsland2 = { "SnowQuest", 2 },
}

local QuestMob = { -- key = { enemy name, kills needed }
    CakeLand1 = { "Cookie Crafter", 8 },
    CakeLand2 = { "Cake Guard", 8 },
    CakeLand3 = { "Baking Staff", 8 },
    CakeLand4 = { "Head Baker", 8 },
    Chocolate1 = { "Cocoa Warrior", 8 },
    Chocolate2 = { "Chocolate Bar Battler", 8 },
    Chocolate3 = { "Sweet Thief", 8 },
    Chocolate4 = { "Candy Rebel", 8 },
    ColdSide1 = { "Lab Subordinate", 8 },
    ColdSide2 = { "Horned Warrior", 9 },
    ColosseumIsland1 = { "Toga Warrior", 7 },
    ColosseumIsland2 = { "Gladiator", 8 },
    DesertIsland1 = { "Desert Bandit", 8 },
    DesertIsland2 = { "Desert Officer", 6 },
    Factory1 = { "Swan Pirate", 8 },
    Factory2 = { "Factory Staff", 8 },
    FountainIsland1 = { "Galley Pirate", 8 },
    FountainIsland2 = { "Galley Captain", 9 },
    Graveyard1 = { "Zombie", 8 },
    Graveyard2 = { "Vampire", 8 },
    GreatTree1 = { "Marine Commodore", 8 },
    GreatTree2 = { "Marine Rear Admiral", 8 },
    GreenZone1 = { "Marine Lieutenant", 8 },
    GreenZone2 = { "Marine Captain", 9 },
    HauntedCastle1 = { "Reborn Skeleton", 8 },
    HauntedCastle2 = { "Living Zombie", 8 },
    HauntedCastle3 = { "Demonic Soul", 8 },
    HauntedCastle4 = { "Posessed Mummy", 8 },
    HauntedShip1 = { "Ship Deckhand", 8 },
    HauntedShip2 = { "Ship Engineer", 8 },
    HauntedShip3 = { "Ship Steward", 8 },
    HauntedShip4 = { "Ship Officer", 8 },
    HotSide1 = { "Magma Ninja", 8 },
    HotSide2 = { "Lava Pirate", 8 },
    Hydra1 = { "Dragon Crew Warrior", 8 },
    Hydra2 = { "Dragon Crew Archer", 8 },
    Hydra3 = { "Hydra Enforcer", 8 },
    Hydra4 = { "Venomous Assailant", 8 },
    IceCream1 = { "Ice Cream Chef", 8 },
    IceCream2 = { "Ice Cream Commander", 8 },
    Jungle1 = { "Monkey", 6 },
    Jungle2 = { "Gorilla", 8 },
    MagmaIsland1 = { "Military Soldier", 7 },
    MagmaIsland2 = { "Military Spy", 8 },
    Mansion1 = { "Forest Pirate", 8 },
    Mansion2 = { "Mythological Pirate", 8 },
    MarineFortress = { "Chief Petty Officer", 8 },
    NorthPole1 = { "Candy Pirate", 8 },
    NorthPole2 = { "Snow Demon", 8 },
    Peanut1 = { "Peanut Scout", 8 },
    Peanut2 = { "Peanut President", 8 },
    PirateStarter1 = { "Bandit", 5 },
    PirateVillage1 = { "Pirate", 8 },
    PirateVillage2 = { "Brute", 8 },
    Port1 = { "Pirate Millionaire", 8 },
    Port2 = { "Pistol Billionaire", 8 },
    PrisonIsland1 = { "Prisoner", 8 },
    PrisonIsland2 = { "Dangerous Prisoner", 8 },
    RoseKingdom1 = { "Raider", 8 },
    RoseKingdom2 = { "Mercenary", 8 },
    Sea1First = { "Trainee", 5 },
    SkyIsland1 = { "Sky Bandit", 7 },
    SkyIsland2 = { "Dark Master", 8 },
    SkyIsland3 = { "God's Guard", 7 },
    SkyIsland4 = { "Shanda", 9 },
    SkyIsland5 = { "Royal Squad", 8 },
    SkyIsland6 = { "Royal Soldier", 8 },
    Snow1 = { "Snow Trooper", 8 },
    Snow2 = { "Winter Warrior", 9 },
    Submerged1 = { "Reef Bandit", 8 },
    Submerged2 = { "Coral Pirate", 8 },
    Submerged3 = { "Sea Chanter", 8 },
    Submerged4 = { "Ocean Prophet", 8 },
    Submerged5 = { "Grand Devotee", 8 },
    Tiki1Quest1 = { "Isle Outlaw", 8 },
    Tiki1Quest2 = { "Island Boy", 8 },
    Tiki2Quest1 = { "Sun-kissed Warrior", 8 },
    Tiki2Quest2 = { "Isle Champion", 8 },
    Tiki3Quest1 = { "Serpent Hunter", 8 },
    Tiki3Quest2 = { "Skull Slayer", 8 },
    TurtleCenter1 = { "Jungle Pirate", 8 },
    TurtleCenter2 = { "Musketeer Pirate", 8 },
    TurtleEntrance1 = { "Fishman Raider", 8 },
    TurtleEntrance2 = { "Fishman Captain", 8 },
    UnderWaterIsland1 = { "Fishman Warrior", 8 },
    UnderWaterIsland2 = { "Fishman Commando", 7 },
    Wano1 = { "Sea Soldier", 8 },
    Wano2 = { "Water Fighter", 8 },
    WinterCastle1 = { "Arctic Warrior", 8 },
    WinterCastle2 = { "Snow Lurker", 9 },
    WinterIsland1 = { "Snow Bandit", 7 },
    WinterIsland2 = { "Snowman", 8 },
}

local LevelRanges = {
    [1] = {
        { 1, 10, "Sea1First" },
        { 10, 15, "Jungle1" },
        { 15, 30, "Jungle2" },
        { 30, 40, "PirateVillage1" },
        { 40, 60, "PirateVillage2" },
        { 60, 75, "DesertIsland1" },
        { 75, 90, "DesertIsland2" },
        { 90, 100, "WinterIsland1" },
        { 100, 120, "WinterIsland2" },
        { 120, 150, "MarineFortress" },
        { 150, 175, "SkyIsland1" },
        { 175, 190, "SkyIsland2" },
        { 190, 210, "PrisonIsland1" },
        { 210, 250, "PrisonIsland2" },
        { 250, 275, "ColosseumIsland1" },
        { 275, 300, "ColosseumIsland2" },
        { 300, 325, "MagmaIsland1" },
        { 325, 375, "MagmaIsland2" },
        { 375, 400, "UnderWaterIsland1" },
        { 400, 450, "UnderWaterIsland2" },
        { 450, 475, "SkyIsland3" },
        { 475, 525, "SkyIsland4" },
        { 525, 550, "SkyIsland5" },
        { 550, 625, "SkyIsland6" },
        { 625, 650, "FountainIsland1" },
        { 650, 700, "FountainIsland2" },
    },
    [2] = {
        { 700, 725, "RoseKingdom1" },
        { 725, 775, "RoseKingdom2" },
        { 775, 800, "Factory1" },
        { 800, 875, "Factory2" },
        { 875, 900, "GreenZone1" },
        { 900, 950, "GreenZone2" },
        { 950, 975, "Graveyard1" },
        { 975, 1000, "Graveyard2" },
        { 1000, 1050, "Snow1" },
        { 1050, 1100, "Snow2" },
        { 1100, 1125, "ColdSide1" },
        { 1125, 1175, "ColdSide2" },
        { 1175, 1200, "HotSide1" },
        { 1200, 1250, "HotSide2" },
        { 1250, 1275, "HauntedShip1" },
        { 1275, 1300, "HauntedShip2" },
        { 1300, 1325, "HauntedShip3" },
        { 1325, 1350, "HauntedShip4" },
        { 1350, 1375, "WinterCastle1" },
        { 1375, 1425, "WinterCastle2" },
        { 1425, 1450, "Wano1" },
        { 1450, 1500, "Wano2" },
    },
    [3] = {
        { 1500, 1525, "Port1" },
        { 1525, 1575, "Port2" },
        { 1575, 1600, "Hydra1" },
        { 1600, 1625, "Hydra2" },
        { 1625, 1650, "Hydra3" },
        { 1650, 1700, "Hydra4" },
        { 1700, 1725, "GreatTree1" },
        { 1725, 1775, "GreatTree2" },
        { 1775, 1800, "TurtleEntrance1" },
        { 1800, 1825, "TurtleEntrance2" },
        { 1825, 1850, "Mansion1" },
        { 1850, 1900, "Mansion2" },
        { 1900, 1925, "TurtleCenter1" },
        { 1925, 1975, "TurtleCenter2" },
        { 1975, 2000, "HauntedCastle1" },
        { 2000, 2025, "HauntedCastle2" },
        { 2025, 2050, "HauntedCastle3" },
        { 2050, 2075, "HauntedCastle4" },
        { 2075, 2100, "Peanut1" },
        { 2100, 2125, "Peanut2" },
        { 2125, 2150, "IceCream1" },
        { 2150, 2200, "IceCream2" },
        { 2200, 2225, "CakeLand1" },
        { 2225, 2250, "CakeLand2" },
        { 2250, 2275, "CakeLand3" },
        { 2275, 2300, "CakeLand4" },
        { 2300, 2325, "Chocolate1" },
        { 2325, 2350, "Chocolate2" },
        { 2350, 2375, "Chocolate3" },
        { 2375, 2400, "Chocolate4" },
        { 2400, 2425, "NorthPole1" },
        { 2425, 2450, "NorthPole2" },
        { 2450, 2475, "Tiki1Quest1" },
        { 2475, 2500, "Tiki1Quest2" },
        { 2500, 2525, "Tiki2Quest1" },
        { 2525, 2550, "Tiki2Quest2" },
        { 2550, 2575, "Tiki3Quest1" },
        { 2575, 2600, "Tiki3Quest2" },
        { 2600, 2625, "Submerged1" },
        { 2625, 2650, "Submerged2" },
        { 2650, 2675, "Submerged3" },
        { 2675, 2700, "Submerged4" },
        { 2700, 99999, "Submerged5" },
    },
}

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

local function clock() return os.clock() end

local function warnThrottled(tag, message, interval)
    local now = clock()
    local last = S.warnAt[tag]
    if last and now - last < (interval or 10) then return end
    S.warnAt[tag] = now
    warn("[RYAN MODS] " .. tostring(message))
end

local function robloxFocused()
    if type(isrbxactive) ~= "function" then return true end
    local ok, active = pcall(isrbxactive)
    return not (ok and active == false)
end

local function instKey(inst)
    local ok, address = pcall(function() return inst.Address end)
    if ok and address and address ~= 0 then return tostring(address) end
    return tostring(inst)
end

local function readLevel()
    local ok, value = pcall(function() return LocalPlayer.Data.Level.Value end)
    if ok and type(value) == "number" and value > 0 then return value end
    local okGui, text = pcall(function() return LocalPlayer.PlayerGui.Main.Level.Text end)
    if okGui and type(text) == "string" then
        local parsed = tonumber(string.match(text, "%d+"))
        if parsed and parsed > 0 then return parsed end
    end
    return nil
end

local function detectSea()
    local sea = SEA_PLACES[game.PlaceId]
    if sea then return sea end
    local lv = readLevel() or 1
    if lv >= 1500 then return 3 elseif lv >= 700 then return 2 else return 1 end
end

local function getChar()
    local char = LocalPlayer.Character
    if char and char.Parent then return char end
    return nil
end

local function getRoot()
    local char = getChar()
    if not char then return nil, nil, nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if root and hum and hum.Health > 0 then return root, hum, char end
    return nil, hum, char
end

local function normFaction(value)
    local s = string.lower(tostring(value or ""))
    if string.find(s, "marine", 1, true) then return "marine" end
    if string.find(s, "pirate", 1, true) then return "pirate" end
    return nil
end

local function detectTeam()
    local okTeam, team = pcall(function() return LocalPlayer.Team end)
    if okTeam and team then
        local name = normFaction(type(team) == "string" and team or (team.Name or team))
        if name then return name end
    end
    local okColor, tc = pcall(function() return LocalPlayer.TeamColor end)
    if okColor and tc then
        local name = normFaction(type(tc) == "string" and tc or (tc.Name or tc))
        if name then return name end
    end
    local okAttr, attr = pcall(function()
        return LocalPlayer:GetAttribute("Team") or LocalPlayer:GetAttribute("Faction") or LocalPlayer:GetAttribute("TeamName")
    end)
    if okAttr then
        local name = normFaction(attr)
        if name then return name end
    end
    local okChild, ct = pcall(function() return LocalPlayer:FindFirstChild("Team") end)
    if okChild and ct then
        local name = normFaction(ct.Value or ct.Name or ct)
        if name then return name end
    end
    return nil
end

local function currentFaction()
    if S.factionMode == "pirate" or S.factionMode == "marine" then return S.factionMode end
    local detected = detectTeam()
    if detected then return detected end
    local root = getRoot()
    if root and Pos then
        local p = root.Position
        if Pos.pirateStarter and (p - Pos.pirateStarter).Magnitude < 900 then return "pirate" end
        if Pos.sea1First and (p - Pos.sea1First).Magnitude < 900 then return "marine" end
    end
    return nil
end

-- Anti-scan GUI protection ------------------------------------------------
local function protectInstance(inst)
    if not inst then return end
    pcall(function() if type(protect_gui) == "function" then protect_gui(inst) end end)
    pcall(function() if syn and type(syn.protect_gui) == "function" then syn.protect_gui(inst) end end)
    pcall(function() if type(gethui) == "function" then local h = gethui(); if h then inst.Parent = h end end end)
end

-- ---------------------------------------------------------------------------
-- Movement: direct root placement, noclip while travelling, no physics fling
-- ---------------------------------------------------------------------------

local collideSaved = {}
local rotCache = { key = nil, rot = nil, at = -1e9 }

local function lockedRot(root)
    local key = instKey(root)
    local now = clock()
    if rotCache.key ~= key or now - rotCache.at > 1 then
        local ok, rx, ry, rz = pcall(function() return root.CFrame:ToEulerAnglesXYZ() end)
        if ok then rotCache.rot = CFrame.Angles(rx, ry, rz) end
        rotCache.key = key
    end
    rotCache.at = now
    return rotCache.rot
end

local function placeRoot(root, pos, rot)
    if S.quiet or not root or not root.Parent then return false end
    local rotation = rot or lockedRot(root)
    local ok = pcall(function() root.CFrame = CFrame.new(pos) * rotation end)
    if not ok then pcall(function() root.Position = pos end) end
    pcall(function() root.Velocity = Vector3.new(0, 0, 0) end)
    pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
    return true
end

local function noclip(on)
    local char = getChar()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if on then
                if collideSaved[part] == nil then collideSaved[part] = part.CanCollide end
                pcall(function() part.CanCollide = false end)
            else
                local original = collideSaved[part]
                if original ~= nil then pcall(function() part.CanCollide = original end) end
                collideSaved[part] = nil
            end
        end
    end
    if not on then table.clear(collideSaved) end
end

local function tweenTo(targetPos, speed, keepFn)
    if not targetPos then return false end
    local root, _, char = getRoot()
    if not root then return false end
    local check = keepFn or function() return S.running end
    if S.instantTp then
        if not check() then return false end
        placeRoot(root, targetPos)
        return true
    end
    noclip(true)
    local started = clock()
    local arrived = false
    while S.running and not S.quiet do
        local root2, _, char2 = getRoot()
        if not root2 or char2 ~= char then break end
        if not check() then break end
        local cur = root2.Position
        local delta = targetPos - cur
        local dist = delta.Magnitude
        if dist <= 2 then arrived = true; break end
        local step = math.min(dist, (speed or S.speed) * (1 / 60))
        placeRoot(root2, cur + delta.Unit * step)
        task.wait(1 / 60)
        if clock() - started > 20 then break end
    end
    noclip(false)
    return arrived
end

local function holdAt(pos, seconds, keepFn)
    local deadline = clock() + (seconds or 0.3)
    repeat
        if S.quiet or (keepFn and not keepFn()) then break end
        local root = getRoot()
        if root and pos then placeRoot(root, pos) end
        task.wait(1 / 60)
    until clock() >= deadline
end

-- ---------------------------------------------------------------------------
-- Remotes
-- ---------------------------------------------------------------------------

local function getCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_") or nil
end

-- CommF_ invoke with a short quiet window around it: no root writes and no
-- other remote while the invoke is pending (the StartQuest crash mitigation
-- found in Oct 2026 on some executors).
local function quietInvoke(...)
    local remote = getCommF()
    if not remote then return false, "CommF_ missing" end
    local untilAt = clock() + 5
    while S.invokeBusy and clock() < untilAt do task.wait(0.05) end
    if S.invokeBusy then return false, "another invoke is pending" end
    S.invokeBusy = true
    S.quiet = true
    task.wait(0.25)
    local args = table.pack(...)
    local ok, result = pcall(function()
        return remote:InvokeServer(table.unpack(args, 1, args.n))
    end)
    task.wait(0.25)
    S.quiet = false
    S.invokeBusy = false
    if not ok then return false, result end
    return true, result
end

-- ---------------------------------------------------------------------------
-- Remote M1 (Modules.Net RE/RegisterAttack + RE/RegisterHit)
-- Wire shape differs between game patches, so three profiles rotate when a
-- target takes no damage for 2.5s.
-- ---------------------------------------------------------------------------

local M1 = {
    profile = 1,
    profiles = {
        { name = "axonic", attackLen = 0.0001, sendCombo = false, session = false, allParts = true, primaryInExtras = false },
        { name = "client", attackLen = 0.5, sendCombo = true, session = true, allParts = false, primaryInExtras = false },
        { name = "legacy", attackLen = 0.5, sendCombo = false, session = false, allParts = false, primaryInExtras = true },
    },
    hitParts = { "Head", "UpperTorso", "LowerTorso", "LeftLowerLeg", "RightLowerLeg", "LeftUpperArm", "RightUpperArm", "ModelHitbox" },
    maxDist = 60,
    maxExtra = 9,
    combo = 0, comboLen = 3, comboReset = 0.75,
    lastSwing = 0, lastFire = 0, lastProfileSwitch = 0,
    regAttack = nil, regHit = nil,
    sessionId = "32501259",
}

local function ensureNet()
    if M1.regAttack and M1.regHit then return true end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if not net then return false end
    M1.regAttack = M1.regAttack or net:FindFirstChild("RE/RegisterAttack") or net:FindFirstChild("RegisterAttack")
    M1.regHit = M1.regHit or net:FindFirstChild("RE/RegisterHit") or net:FindFirstChild("RegisterHit")
    return M1.regAttack ~= nil and M1.regHit ~= nil
end

local function enemyAlive(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function enemyHitPart(model)
    for _, name in ipairs(M1.hitParts) do
        local part = model:FindFirstChild(name)
        if part and part:IsA("BasePart") then return part end
    end
    local root = model:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

local function combatRange()
    if S.hitboxExpand then
        return math.max(M1.maxDist, (tonumber(S.hitboxSize) or 35) + 80)
    end
    return M1.maxDist
end

local function collectHits(target, prof)
    local root = getRoot()
    if not root then return nil, {}, nil end
    local myPos = root.Position
    local maxDist = combatRange()
    local maxExtra = S.hitboxExpand and 18 or M1.maxExtra
    local function inRange(part)
        local ok, pos = pcall(function() return part.Position end)
        return ok and pos and (pos - myPos).Magnitude <= maxDist
    end

    local primary, primaryModel = nil, nil
    if target and enemyAlive(target) then
        local part = enemyHitPart(target)
        if part and inRange(part) then primary, primaryModel = part, target end
    end
    local enemies = {}
    local folder = Workspace:FindFirstChild("Enemies")
    if folder then
        for _, enemy in ipairs(folder:GetChildren()) do
            if enemyAlive(enemy) then enemies[#enemies + 1] = enemy end
        end
    end
    if not primary then
        for _, enemy in ipairs(enemies) do
            local part = enemyHitPart(enemy)
            if part and inRange(part) then primary, primaryModel = part, enemy; break end
        end
    end
    if not primary then return nil, {}, nil end

    local extras = {}
    if prof.allParts then
        for _, enemy in ipairs(enemies) do
            for _, part in ipairs(enemy:GetChildren()) do
                if part:IsA("BasePart") and inRange(part) then
                    extras[#extras + 1] = { enemy, part }
                    if #extras >= 60 then break end
                end
            end
            if #extras >= 60 then break end
        end
    else
        for _, enemy in ipairs(enemies) do
            if #extras >= maxExtra then break end
            if enemy ~= primaryModel then
                local part = enemyHitPart(enemy)
                if part and inRange(part) then extras[#extras + 1] = { enemy, part } end
            end
        end
        if prof.primaryInExtras then
            table.insert(extras, 1, { primaryModel, primary })
        end
    end
    return primary, extras, primaryModel
end

local function remoteSwing(target, forceFast)
    if S.invokeBusy then return false end
    local now = clock()
    local rate = S.attackRate
    if S.superAttack then rate = 130
    elseif S.fastAttack or forceFast then rate = 55
    elseif S.killAura then rate = 22 end
    if now - M1.lastFire < 1 / math.max(2, rate) then return false end
    if not ensureNet() then
        warnThrottled("net", "Modules.Net attack remotes not found; using click fallback", 20)
        return false
    end
    local prof = M1.profiles[M1.profile]
    local primary, extras = collectHits(target, prof)
    if not primary then return false end
    M1.lastFire = now
    if now - M1.lastSwing > M1.comboReset then M1.combo = 0 end
    M1.combo = M1.combo % M1.comboLen + 1
    M1.lastSwing = now
    local reps = S.superAttack and 2 or 1
    local okHit = true
    for _ = 1, reps do
        if not primary.Parent then break end
        local fresh = {}
        for _, pair in ipairs(extras) do
            if pair[1] and pair[2] and pair[2].Parent then fresh[#fresh + 1] = pair end
        end
        local okOne = pcall(function()
            if prof.sendCombo then
                M1.regAttack:FireServer(prof.attackLen, M1.combo)
            else
                M1.regAttack:FireServer(prof.attackLen)
            end
            if prof.session then
                M1.regHit:FireServer(primary, fresh, nil, M1.sessionId)
            else
                M1.regHit:FireServer(primary, fresh)
            end
        end)
        okHit = okHit and okOne
    end
    return okHit
end

local function boostCombatFramework()
    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    if not scripts then return end
    local candidates = { "CombatFramework", "CombatFrameworkClient", "CombatFrameworkRework" }
    for _, modName in ipairs(candidates) do
        local module = scripts:FindFirstChild(modName)
        if module then
            pcall(function()
                local cf = require(module)
                local controller = cf and (cf.activeController or (cf.controllers and cf.controllers[1]))
                if not controller then return end
                local nowTick = tick and tick() or clock()
                controller.attacking = false
                controller.blocking = false
                controller.timeToNextAttack = nowTick - 1
                controller.timeToNextBlock = nowTick - 1
                controller.increment = S.superAttack and 5 or 3
                controller.hitboxMagnitude = S.hitboxExpand and math.max(150, (tonumber(S.hitboxSize) or 35) * 4) or 120
                if controller.attackType ~= nil then controller.attackType = 1 end
                if type(controller.attack) == "function" then
                    pcall(controller.attack, controller)
                end
            end)
            return
        end
    end
end

local function clickAttack()
    if S.fastAttack then boostCombatFramework() end
    if type(mouse1click) == "function" and robloxFocused() then
        pcall(mouse1click)
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function makeHeadExpander(model)
    local state = { head = nil, size = nil, collide = nil, nextAt = 0 }
    local ok, head = pcall(function() return model:FindFirstChild("Head") end)
    if ok and head then
        state.head = head
        pcall(function() state.size = head.Size; state.collide = head.CanCollide end)
    end
    function state.apply()
        if not enemyAlive(model) then return end
        local now = clock()
        if now < state.nextAt then return end
        state.nextAt = now + 0.25
        local current = model:FindFirstChild("Head")
        if current then
            pcall(function()
                current.Size = Vector3.new(50, 50, 50)
                current.CanCollide = false
            end)
        end
    end
    function state.restore()
        local target = state.head
        if target and state.size and enemyAlive(model) then
            pcall(function()
                target.Size = state.size
                target.CanCollide = state.collide
            end)
        end
    end
    return state
end

-- ---------------------------------------------------------------------------
-- Weapon equip (remote M1 needs a held tool)
-- ---------------------------------------------------------------------------

local MELEE_STYLES = {
    ["combat"] = true, ["dark step"] = true, ["black leg"] = true, ["electric"] = true,
    ["water kung fu"] = true, ["dragon breath"] = true, ["superhuman"] = true,
    ["death step"] = true, ["sharkman karate"] = true, ["electric claw"] = true,
    ["dragon talon"] = true, ["godhuman"] = true, ["sanguine art"] = true,
}

local function isMeleeTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if MELEE_STYLES[string.lower(tool.Name)] then return true end
    local category = tostring(tool:GetAttribute("WeaponType") or tool.ToolTip or ""):lower()
    return category == "melee" or category == "fighting style"
end

local function ensureWeapon()
    local char, hum = getChar(), nil
    if not char then return false end
    hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local held = char:FindFirstChildOfClass("Tool")
    if isMeleeTool(held) then return true end
    local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not bag then return held ~= nil end
    local choice, fallback
    for _, tool in ipairs(bag:GetChildren()) do
        if tool:IsA("Tool") then
            if string.lower(tool.Name) == "combat" and isMeleeTool(tool) then
                choice = tool
                break
            end
            if isMeleeTool(tool) then choice = choice or tool else fallback = fallback or tool end
        end
    end
    choice = choice or fallback
    if choice then pcall(function() hum:EquipTool(choice) end) end
    return char:FindFirstChildOfClass("Tool") ~= nil
end

-- ---------------------------------------------------------------------------
-- Quest tracker (current game: PlayerGui.TrackedQuestFrame, React)
-- ---------------------------------------------------------------------------

local function trackerFrame()
    local ok, pg = pcall(function() return LocalPlayer:FindFirstChild("PlayerGui") end)
    if not ok or not pg then return nil end
    return pg:FindFirstChild("TrackedQuestFrame")
end

local function trackerTexts()
    local frame = trackerFrame()
    if not frame then return nil end
    local ok, descendants = pcall(function() return frame:GetDescendants() end)
    if not ok or not descendants then return nil end
    local texts = {}
    for _, obj in ipairs(descendants) do
        local okText, text = pcall(function() return obj.Text end)
        if okText and type(text) == "string" and text ~= "" then texts[#texts + 1] = text end
    end
    return texts
end

local function trackerProgress()
    local texts = trackerTexts()
    if not texts then return nil end
    for _, text in ipairs(texts) do
        local k, n = string.match(text, "(%d+)%s*/%s*(%d+)")
        if k and n then return tonumber(k), tonumber(n) end
    end
    return nil
end

-- true: tracker shows this mob, false: tracker shows a different quest,
-- nil: no tracker or unreadable.
local TRACKER_ALIASES = {
    monkey = { "khỉ", "khi" },
    bandit = { "kẻ cướp", "ke cuop", "cướp" },
    pirate = { "hải tặc", "hai tac", "cướp biển" },
    brute = { "vũ phu", "vu phu" },
    gorilla = { "khỉ đột", "khi dot" },
    zombie = { "thây ma", "thay ma" },
}

local function trackerLineHasProgress(low)
    return low:find("%d+%s*/%s*%d+") ~= nil
end

local function trackerMatchesMob(mob)
    local texts = trackerTexts()
    if not texts then return nil end
    local target = string.lower(mob)
    local aliases = TRACKER_ALIASES[target] or {}
    local sawEnglishObjective = false
    for _, text in ipairs(texts) do
        local low = string.lower(string.match(text, "^%s*(.-)%s*$") or text)
        local isObjective = string.find(low, "^defeat%s") ~= nil
            or string.find(low, "bại", 1, true) ~= nil
            or trackerLineHasProgress(low)
        if string.find(low, "^defeat%s") then sawEnglishObjective = true end
        if low == target then return true end
        if string.find(low, target, 1, true) then return true end
        if isObjective then
            for _, alias in ipairs(aliases) do
                if string.find(low, alias, 1, true) then return true end
            end
        end
    end
    if sawEnglishObjective then return false end
    return nil
end

-- ---------------------------------------------------------------------------
-- Quest data lookups
-- ---------------------------------------------------------------------------

local function selectQuestKey(sea, level, team)
    local list = LevelRanges[sea]
    if not list then return nil end
    if sea == 1 and level < 10 then
        local faction = team or currentFaction()
        if faction == "pirate" and QuestMob.PirateStarter1 then return "PirateStarter1" end
        if faction == "marine" and QuestMob.Sea1First then return "Sea1First" end
        -- Unknown faction: use the legacy Marine starter only as last resort.
        if QuestMob.Sea1First then return "Sea1First" end
    end
    for _, row in ipairs(list) do
        if level >= row[1] and level < row[2] and QuestMob[row[3]] then return row[3] end
    end
    for i = #list, 1, -1 do
        if QuestMob[list[i][3]] then return list[i][3] end
    end
    return nil
end

local function pickSpot(list)
    if not list or #list == 0 then return nil end
    if #list == 1 then return Pos[list[1]] end
    local idx = S.spotPick[list[1]] or math.random(1, #list)
    S.spotPick[list[1]] = idx
    return Pos[list[idx]]
end

local function giverPos(key)
    return pickSpot(GiverSpots[key]) or pickSpot(FarmSpots[key])
end

local function farmPos(key)
    return pickSpot(FarmSpots[key]) or pickSpot(GiverSpots[key])
end

local function validPos(pos)
    if type(pos) ~= "table" and typeof and typeof(pos) ~= "Vector3" then return false end
    if not pos or type(pos.X) ~= "number" then return false end
    if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then return false end
    local ax, ay, az = math.abs(pos.X), math.abs(pos.Y), math.abs(pos.Z)
    if ax + ay + az < 1 then return false end
    if ax > 100000 or ay > 100000 or az > 100000 then return false end
    return true
end

local function enemyNameMatches(enemyName, mob)
    local name = string.lower(tostring(enemyName or ""))
    local target = string.lower(tostring(mob or ""))
    if target == "" then return true end
    if name == target then return true end
    local n = #target
    if string.sub(name, 1, n + 2) == target .. " [" then return true end
    if string.sub(name, 1, n + 2) == target .. " (" then return true end
    return false
end

-- Scan every enemy model in Workspace.Enemies, keep only living ones with a
-- usable HumanoidRootPart position, sorted nearest-first. Dead, missing and
-- stale/zeroed models are skipped.
local function scanLivingEnemies(mob)
    local folder = Workspace:FindFirstChild("Enemies")
    if not folder then return {} end
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local list = {}
    for _, enemy in ipairs(folder:GetChildren()) do
        if enemy:IsA("Model") and enemyAlive(enemy) then
            local hrp = enemy:FindFirstChild("HumanoidRootPart")
            local okPos, pos = pcall(function() return hrp and hrp.Position end)
            if hrp and okPos and validPos(pos) and (mob == nil or enemyNameMatches(enemy.Name, mob)) then
                list[#list + 1] = { model = enemy, dist = (pos - myPos).Magnitude, pos = pos }
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

local function nearestEnemy(mob)
    local list = scanLivingEnemies(mob)
    return list[1] and list[1].model or nil
end

-- Live spawn anchor from Workspace._WorldOrigin.EnemySpawns, used when no
-- enemy is spawned yet so the character waits at the real spawn area instead
-- of a stale hard-coded coordinate.
local function spawnCentroid(mob)
    local origin = Workspace:FindFirstChild("_WorldOrigin")
    local spawns = origin and origin:FindFirstChild("EnemySpawns")
    if not spawns or not mob then return nil end
    local prefix = string.lower(mob) .. " ["
    local sx, sy, sz, n = 0, 0, 0, 0
    for _, part in ipairs(spawns:GetChildren()) do
        local lower = string.lower(tostring(part.Name))
        local match = string.sub(lower, 1, #prefix) == prefix or lower == string.lower(mob)
        if match then
            local ok, pos = pcall(function() return part.Position end)
            if ok and validPos(pos) then
                sx, sy, sz, n = sx + pos.X, sy + pos.Y, sz + pos.Z, n + 1
            end
        end
    end
    if n > 0 then return Vector3.new(sx / n, sy / n, sz / n) end
    return nil
end

-- ---------------------------------------------------------------------------
-- Dialogue quest accept (fallback when the StartQuest remote is off/fails)
-- ---------------------------------------------------------------------------

local function findDialogueOption(optionNumber)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local wanted = "option" .. tostring(optionNumber)

    local function ancestorHas(object, fragment)
        local current = object
        for _ = 1, 16 do
            if not current then return false end
            if string.find(string.lower(tostring(current.Name)), fragment, 1, true) then return true end
            current = current.Parent
        end
        return false
    end
    local function centerOf(object)
        local ok, p, s = pcall(function() return object.AbsolutePosition, object.AbsoluteSize end)
        if ok and p and s and type(p.X) == "number" and type(p.Y) == "number"
            and type(s.X) == "number" and type(s.Y) == "number" and s.X > 0 and s.Y > 0 then
            return Vector2.new(p.X + s.X / 2, p.Y + s.Y / 2)
        end
        return nil
    end

    local dialogue = pg:FindFirstChild("DialogueGui")
    if dialogue then
        local ok, descendants = pcall(function() return dialogue:GetDescendants() end)
        if ok and descendants then
            local fallback
            for _, object in ipairs(descendants) do
                local name = string.lower(tostring(object.Name))
                if name == "textlabel" and ancestorHas(object, "button")
                    and ancestorHas(object, wanted) and ancestorHas(object, "optionslist") then
                    local c = centerOf(object)
                    if c then return c end
                elseif name == "fill" and ancestorHas(object, "word1") and ancestorHas(object, "button")
                    and ancestorHas(object, wanted) and ancestorHas(object, "optionslist") then
                    local c = centerOf(object)
                    if c then return c end
                elseif not fallback and name == "button" and ancestorHas(object, wanted) then
                    fallback = object
                end
            end
            if fallback then return centerOf(fallback) end
        end
    end

    local main = pg:FindFirstChild("Main")
    local oldDialogue = main and main:FindFirstChild("Dialogue")
    local oldButton = oldDialogue and oldDialogue:FindFirstChild("Option" .. tostring(optionNumber))
    if oldButton then return centerOf(oldButton) end
    return nil
end

local function waitDialogueOption(optionNumber, timeout)
    local deadline = clock() + (timeout or 3)
    repeat
        local center = findDialogueOption(optionNumber)
        if center then return center end
        task.wait(0.05)
    until clock() >= deadline or not S.running
    return nil
end

local function mouseClickAt(center)
    if not robloxFocused() then return false end
    if type(mousemoveabs) ~= "function" or type(mouse1press) ~= "function" or type(mouse1release) ~= "function" then
        return false
    end
    pcall(mousemoveabs, math.floor(center.X + 0.5), math.floor(center.Y + 0.5))
    task.wait(0.06)
    pcall(mouse1press)
    task.wait(0.08)
    pcall(mouse1release)
    return true
end

local function acceptByDialogue(quest)
    if not quest or not quest.questIndex then return false, "no quest data" end
    if type(mouse1press) ~= "function" or type(mouse1release) ~= "function" or type(mousemoveabs) ~= "function" then
        return false, "executor has no mouse functions"
    end
    if not robloxFocused() then return false, "focus the Roblox window for dialogue accept" end
    task.wait(0.4)
    -- click once in place to open the NPC dialogue
    pcall(mouse1press)
    task.wait(0.08)
    pcall(mouse1release)
    task.wait(0.8)
    local original = findDialogueOption(1)
    local questOption = waitDialogueOption(quest.questIndex, 2.5)
    if not questOption then return false, "quest option " .. tostring(quest.questIndex) .. " not found" end
    mouseClickAt(questOption)
    task.wait(0.35)
    local accept = waitDialogueOption(1, 2.5)
    if not accept then return false, "accept option not found" end
    mouseClickAt(accept)
    return true
end

-- ---------------------------------------------------------------------------
-- Quest accept / turn in
-- ---------------------------------------------------------------------------

local function acceptQuest(key, abandonFirst)
    local giver = QuestGiver[key]
    local mobInfo = QuestMob[key]
    if not giver or not mobInfo then return false, "no quest data" end
    local quest = { questIndex = giver[2], enemy = mobInfo[1], giverKey = giver[1] }
    local keep = function() return S.autoFarm and S.running end

    -- Remote accept first: the server accepts StartQuest from anywhere, so
    -- no trip to the giver unless the remote path fails or is switched off.
    if S.remoteQuest then
        if abandonFirst and trackerFrame() then
            quietInvoke("AbandonQuest")
            task.wait(0.2)
        end
        local ok, result = quietInvoke("StartQuest", giver[1], giver[2])
        S.lastQuestResult = tostring(result)
        if ok and (result == 0 or result == true) then return true end
        if ok and result == 2 then
            -- "already completed": drop it and take it again once.
            quietInvoke("AbandonQuest")
            task.wait(0.25)
            local ok2, result2 = quietInvoke("StartQuest", giver[1], giver[2])
            S.lastQuestResult = tostring(result2)
            if ok2 and (result2 == 0 or result2 == true) then return true end
        end
        warnThrottled("questRemote", "StartQuest failed (" .. tostring(result) .. "); trying dialogue", 20)
    end

    local gpos = giverPos(key)
    if gpos then
        tweenTo(gpos, S.speed, keep)
        if not keep() then return false, "stopped" end
        holdAt(gpos, 0.35, keep)
        if not keep() then return false, "stopped" end
    end
    local okD, why = acceptByDialogue(quest)
    if not okD then return false, why end
    return true
end

-- ---------------------------------------------------------------------------
-- Fight loop for one enemy
-- ---------------------------------------------------------------------------

local function fightEnemy(enemy, keepFn)
    local keep = keepFn or function() return S.autoFarm and S.running end
    local started = clock()
    local useRemote = S.remoteM1 and ensureNet()
    local head = (not useRemote) and makeHeadExpander(enemy) or nil
    local lastHp, lastHpAt = nil, clock()
    local lastClick, lastEquip = 0, -10
    local reached = false
    S.fighting = true
    while S.running and keep() and enemyAlive(enemy) and enemy.Parent do
        if clock() - started > 45 then break end
        local root = getRoot()
        if not root then break end
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if not ehrp then break end
        local epos = ehrp.Position
        if not validPos(epos) then break end
        local dest = epos + (useRemote and Vector3.new(0, 23, 0) or Vector3.new(0, 3, 0))
        if not reached then
            tweenTo(dest, S.speed, function() return keep() and enemyAlive(enemy) end)
            reached = true
        else
            placeRoot(root, dest)
        end
        if not useRemote then
            local now = clock()
            local clickGap = S.fastAttack and 0.02 or 0.06
            if now - lastClick >= clickGap then
                lastClick = now
                if S.fastAttack then boostCombatFramework() end
                if head then head.apply() end
                clickAttack()
            end
        else
            local now = clock()
            local equipGap = S.fastAttack and 0.5 or 1.5
            if now - lastEquip > equipGap then lastEquip = now; ensureWeapon() end
            if S.fastAttack or S.superAttack then boostCombatFramework() end
            remoteSwing(enemy)
            local hum = enemy:FindFirstChildOfClass("Humanoid")
            local hp = hum and hum.Health or 0
            if lastHp == nil or hp < lastHp - 0.01 then
                lastHp, lastHpAt = hp, now
            elseif hp > lastHp then
                lastHp = hp
                lastHpAt = now
            end
            -- Remote M1 may be patched/blocked: lower onto the enemy and mix in
            -- real click attacks; if it still does no damage, switch fully to
            -- click mode with a head expander so farm never stalls.
            if now - lastHpAt > 1.1 and now - lastClick > 0.18 then
                lastClick = now
                ensureWeapon()
                local char = getChar()
                local held = char and char:FindFirstChildOfClass("Tool")
                if held then pcall(function() held:Activate() end) end
                placeRoot(root, epos + Vector3.new(0, 3, 0))
                clickAttack()
            end
            if now - lastHpAt > 2.2 and now - started > 2.2 then
                useRemote = false
                if not head then head = makeHeadExpander(enemy) end
                placeRoot(root, epos + Vector3.new(0, 3, 0))
                lastHpAt = now
                lastEquip = now
                warnThrottled("m1fallback", "Remote M1 not damaging; switched to click attack", 10)
            end
            if now - lastHpAt > 2.5 and now - started > 2.5 and now - M1.lastProfileSwitch > 2.5 then
                M1.lastProfileSwitch = now
                M1.profile = M1.profile % #M1.profiles + 1
                lastHpAt = now
                warnThrottled("m1profile", "Remote M1 profile -> " .. M1.profiles[M1.profile].name, 5)
            end
        end
        task.wait(1 / 60)
    end
    S.fighting = false
    if head then head.restore() end
    local hum = enemy:FindFirstChildOfClass("Humanoid")
    return (hum == nil) or (hum.Health <= 0)
end

-- ---------------------------------------------------------------------------
-- Auto Farm Level loop
-- ---------------------------------------------------------------------------

local farm = { key = nil, kills = 0, accepted = false, lastAcceptAt = -1e9, staleKills = 0, forceAbandon = false, graceUntil = 0 }

local function farmStep()
    local root = getRoot()
    if not root then S.status = "Waiting for character..."; task.wait(0.3); return end
    local level = readLevel()
    if not level then S.status = "Reading level..."; task.wait(0.3); return end
    S.level = level
    S.sea = detectSea()
    local team = currentFaction()
    local key = selectQuestKey(S.sea, level, team)
    if not key then S.status = "No quest data for level " .. tostring(level); task.wait(1); return end
    local info = QuestMob[key]
    local mob, need = info[1], info[2]

    local prevAccepted = farm.accepted
    local prevKey = farm.key
    if farm.key ~= key then
        farm.key = key
        farm.kills = 0
        farm.accepted = false
        farm.staleKills = 0
    end

    local tmatch = trackerMatchesMob(mob)
    local pcount, ptotal = trackerProgress()
    local progressBefore = pcount
    local localizedTracker = (tmatch == nil and pcount ~= nil and ptotal ~= nil)
    if tmatch == true then
        farm.accepted = true
    elseif localizedTracker then
        -- Localized tracker (e.g. Vietnamese "Đánh bại 6 Khỉ"): a visible
        -- objective with progress means a quest is active. A wrong/old quest
        -- is detected below if killing the expected mob does not move it.
        farm.accepted = true
    end
    if tmatch == false and farm.accepted then
        farm.accepted = false
        farm.kills = 0
        farm.staleKills = 0
        farm.forceAbandon = true
    end
    if pcount and farm.accepted and clock() >= farm.graceUntil then
        farm.kills = math.max(farm.kills, pcount)
    end

    local completed = farm.accepted and farm.kills >= need
    if (not farm.accepted) or completed then
        local now = clock()
        if now - farm.lastAcceptAt < 3 then
            S.status = string.format("Lv %d [%s]: waiting to accept %s (%s)", level, string.upper(tostring(team or "?")), key, mob)
            task.wait(0.25)
            return
        end
        farm.lastAcceptAt = now
        local abandonFirst = (not completed) and (farm.forceAbandon or (prevAccepted and prevKey ~= nil and prevKey ~= key))
        S.status = string.format("Lv %d [%s]: accepting %s (%s x%d)", level, string.upper(tostring(team or "?")), key, mob, need)
        local ok, why = acceptQuest(key, abandonFirst)
        if ok then
            farm.accepted = true
            farm.kills = 0
            farm.staleKills = 0
            farm.forceAbandon = false
            farm.graceUntil = clock() + 1.5
        else
            S.status = string.format("Lv %d: accept failed: %s", level, tostring(why))
            task.wait(1)
        end
        return
    end

    local living = scanLivingEnemies(mob)
    local target = living[1] and living[1].model or nil
    local spot = spawnCentroid(mob) or farmPos(key)
    if not target and spot then
        -- Fallback for localized/renamed enemy models: pick the nearest living
        -- enemy around this quest's spawn/farm spot.
        local all = scanLivingEnemies(nil)
        local best, bestDist = nil, 280
        for _, row in ipairs(all) do
            if row.pos then
                local d = (row.pos - spot).Magnitude
                if d < bestDist then bestDist = d; best = row.model end
            end
        end
        target = best
    end
    if not target then
        S.status = string.format("Lv %d: %s — waiting for %s (%d/%d)", level, key, mob, farm.kills, need)
        if spot then
            tweenTo(spot, S.speed, function()
                return S.autoFarm and farm.key == key and selectQuestKey(detectSea(), readLevel() or level, currentFaction()) == key
            end)
        end
        holdAt(spot, 0.25)
        return
    end

    S.status = string.format("Lv %d: %s — fighting %s (%d/%d)", level, key, target.Name, farm.kills, need)
    local killed = fightEnemy(target)
    if killed then
        farm.kills = farm.kills + 1
        task.wait(0.25)
        local pAfter = trackerProgress()
        if localizedTracker and pAfter and pAfter <= progressBefore and clock() >= farm.graceUntil then
            -- Tracker widgets can lag behind the kill by a fraction of a second.
            task.wait(0.45)
            pAfter = trackerProgress()
        end
        if pAfter and pAfter > farm.kills then farm.kills = pAfter end
        if localizedTracker and progressBefore and pAfter and pAfter <= progressBefore
            and farm.kills < need and clock() >= farm.graceUntil then
            farm.staleKills = farm.staleKills + 1
            if farm.staleKills >= 2 then
                farm.accepted = false
                farm.kills = 0
                farm.staleKills = 0
                farm.forceAbandon = true
                farm.lastAcceptAt = -1e9
                S.status = "Quest mismatch; re-accepting " .. tostring(key)
            end
        else
            farm.staleKills = 0
        end
    end
    task.wait(1 / 60)
end

-- ---------------------------------------------------------------------------
-- Secondary loops
-- ---------------------------------------------------------------------------

local function chestTick()
    local root = getRoot()
    if not root then return end
    local now = clock()
    local chestModels = Workspace:FindFirstChild("ChestModels")
    if chestModels then
        for _, chest in ipairs(chestModels:GetChildren()) do
            local part = chest:FindFirstChild("RootPart") or chest:FindFirstChildWhichIsA("BasePart")
            if part then
                local k = instKey(chest)
                if now - (S.chestHandled[k] or -1e9) > 4 then
                    local ok, pos = pcall(function() return part.Position end)
                    if ok and pos then
                        S.chestHandled[k] = now
                        S.status = "Chest"
                        tweenTo(pos + Vector3.new(0, 3, 0), S.speed, function() return S.autoChest and S.running and not S.autoFarm end)
                        holdAt(pos + Vector3.new(0, 3, 0), 0.15)
                        return
                    end
                end
            end
        end
    end
    for _, inst in ipairs(Workspace:GetChildren()) do
        if inst:IsA("BasePart") and (inst.Name == "Chest1" or inst.Name == "Chest2" or inst.Name == "Chest3") and inst.Transparency < 1 then
            local k = instKey(inst)
            if now - (S.chestHandled[k] or -1e9) > 4 then
                S.chestHandled[k] = now
                S.status = "Chest"
                tweenTo(inst.Position + Vector3.new(0, 3, 0), S.speed, function() return S.autoChest and S.running and not S.autoFarm end)
                holdAt(inst.Position + Vector3.new(0, 3, 0), 0.15)
                return
            end
        end
    end
end

local function fruitTick()
    local root = getRoot()
    if not root then return end
    local now = clock()
    for _, inst in ipairs(Workspace:GetChildren()) do
        if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
            local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
            if handle then
                local k = instKey(handle)
                if now - (S.fruitBlock[k] or -1e9) > 60 then
                    local ok, pos = pcall(function() return handle.Position end)
                    if ok and pos then
                        S.status = "Fruit: " .. inst.Name
                        tweenTo(pos + Vector3.new(0, 3, 0), S.speed, function() return S.autoFruit and S.running and not S.autoFarm end)
                        task.wait(0.3)
                        if handle.Parent then
                            holdAt(pos + Vector3.new(0, 3, 0), 0.5, function() return S.autoFruit and S.running end)
                            if handle.Parent then S.fruitBlock[k] = clock() + 60 end
                        end
                        return
                    end
                end
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- ESP (Fruit / Player / NPC / Chest)
-- ---------------------------------------------------------------------------

local espGui = nil
local espEntries = {}
local aim = { target = nil, lastAttack = 0, lastEquip = 0 }

local function ensureEspGui()
    if espGui and espGui.Parent then return espGui end
    local okHidden, hidden = pcall(function() return gethui and gethui() end)
    local parent = (okHidden and hidden) or LocalPlayer:WaitForChild("PlayerGui")
    local old = parent:FindFirstChild("RyanBF_ESP")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = S.stealth and ("_" .. tostring(math.random(100000, 999999))) or "RyanBF_ESP"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9998
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    protectInstance(gui)
    espGui = gui
    return gui
end

local function removeEsp(key)
    local entry = espEntries[key]
    if not entry then return end
    pcall(function() if entry.highlight then entry.highlight:Destroy() end end)
    pcall(function() if entry.billboard then entry.billboard:Destroy() end end)
    espEntries[key] = nil
end

local function cleanupEsp()
    for key in pairs(espEntries) do removeEsp(key) end
    if espGui then pcall(function() espGui:Destroy() end); espGui = nil end
end

local function espColor(kind)
    if kind == "fruit" then return Color3.fromRGB(247, 188, 80) end
    if kind == "player" then return Color3.fromRGB(255, 100, 95) end
    if kind == "chest" then return Color3.fromRGB(102, 218, 133) end
    return Color3.fromRGB(237, 237, 237)
end

local function espTick()
    local any = S.espFruit or S.espPlayer or S.espNpc or S.espChest
    if not any then
        if next(espEntries) ~= nil or espGui then cleanupEsp() end
        return
    end
    local gui = ensureEspGui()
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local seen = {}

    local function add(obj, kind, part, label)
        if not obj or not part or not part.Parent then return end
        local key = kind .. ":" .. instKey(obj)
        seen[key] = true
        local dist = root and (part.Position - myPos).Magnitude or 0
        local text = string.format("%s  [%dm]", label, math.floor(dist))
        local entry = espEntries[key]
        if not entry or entry.part ~= part or not entry.highlight or not entry.highlight.Parent or not entry.billboard or not entry.billboard.Parent then
            if entry then
                pcall(function() entry.highlight:Destroy() end)
                pcall(function() entry.billboard:Destroy() end)
            end
            local color = espColor(kind)
            local highlight = Instance.new("Highlight")
            highlight.Name = "RyanESP"
            highlight.Adornee = obj
            highlight.FillColor = color
            highlight.FillTransparency = 0.72
            highlight.OutlineColor = color
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = gui

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "RyanESP_Tag"
            billboard.Adornee = part
            billboard.AlwaysOnTop = true
            billboard.Size = UDim2.fromOffset(150, 22)
            billboard.StudsOffset = Vector3.new(0, 2.6, 0)
            billboard.MaxDistance = 2000
            billboard.Parent = part

            local tag = Instance.new("TextLabel")
            tag.BackgroundTransparency = 0.35
            tag.BackgroundColor3 = Color3.fromRGB(7, 7, 8)
            tag.BorderSizePixel = 0
            tag.Size = UDim2.fromScale(1, 1)
            tag.Text = text
            tag.Font = Enum.Font.Code
            tag.TextSize = 11
            tag.TextColor3 = color
            tag.TextXAlignment = Enum.TextXAlignment.Center
            tag.Parent = billboard

            espEntries[key] = { highlight = highlight, billboard = billboard, tag = tag, part = part, kind = kind }
        else
            entry.tag.Text = text
            entry.highlight.FillColor = espColor(kind)
            entry.highlight.OutlineColor = espColor(kind)
            entry.highlight.Adornee = obj
        end
    end

    if S.espFruit then
        for _, inst in ipairs(Workspace:GetChildren()) do
            if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
                local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
                add(inst, "fruit", handle, inst.Name)
            end
        end
    end
    if S.espPlayer then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    add(plr.Character, "player", hrp, plr.Name .. " " .. tostring(math.floor(hum.Health)) .. "hp")
                end
            end
        end
    end
    if S.espNpc then
        local folder = Workspace:FindFirstChild("Enemies")
        if folder then
            for _, enemy in ipairs(folder:GetChildren()) do
                if enemyAlive(enemy) then
                    local hrp = enemy:FindFirstChild("HumanoidRootPart")
                    add(enemy, "npc", hrp, enemy.Name)
                end
            end
        end
    end
    if S.espChest then
        local chestModels = Workspace:FindFirstChild("ChestModels")
        if chestModels then
            for _, chest in ipairs(chestModels:GetChildren()) do
                local part = chest:FindFirstChild("RootPart") or chest:FindFirstChildWhichIsA("BasePart")
                add(chest, "chest", part, "Chest")
            end
        end
        for _, inst in ipairs(Workspace:GetChildren()) do
            if inst:IsA("BasePart") and (inst.Name == "Chest1" or inst.Name == "Chest2" or inst.Name == "Chest3") and inst.Transparency < 1 then
                add(inst, "chest", inst, inst.Name)
            end
        end
    end

    for key, entry in pairs(espEntries) do
        if not seen[key] or not entry.part or not entry.part.Parent then removeEsp(key) end
    end
end

-- ---------------------------------------------------------------------------
-- Aimbot (Player / NPC camera lock + swing when in reach)
-- ---------------------------------------------------------------------------

local function aimPick()
    local root = getRoot()
    if not root then return nil, nil end
    local best, bestPart, bestDist = nil, nil, math.huge
    local function consider(model, part)
        if not model or not part or not part.Parent then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        local d = (part.Position - root.Position).Magnitude
        if d < bestDist then best, bestPart, bestDist = model, part, d end
    end
    if S.aimbotPlayer then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                consider(plr.Character, plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart"))
            end
        end
    end
    if S.aimbotNpc then
        local folder = Workspace:FindFirstChild("Enemies")
        if folder then
            for _, enemy in ipairs(folder:GetChildren()) do
                if enemyAlive(enemy) then
                    consider(enemy, enemy:FindFirstChild("Head") or enemy:FindFirstChild("HumanoidRootPart"))
                end
            end
        end
    end
    return best, bestPart
end

local function restorePov()
    if not aim.povActive then return end
    local camera = Workspace.CurrentCamera
    if camera then
        pcall(function() camera.CameraType = Enum.CameraType.Custom end)
        local char = getChar()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() camera.CameraSubject = hum end) end
    end
    if aim.povHidden then
        local char = getChar()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then pcall(function() part.LocalTransparencyModifier = S.invisible and 1 or 0 end) end
            end
        end
        aim.povHidden = false
    end
    aim.povActive = false
end

local function aimbotTick()
    if not (S.aimbotNpc or S.aimbotPlayer) then
        aim.target = nil
        restorePov()
        return
    end
    local camera = Workspace.CurrentCamera
    local root = getRoot()
    if not camera or not root then aim.target = nil; restorePov(); return end
    local target, part = aimPick()
    aim.target = target
    if not target or not part then restorePov(); return end

    if S.povAim then
        local char = getChar()
        local head = char and char:FindFirstChild("Head")
        local camPos = head and (head.Position + Vector3.new(0, 0.4, 0)) or camera.CFrame.Position
        if not aim.povActive then
            pcall(function() camera.CameraType = Enum.CameraType.Scriptable end)
            aim.povActive = true
        end
        if char and not aim.povHidden then
            for _, part2 in ipairs(char:GetDescendants()) do
                if part2:IsA("BasePart") and part2.Name ~= "Head" then
                    pcall(function() part2.LocalTransparencyModifier = 1 end)
                end
            end
            aim.povHidden = true
        end
        pcall(function() camera.CFrame = CFrame.lookAt(camPos, part.Position) end)
    else
        restorePov()
        pcall(function() camera.CFrame = CFrame.lookAt(camera.CFrame.Position, part.Position) end)
    end

    local dist = (part.Position - root.Position).Magnitude
    local gap = S.fastAttack and 0.02 or 0.09
    if dist <= 48 and clock() - aim.lastAttack >= gap then
        local hum = target:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            aim.lastAttack = clock()
            if S.remoteM1 and ensureNet() then
                if clock() - aim.lastEquip > (S.fastAttack and 0.5 or 1.5) then
                    aim.lastEquip = clock()
                    ensureWeapon()
                end
                if S.fastAttack then boostCombatFramework() end
                remoteSwing(target)
            else
                clickAttack()
            end
        end
    end
end

local function killAuraTick()
    if not S.killAura or S.invokeBusy then return end
    local list = scanLivingEnemies(nil)
    local best = list[1]
    local radius = tonumber(S.auraRadius) or 60
    if not best or best.dist > radius then return end
    if clock() - (aim.auraEquip or -10) > (S.superAttack and 0.35 or 0.8) then
        aim.auraEquip = clock()
        ensureWeapon()
    end
    if S.superAttack or S.fastAttack or S.noCooldown then boostCombatFramework() end
    if S.remoteM1 and ensureNet() then
        remoteSwing(best.model, S.superAttack)
    elseif clock() - (aim.auraClick or -10) > (S.superAttack and 0.025 or 0.08) then
        aim.auraClick = clock()
        clickAttack()
    end
end

-- ---------------------------------------------------------------------------
-- PVP: Kill Player (selected target), Auto Combo / Ken / Escape / Anti-KB
-- ---------------------------------------------------------------------------

local kill = {
    target = nil, lastEquip = 0, lastClick = 0, lastKen = -1e9, lastEscape = -1e9,
    lastHp = nil, lastHpAt = 0, lastScroll = 0, cooldownUntil = 0,
}

local function stopKillPlayer(reason)
    kill.target = nil
    S.killTargetName = nil
    kill.lastHp = nil
    if reason then S.status = reason end
end

local function startKillPlayer(player)
    if not player then return false end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not hrp then
        S.status = "Kill Player: target is dead or missing"
        return false
    end
    kill.target = player
    S.killTargetName = player.Name
    kill.lastHp = hum.Health
    kill.lastHpAt = clock()
    kill.lastEquip = 0
    kill.lastClick = 0
    kill.startedAt = clock()
    S.status = "Kill Player -> " .. player.Name
    return true
end

local function collectKillPlayers()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and validPos(hrp.Position) then
                out[#out + 1] = {
                    player = plr, model = plr.Character, name = plr.Name,
                    hp = hum.Health, maxHp = hum.MaxHealth or 100,
                    dist = (hrp.Position - myPos).Magnitude, pos = hrp.Position,
                }
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

local function killPlayerTick()
    -- auto bounty hunter: acquire nearest player with positive bounty
    if S.bountyHunter and not S.killTargetName then
        local best, bestDist = nil, math.huge
        local root = getRoot()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local bounty = 0
                pcall(function()
                    local ls = plr:FindFirstChild("leaderstats")
                    local b = ls and (ls:FindFirstChild("Bounty") or ls:FindFirstChild("PirateBounty"))
                    bounty = b and tonumber(b.Value) or 0
                end)
                if hum and hum.Health > 0 and hrp and bounty > 0 and root then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bestDist then best, bestDist = plr, d end
                end
            end
        end
        if best then startKillPlayer(best) end
    end

    if not S.killTargetName and not kill.target then return end
    local plr = kill.target
    if not plr or not plr.Parent then
        plr = Players:FindFirstChild(S.killTargetName or "")
        kill.target = plr
    end
    if not plr then stopKillPlayer("Kill Player: target left"); return end
    S.killTargetName = plr.Name
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or hum.Health <= 0 or not hrp then
        stopKillPlayer("Kill Player: " .. plr.Name .. " dead")
        return
    end
    local epos = hrp.Position
    if not validPos(epos) then return end
    local root = getRoot()
    if not root then return end

    local now = clock()
    local dest = epos + Vector3.new(0, 3, 0)
    placeRoot(root, dest)
    if now - kill.lastEquip > 0.5 then
        kill.lastEquip = now
        ensureWeapon()
    end

    local camera = Workspace.CurrentCamera
    if S.povAim and camera then
        local chi = getChar()
        local head = chi and chi:FindFirstChild("Head")
        local camPos = head and (head.Position + Vector3.new(0, 0.4, 0)) or camera.CFrame.Position
        pcall(function()
            camera.CameraType = Enum.CameraType.Scriptable
            camera.CFrame = CFrame.lookAt(camPos, epos + Vector3.new(0, 1, 0))
        end)
    end

    if S.fastAttack then boostCombatFramework() end
    if S.remoteM1 and ensureNet() then
        remoteSwing(char, true)
        local hp = hum.Health
        if kill.lastHp == nil or hp < kill.lastHp - 0.01 then
            kill.lastHp, kill.lastHpAt = hp, now
        end
        if now - kill.lastHpAt > 2.5 and now - kill.lastScroll > 2.5 and now - (kill.startedAt or 0) > 2.5 then
            kill.lastScroll = now
            kill.lastHpAt = now
            M1.profile = M1.profile % #M1.profiles + 1
        end
    elseif now - kill.lastClick > 0.03 then
        kill.lastClick = now
        clickAttack()
    end
end

local comboKeys = { "Z", "X", "C", "V" }
local function autoComboTick()
    if not S.autoCombo then return end
    local now = clock()
    if now - (kill.lastCombo or -1e9) < 0.12 then return end
    kill.lastCombo = now
    local target = kill.target
    if not target or not target.Parent then
        local list = collectKillPlayers()
        target = list[1] and list[1].player or nil
    end
    if not target then return end
    local char = getChar()
    local root = getRoot()
    local tchar = target.Character
    local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if not char or not root or not thrp then return end
    if (thrp.Position - root.Position).Magnitude > 30 then return end
    S.comboIndex = (S.comboIndex % #comboKeys) + 1
    local keyName = comboKeys[S.comboIndex]
    local key = Enum.KeyCode[keyName]
    local held = char:FindFirstChildOfClass("Tool")
    if held then pcall(function() held:Activate() end) end
    pcall(function()
        if type(keypress) == "function" then
            keypress(key)
            task.delay(0.06, function()
                if type(keyrelease) == "function" then pcall(keyrelease, key) end
            end)
        end
    end)
end

local function autoKenTick()
    if not S.autoKen then return end
    local now = clock()
    if now - kill.lastKen < 5 then return end
    local root = getRoot()
    if not root then return end
    local near = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local h = plr.Character:FindFirstChild("HumanoidRootPart")
            if h and (h.Position - root.Position).Magnitude <= 45 then near = true; break end
        end
    end
    if near then
        kill.lastKen = now
        local char = getChar()
        if char and not char:FindFirstChild("Ken") then quietInvoke("Ken") end
    end
end

local function lowHpEscapeTick()
    if not S.lowHpEscape then return end
    local root, hum = getRoot()
    if not root or not hum then return end
    local maxHp = hum.MaxHealth or 100
    if hum.Health <= 0 or hum.Health / maxHp * 100 > (S.lowHpThreshold or 30) then return end
    local now = clock()
    if now - kill.lastEscape < 5 then return end
    kill.lastEscape = now
    local dest = root.Position + Vector3.new(0, 140, 0)
    placeRoot(root, dest)
    S.status = "LOW HP -> Escape teleport"
end

local function antiKnockbackTick()
    if not S.antiKnockback then return end
    local root = getRoot()
    if not root then return end
    pcall(function()
        local v = root.AssemblyLinearVelocity or root.Velocity
        if v and v.Magnitude > 60 then
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            root.Velocity = Vector3.new(0, 0, 0)
        end
    end)
end

-- ---------------------------------------------------------------------------
-- Boss farm / Auto collect / Fly / Invisibility / Time Stop / Rewind
-- ---------------------------------------------------------------------------

local BOSS_KEYS = {
    "gorilla king", "chief petty officer", "bobby", "brontes", "cyborg", "saber expert",
    "the saw", "pirate lord", "obama", "thunder god", "fajita", "don swan", "rip indra",
    "stone", "captain elephant", "darkbeard", "cursed captain", "greybeard", "ice admiral",
    "awakened ice admiral", "long", "tusk", "hydra", "soul reaper", "crypt master",
    "nightmare", "ancient one", "kitsune", "leviathan", "order", "awakened",
}

local function isBossModel(model)
    local low = string.lower(tostring(model and model.Name or ""))
    for _, key in ipairs(BOSS_KEYS) do
        if string.find(low, key, 1, true) then return true end
    end
    local okA, attr = pcall(function() return model:GetAttribute("IsBoss") or model:GetAttribute("Boss") end)
    return okA and attr == true
end

local function scanBosses()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local folders = { Workspace:FindFirstChild("Enemies"), Workspace:FindFirstChild("Bosses") }
    for _, folder in ipairs(folders) do
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") and enemyAlive(model) and isBossModel(model) then
                    local hrp = model:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local okP, pos = pcall(function() return hrp.Position end)
                        if okP and validPos(pos) then
                            out[#out + 1] = { model = model, pos = pos, dist = (pos - myPos).Magnitude }
                        end
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

local collectSeen = {}
local function collectTick()
    if not S.autoCollect or S.autoFarm or S.killTargetName then return end
    local root = getRoot()
    if not root then return end
    local now = clock()
    for _, inst in ipairs(Workspace:GetChildren()) do
        if inst:IsA("Tool") or inst:IsA("Model") or inst:IsA("BasePart") then
            local low = string.lower(inst.Name)
            if string.find(low, "drop", 1, true) or string.find(low, "beli", 1, true)
                or string.find(low, "money", 1, true) or string.find(low, "fragment", 1, true)
                or string.find(low, "material", 1, true) then
                local part = inst:IsA("BasePart") and inst or (inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart"))
                if part then
                    local k = instKey(inst)
                    if now - (collectSeen[k] or -1e9) > 3 then
                        local okP, pos = pcall(function() return part.Position end)
                        if okP and validPos(pos) and (pos - root.Position).Magnitude <= 800 then
                            collectSeen[k] = now
                            S.status = "Collect: " .. inst.Name
                            tweenTo(pos + Vector3.new(0, 3, 0), S.speed, function()
                                return S.autoCollect and S.running and not S.autoFarm
                            end)
                            holdAt(pos + Vector3.new(0, 3, 0), 0.12)
                            return
                        end
                    end
                end
            end
        end
    end
end

-- Fly -----------------------------------------------------------------------
local flyState = { root = nil, body = nil, gyro = nil, hum = nil }

local function cleanupFly()
    if flyState.body then pcall(function() flyState.body:Destroy() end) end
    if flyState.gyro then pcall(function() flyState.gyro:Destroy() end) end
    if flyState.hum then pcall(function() flyState.hum.PlatformStand = false end) end
    flyState = { root = nil, body = nil, gyro = nil, hum = nil }
end

local function isKeyDown(code)
    local ok, down = pcall(function() return game:GetService("UserInputService"):IsKeyDown(code) end)
    return ok and down == true
end

local function flyTick()
    if not S.fly or not S.running then
        if flyState.body or flyState.gyro then cleanupFly() end
        return
    end
    local root, hum, char = getRoot()
    if not root or not hum then cleanupFly(); return end
    if flyState.root ~= root then
        cleanupFly()
        flyState.root = root
        flyState.hum = hum
        local okB, bv = pcall(function()
            local v = Instance.new("BodyVelocity")
            v.Name = "RyanFly"
            v.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            v.P = 1e5
            v.Velocity = Vector3.new(0, 0, 0)
            v.Parent = root
            return v
        end)
        flyState.body = okB and bv or nil
        local okG, gy = pcall(function()
            local g = Instance.new("BodyGyro")
            g.Name = "RyanFlyGyro"
            g.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
            g.P = 1e4
            g.CFrame = root.CFrame
            g.Parent = root
            return g
        end)
        flyState.gyro = okG and gy or nil
        pcall(function() hum.PlatformStand = false end)
    end
    if not flyState.body or not flyState.body.Parent then
        pcall(function()
            if flyState.body then flyState.body.Parent = root end
        end)
    end
    local cam = Workspace.CurrentCamera
    local dir = Vector3.new(0, 0, 0)
    if cam then
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        if isKeyDown(Enum.KeyCode.W) then dir = dir + look end
        if isKeyDown(Enum.KeyCode.S) then dir = dir - look end
        if isKeyDown(Enum.KeyCode.D) then dir = dir + right end
        if isKeyDown(Enum.KeyCode.A) then dir = dir - right end
        if flyState.gyro then flyState.gyro.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, 0) end
    end
    if isKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if isKeyDown(Enum.KeyCode.LeftControl) or isKeyDown(Enum.KeyCode.C) then dir = dir - Vector3.new(0, 1, 0) end
    if clock() - (S.flyJumpAt or -1e9) < 0.35 then dir = dir + Vector3.new(0, 1, 0) end
    if clock() - (S.flyVerticalAt or -1e9) < 0.7 and (S.flyVertical or 0) ~= 0 then
        dir = dir + Vector3.new(0, S.flyVertical, 0)
    end
    local move = hum.MoveDirection
    if move and move.Magnitude > 0.05 then dir = dir + move end
    local vel = dir.Magnitude > 0.05 and (dir.Unit * (S.flySpeed or 60)) or Vector3.new(0, 0, 0)
    if flyState.body then pcall(function() flyState.body.Velocity = vel end) end
end

-- Time stop / rewind --------------------------------------------------------
local frozen = {}
local timeFx = nil
local moveHistory = {}
local histLast = 0
local histLastPos = nil

local function restoreTimeStop()
    for part, saved in pairs(frozen) do
        pcall(function()
            if saved.hrp then part.Anchored = saved.anchored end
            if saved.hum then
                if saved.walkSpeed ~= nil then saved.hum.WalkSpeed = saved.walkSpeed end
                if saved.jumpPower ~= nil then saved.hum.JumpPower = saved.jumpPower end
            end
        end)
    end
    table.clear(frozen)
    if timeFx then pcall(function() timeFx:Destroy() end); timeFx = nil end
end

local function freezeCharacter(char)
    if not char or char == getChar() then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp and not frozen[hrp] then
        local okA, anchored = pcall(function() return hrp.Anchored end)
        if okA then
            frozen[hrp] = { hrp = true, anchored = anchored, hum = hum,
                walkSpeed = hum and hum.WalkSpeed or nil, jumpPower = hum and hum.JumpPower or nil }
            pcall(function() hrp.Anchored = true end)
            if hum then
                pcall(function() hum.WalkSpeed = 0 end)
                pcall(function() hum.JumpPower = 0 end)
            end
        end
    end
end

local function timeStopTick()
    if not S.timeStop then
        if next(frozen) ~= nil or timeFx then restoreTimeStop() end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then freezeCharacter(plr.Character) end
    end
    local folder = Workspace:FindFirstChild("Enemies")
    if folder then
        for _, enemy in ipairs(folder:GetChildren()) do
            if enemy:IsA("Model") then freezeCharacter(enemy) end
        end
    end
    if not timeFx then
        pcall(function()
            local Lighting = game:GetService("Lighting")
            local fx = Instance.new("ColorCorrectionEffect")
            fx.Name = "RyanTimeStop"
            fx.Saturation = -0.55
            fx.Contrast = 0.2
            fx.TintColor = Color3.fromRGB(175, 210, 255)
            fx.Parent = Lighting
            timeFx = fx
        end)
    end
end

local function recordHistory()
    local root = getRoot()
    if not root then return end
    local now = clock()
    if now - histLast < 0.08 then return end
    histLast = now
    local pos = root.Position
    if histLastPos and (pos - histLastPos).Magnitude < 0.05 then return end
    histLastPos = pos
    moveHistory[#moveHistory + 1] = pos
    if #moveHistory > 120 then table.remove(moveHistory, 1) end
end

local function rewindAction()
    if #moveHistory < 2 then
        S.status = "Time Rewind: no history yet"
        return
    end
    local snapshots = {}
    for i = 1, #moveHistory do snapshots[i] = moveHistory[i] end
    table.clear(moveHistory)
    histLastPos = nil
    S.status = "Time Rewind..."
    task.spawn(function()
        for i = #snapshots, 1, -1 do
            if not S.running then break end
            local root = getRoot()
            if not root then break end
            placeRoot(root, snapshots[i])
            task.wait(0.018)
        end
        S.status = "Time Rewind done"
    end)
end

-- ---------------------------------------------------------------------------
-- Direct teleport actions (Player / NPC / Fruit)
-- ---------------------------------------------------------------------------

local function nearestFruitHandle()
    local root = getRoot()
    if not root then return nil end
    local best, bestHandle, bestDist = nil, nil, math.huge
    for _, inst in ipairs(Workspace:GetChildren()) do
        if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
            local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
            if handle then
                local d = (handle.Position - root.Position).Magnitude
                if d < bestDist then best, bestHandle, bestDist = inst, handle, d end
            end
        end
    end
    return bestHandle, best
end

local function teleportAction(kind)
    local root = getRoot()
    if not root then S.status = "Teleport: no character"; return end
    local targetPos, label = nil, nil
    if kind == "player" then
        local bestDist = math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bestDist then bestDist, targetPos, label = d, hrp.Position, plr.Name end
                end
            end
        end
    elseif kind == "npc" then
        local folder = Workspace:FindFirstChild("Enemies")
        if folder then
            local bestDist = math.huge
            for _, enemy in ipairs(folder:GetChildren()) do
                if enemyAlive(enemy) then
                    local hrp = enemy:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local d = (hrp.Position - root.Position).Magnitude
                        if d < bestDist then bestDist, targetPos, label = d, hrp.Position, enemy.Name end
                    end
                end
            end
        end
    elseif kind == "fruit" then
        local handle, inst = nearestFruitHandle()
        if handle then targetPos, label = handle.Position, inst.Name end
    end
    if not targetPos then
        S.status = "Teleport: no " .. kind .. " found"
        return
    end
    local dest = targetPos + Vector3.new(0, 3, 0)
    S.status = "Teleport -> " .. tostring(label)
    tweenTo(dest, S.speed, function() return S.running end)
    holdAt(dest, 0.2)
end

local collectIslands
local teleportToIsland

local function collectTeleTargets(kind)
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local function push(name, model, kindName, pos)
        out[#out + 1] = { name = name, model = model, kind = kindName, dist = (pos - myPos).Magnitude }
    end
    if kind == "player" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 and validPos(hrp.Position) then
                    push(plr.Name, plr.Character, "player", hrp.Position)
                end
            end
        end
    elseif kind == "npc" then
        for _, row in ipairs(scanLivingEnemies(nil)) do
            push(row.model.Name, row.model, "npc", row.pos)
        end
    elseif kind == "fruit" then
        for _, inst in ipairs(Workspace:GetChildren()) do
            if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
                local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
                if handle and validPos(handle.Position) then
                    push(inst.Name, inst, "fruit", handle.Position)
                end
            end
        end
    elseif kind == "island" and type(collectIslands) == "function" then
        for _, row in ipairs(collectIslands()) do
            out[#out + 1] = { name = row.name, kind = "island", pos = row.pos, dist = row.dist or 0 }
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

local function teleportToEntry(entry)
    if not entry then
        S.status = "Teleport: target is gone"
        return
    end
    if entry.kind == "island" then
        teleportToIsland(entry)
        return
    end
    if not entry.model or not entry.model.Parent then
        S.status = "Teleport: target is gone"
        return
    end
    local part
    if entry.kind == "fruit" then
        part = entry.model:FindFirstChild("Handle") or entry.model:FindFirstChildWhichIsA("BasePart")
    else
        local hum = entry.model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then S.status = "Teleport: target is dead"; return end
        part = entry.model:FindFirstChild("HumanoidRootPart") or entry.model:FindFirstChild("Head")
    end
    local ok, pos = pcall(function() return part and part.Position end)
    if not part or not ok or not validPos(pos) then
        S.status = "Teleport: target position invalid"
        return
    end
    local dest = pos + Vector3.new(0, 3, 0)
    S.status = "Teleport -> " .. tostring(entry.name)
    tweenTo(dest, S.speed, function() return S.running end)
    holdAt(dest, 0.2)
end

-- ---------------------------------------------------------------------------
-- Extra toggles: Fullbright / No Fog / Low Graphics / Hide Players / NoClip
-- ---------------------------------------------------------------------------

local savedEnv = { fullbright = nil, noFog = nil, lowGraphics = nil }
local permCollide = {}
local invisSaved = {}
local speedSaved = { hum = nil, val = 16 }
local jumpSaved = { hum = nil, val = 50 }

local function applyExtras()
    local okL, Lighting = pcall(function() return game:GetService("Lighting") end)
    if okL and Lighting then
        if S.fullbright then
            if not savedEnv.fullbright then
                savedEnv.fullbright = {
                    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
                    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
                    GlobalShadows = Lighting.GlobalShadows,
                }
            end
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            Lighting.GlobalShadows = false
        elseif savedEnv.fullbright then
            local sv = savedEnv.fullbright
            Lighting.Brightness = sv.Brightness
            Lighting.ClockTime = sv.ClockTime
            Lighting.Ambient = sv.Ambient
            Lighting.OutdoorAmbient = sv.OutdoorAmbient
            Lighting.GlobalShadows = sv.GlobalShadows
            savedEnv.fullbright = nil
        end
        if S.noFog then
            if not savedEnv.noFog then
                savedEnv.noFog = { FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart }
            end
            Lighting.FogEnd = 1000000
            Lighting.FogStart = 0
        elseif savedEnv.noFog then
            Lighting.FogEnd = savedEnv.noFog.FogEnd
            Lighting.FogStart = savedEnv.noFog.FogStart
            savedEnv.noFog = nil
        end
        if S.lowGraphics then
            if not savedEnv.lowGraphics then
                local quality
                pcall(function() quality = settings().Rendering.QualityLevel end)
                savedEnv.lowGraphics = { GlobalShadows = Lighting.GlobalShadows, QualityLevel = quality }
            end
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
            Lighting.GlobalShadows = false
        elseif savedEnv.lowGraphics then
            Lighting.GlobalShadows = savedEnv.lowGraphics.GlobalShadows
            local q = savedEnv.lowGraphics.QualityLevel
            if q then pcall(function() settings().Rendering.QualityLevel = q end) end
            savedEnv.lowGraphics = nil
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function() part.LocalTransparencyModifier = S.hidePlayers and 1 or 0 end)
                end
            end
        end
    end

    local char = getChar()
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            if S.walkSpeedOn then
                if speedSaved.hum ~= hum then
                    speedSaved.hum = hum
                    local okW, cur = pcall(function() return hum.WalkSpeed end)
                    speedSaved.val = okW and cur or 16
                end
                pcall(function() hum.WalkSpeed = S.speed end)
            elseif speedSaved.hum then
                if speedSaved.hum.Parent then pcall(function() speedSaved.hum.WalkSpeed = speedSaved.val end) end
                speedSaved.hum = nil
            end
            if S.highJump then
                if jumpSaved.hum ~= hum then
                    jumpSaved.hum = hum
                    local okJ, cur = pcall(function() return hum.JumpPower end)
                    jumpSaved.val = okJ and cur or 50
                end
                pcall(function()
                    hum.UseJumpPower = true
                    hum.JumpPower = tonumber(S.jumpPower) or 100
                end)
            elseif jumpSaved.hum then
                if jumpSaved.hum.Parent then pcall(function() jumpSaved.hum.JumpPower = jumpSaved.val end) end
                jumpSaved.hum = nil
            end
        end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if S.invisible then
                    if invisSaved[part] == nil then
                        local okT, tr = pcall(function() return part.Transparency end)
                        invisSaved[part] = okT and tr or 0
                    end
                    pcall(function() part.LocalTransparencyModifier = 1 end)
                    pcall(function() part.Transparency = 1 end)
                elseif invisSaved[part] ~= nil then
                    local orig = invisSaved[part]
                    pcall(function()
                        part.Transparency = orig
                        part.LocalTransparencyModifier = 0
                    end)
                    invisSaved[part] = nil
                end
                if S.noClip then
                    if permCollide[part] == nil then permCollide[part] = part.CanCollide end
                    pcall(function() part.CanCollide = false end)
                elseif permCollide[part] ~= nil then
                    local orig = permCollide[part]
                    pcall(function() part.CanCollide = orig end)
                    permCollide[part] = nil
                end
            end
        end
    else
        if next(permCollide) ~= nil then table.clear(permCollide) end
        if next(invisSaved) ~= nil then table.clear(invisSaved) end
        if speedSaved.hum then speedSaved.hum = nil end
        if jumpSaved.hum then jumpSaved.hum = nil end
    end
end

-- ---------------------------------------------------------------------------
-- v6 mechanics: Hitbox Expander, PvE skills, Anti Stun/Fling, No Cooldown,
-- Island Teleport, Server Hop, Anti Kick
-- ---------------------------------------------------------------------------

local hitboxSaved = {}
local function restoreHitboxes()
    for part, data in pairs(hitboxSaved) do
        pcall(function()
            if part and part.Parent then
                part.Size = data.size
                if data.collide ~= nil then part.CanCollide = data.collide end
            end
        end)
    end
    table.clear(hitboxSaved)
end

local function hitboxTick()
    if not S.hitboxExpand then
        if next(hitboxSaved) ~= nil then restoreHitboxes() end
        return
    end
    local size = math.clamp(tonumber(S.hitboxSize) or 35, 8, 120)
    local seen = {}
    local folder = Workspace:FindFirstChild("Enemies")
    if folder then
        for _, enemy in ipairs(folder:GetChildren()) do
            if enemy:IsA("Model") and enemyAlive(enemy) then
                for _, partName in ipairs({ "Head", "HumanoidRootPart" }) do
                    local part = enemy:FindFirstChild(partName)
                    if part and part:IsA("BasePart") then
                        seen[part] = true
                        if not hitboxSaved[part] then
                            local okS, orig = pcall(function() return part.Size end)
                            local okC, coll = pcall(function() return part.CanCollide end)
                            if okS then
                                hitboxSaved[part] = { size = orig, collide = okC and coll or nil }
                            end
                        end
                        pcall(function() part.Size = Vector3.new(size, size, size) end)
                        pcall(function() part.CanCollide = false end)
                    end
                end
            end
        end
    end
    local stale = {}
    for part in pairs(hitboxSaved) do
        if not seen[part] or not part.Parent then stale[#stale + 1] = part end
    end
    for _, part in ipairs(stale) do
        local data = hitboxSaved[part]
        if data then
            pcall(function()
                if part.Parent then
                    part.Size = data.size
                    if data.collide ~= nil then part.CanCollide = data.collide end
                end
            end)
        end
        hitboxSaved[part] = nil
    end
end

local function autoSkillPveTick()
    if not S.autoSkillPve then return end
    local now = clock()
    if now - (S.lastPveSkill or -1e9) < 0.28 then return end
    local root = getRoot()
    if not root then return end
    local list = scanLivingEnemies(nil)
    local best = list[1]
    local reach = math.max(40, (tonumber(S.auraRadius) or 60) + 10)
    if not best or best.dist > reach then return end
    S.lastPveSkill = now
    local char, hum = getChar(), nil
    if not char then return end
    hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local held = char:FindFirstChildOfClass("Tool")
    if not held then ensureWeapon(); held = char:FindFirstChildOfClass("Tool") end
    if held then pcall(function() held:Activate() end) end
    S.pveSkillIndex = ((tonumber(S.pveSkillIndex) or 0) % 4) + 1
    local keyName = comboKeys[S.pveSkillIndex]
    if keyName and type(keypress) == "function" then
        local key = Enum.KeyCode[keyName]
        pcall(function()
            keypress(key)
            task.delay(0.05, function()
                if type(keyrelease) == "function" then pcall(keyrelease, key) end
            end)
        end)
    end
end

local function antiStunTick()
    if not S.antiStun then return end
    local char = getChar()
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    pcall(function() if hum.PlatformStand then hum.PlatformStand = false end end)
    pcall(function() if hum.Sit then hum.Sit = false end end)
    local okS, st = pcall(function() return hum:GetState() end)
    if okS and (st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown
        or st == Enum.HumanoidStateType.PlatformStanding) then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function antiFlingTick()
    if not S.antiFling or S.fly then return end
    local root = getRoot()
    if not root then return end
    pcall(function()
        local v = root.AssemblyLinearVelocity or root.Velocity
        if v and v.Magnitude > 140 then
            root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            root.Velocity = Vector3.new(0, 0, 0)
        end
        local av = root.AssemblyAngularVelocity
        if av and av.Magnitude > 35 then root.AssemblyAngularVelocity = Vector3.new(0, 0, 0) end
    end)
end

local noCooldownAt = -1e9
local function noCooldownTick()
    if not S.noCooldown then return end
    local now = clock()
    if now - noCooldownAt < 0.1 then return end
    noCooldownAt = now
    boostCombatFramework()
    local char = getChar()
end

local lastDashAt = -1e9
local function autoDashTick()
    if not S.autoDash then return end
    local now = clock()
    if now - lastDashAt < 0.9 then return end
    local root = getRoot()
    if not root then return end
    local best = scanLivingEnemies(nil)[1]
    if not best or not best.pos or best.dist > 34 or best.dist < 4 then return end
    local dir = best.pos - root.Position
    dir = Vector3.new(dir.X, 0, dir.Z)
    if dir.Magnitude < 0.1 then return end
    dir = dir.Unit
    lastDashAt = now
    pcall(function()
        root.AssemblyLinearVelocity = dir * 110 + Vector3.new(0, 18, 0)
    end)
end

local lastDeathRejoinAt = -1e9
local function autoRejoinDeathTick()
    if not S.autoRejoinDeath then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health > 0 then return end
    local now = clock()
    if now - lastDeathRejoinAt < 8 then return end
    lastDeathRejoinAt = now
    S.status = "Died: rejoining server..."
    pcall(function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end)
end

local ISLAND_TARGETS = {
    { "Pirate Starter", "pirateStarter" },
    { "Marine Starter", "sea1First" },
    { "Jungle", "jungle" },
    { "Pirate Village", "pirateVillage" },
    { "Desert", "desert" },
    { "Marine Fortress", "marineFortress" },
    { "Sky Island", "sky1" },
    { "Prison", "prison" },
    { "Colosseum", "colosseum" },
    { "Magma Island", "magma" },
    { "Underwater", "underwater" },
    { "Fountain", "fountain" },
    { "Rose Kingdom", "roseKingdom" },
    { "Factory", "factory" },
    { "Green Zone", "greenZone" },
    { "Graveyard", "graveyard" },
    { "Snow Mountain", "snow" },
    { "Cold Side", "coldSide" },
    { "Hot Side", "hotSide" },
    { "Haunted Ship", "hauntedShip1" },
    { "Winter Castle", "winterCastle" },
    { "Wano", "wano" },
    { "Port", "port" },
    { "Hydra", "hydra1" },
    { "Great Tree", "greatTree" },
    { "Turtle Center", "turtleCenter" },
    { "Mansion", "mansion" },
    { "Haunted Castle", "hauntedCastle1" },
    { "Peanut", "peanut" },
    { "Ice Cream", "iceCream" },
    { "Cake Land", "cakeLand1" },
    { "Chocolate", "chocolate1" },
    { "Tiki", "tiki1" },
    { "Submerged", "Submerged1Spot" },
}

collectIslands = function()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    for _, row in ipairs(ISLAND_TARGETS) do
        local pos = Pos and Pos[row[2]]
        if pos and validPos(pos) then
            out[#out + 1] = { name = row[1], kind = "island", pos = pos, dist = (pos - myPos).Magnitude }
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

teleportToIsland = function(entry)
    if not entry or not validPos(entry.pos) then
        S.status = "Teleport: island invalid"
        return
    end
    S.status = "Teleport -> " .. tostring(entry.name)
    tweenTo(entry.pos, S.speed, function() return S.running end)
    holdAt(entry.pos, 0.15)
end

local function serverHop()
    S.status = "Server hop: searching..."
    task.spawn(function()
        local ok, err = pcall(function()
            local placeId = game.PlaceId
            local url = "https://games.roblox.com/v1/games/" .. tostring(placeId)
                .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
            local raw = game:HttpGet(url)
            local http = game:GetService("HttpService")
            local data = http:JSONDecode(raw)
            local currentJob = game.JobId
            local pick, low = nil, math.huge
            for _, srv in ipairs(data.data or {}) do
                local playing = tonumber(srv.playing)
                if srv.id and srv.id ~= currentJob and playing and playing < low then
                    pick = srv.id
                    low = playing
                end
            end
            if not pick then
                S.status = "Server hop: no server found"
                return
            end
            S.status = string.format("Server hop: %d players...", low)
            game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, pick, LocalPlayer)
        end)
        if not ok then S.status = "Server hop failed: " .. tostring(err) end
    end)
end

local antiKickHooked = false
local function ensureAntiKickHook()
    if antiKickHooked then return end
    pcall(function()
        if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if S.antiKick and method == "Kick" and (self == LocalPlayer or self == Players) then
                    return nil
                end
                return old(self, ...)
            end)
            antiKickHooked = true
        end
    end)
    pcall(function()
        if type(LocalPlayer.Kick) == "function" then
            LocalPlayer.Kick = function() end
        end
    end)
end

local function startThreads()
    -- main farm loop
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.killTargetName then
                    task.wait(0.05)
                elseif S.autoFarm then
                    farmStep()
                else
                    task.wait(0.2)
                end
            end)
            if not ok then
                S.fighting = false
                S.status = "Farm error: " .. tostring(err)
                warnThrottled("farmErr", tostring(err), 10)
                task.wait(0.5)
            end
        end
    end)

    -- secondary actions
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.autoHaki then
                    local char = getChar()
                    if char and not char:FindFirstChild("HasBuso") then quietInvoke("Buso") end
                end
                if S.autoSpawn and not S.spawnDone then
                    S.spawnDone = true
                    local okSpawn, res = quietInvoke("SetSpawnPoint")
                    S.status = okSpawn and ("Spawn set (" .. tostring(res) .. ")") or "SetSpawnPoint failed"
                end
                if S.autoStats then
                    local points = 0
                    pcall(function() points = LocalPlayer.Data.Points.Value end)
                    if points and points > 0 then
                        local amount = math.min(points, math.max(1, S.statPoints))
                        quietInvoke("AddPoint", STAT_LIST[S.statIndex], amount)
                    end
                end
                if S.autoEquipMelee then ensureWeapon() end
                hitboxTick()
                espTick()
                applyExtras()
                autoKenTick()
                if S.stealth and type(S.stealthHook) == "function" then pcall(S.stealthHook) end
            end)
            if not ok then warnThrottled("sideErr", tostring(err), 15) end
            task.wait(0.35)
        end
    end)

    -- chests / fruits (only while Auto Farm is off so they never fight the farm loop)
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.autoFarm or S.killTargetName then task.wait(0.25); return end
                if S.autoChest then chestTick() end
                if S.autoFruit then fruitTick() end
                if S.autoCollect then collectTick() end
            end)
            if not ok then warnThrottled("grabErr", tostring(err), 15) end
            task.wait(0.25)
        end
    end)

    -- aimbot camera lock + swing
    S.aimConn = RunService.Heartbeat:Connect(function()
        if not S.running then return end
        local okAura, errAura = pcall(killAuraTick)
        if not okAura then warnThrottled("auraErr", tostring(errAura), 10) end
        local okAim, errAim = pcall(aimbotTick)
        if not okAim then warnThrottled("aimErr", tostring(errAim), 10) end
        local okKill, errKill = pcall(killPlayerTick)
        if not okKill then warnThrottled("killErr", tostring(errKill), 10) end
        local okCombo, errCombo = pcall(autoComboTick)
        if not okCombo then warnThrottled("comboErr", tostring(errCombo), 10) end
        local okFly, errFly = pcall(flyTick)
        if not okFly then warnThrottled("flyErr", tostring(errFly), 10) end
        local okKb, errKb = pcall(antiKnockbackTick)
        if not okKb then warnThrottled("kbErr", tostring(errKb), 10) end
        local okTime, errTime = pcall(timeStopTick)
        if not okTime then warnThrottled("timeErr", tostring(errTime), 10) end
        local okEsc, errEsc = pcall(lowHpEscapeTick)
        if not okEsc then warnThrottled("escErr", tostring(errEsc), 10) end
        local okStun, errStun = pcall(antiStunTick)
        if not okStun then warnThrottled("stunErr", tostring(errStun), 10) end
        pcall(antiFlingTick)
        pcall(noCooldownTick)
        pcall(autoDashTick)
        pcall(autoRejoinDeathTick)
        pcall(autoSkillPveTick)
        pcall(recordHistory)
    end)

    -- boss farm (independent of quest, yields to Kill Player and Auto Farm)
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.autoBoss and not S.autoFarm and not S.killTargetName then
                    local list = scanBosses()
                    local pick = list[1]
                    if pick then
                        S.status = "Boss: " .. pick.model.Name
                        fightEnemy(pick.model, function()
                            return S.running and S.autoBoss and not S.autoFarm and not S.killTargetName
                        end)
                    else
                        S.status = "Boss: none found"
                        task.wait(1)
                    end
                else
                    task.wait(0.4)
                end
            end)
            if not ok then warnThrottled("bossErr", tostring(err), 10); task.wait(0.5) end
        end
    end)

    -- scan & kill every living enemy nearby (independent of quest)
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.autoScanKill and not S.autoFarm and not S.killTargetName then
                    local list = scanLivingEnemies(nil)
                    local pick
                    for _, row in ipairs(list) do
                        if row.dist <= 350 then pick = row.model; break end
                    end
                    if pick then
                        S.status = "Scan & kill: " .. pick.Name
                        fightEnemy(pick, function() return S.running and S.autoScanKill and not S.autoFarm end)
                    else
                        S.status = "Scan: no living enemies in 350 studs"
                        task.wait(0.5)
                    end
                else
                    task.wait(0.25)
                end
            end)
            if not ok then
                warnThrottled("scanErr", tostring(err), 10)
                task.wait(0.5)
            end
        end
    end)

    -- infinite jump
    pcall(function()
        S.jumpConn = game:GetService("UserInputService").JumpRequest:Connect(function()
            if not S.running then return end
            if S.fly then S.flyJumpAt = clock() end
            if not S.infJump then return end
            local char = getChar()
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
                pcall(function() hum.Jump = true end)
            end
        end)
    end)

    -- anti AFK
    S.idledConn = LocalPlayer.Idled:Connect(function()
        if not S.antiAfk then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)
end

-- ---------------------------------------------------------------------------
-- GUI
-- ---------------------------------------------------------------------------

local PREVIEW_URL = "https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/preview.png?v=7"
local previewAsset = ""
pcall(function()
    if type(getcustomasset) ~= "function" then return end
    local path = "ryan_mods_preview_v7.png"
    local have = false
    if type(isfile) == "function" then
        local okF, exists = pcall(isfile, path)
        have = okF and exists == true
    end
    if not have and type(writefile) == "function" then
        local okH, body = pcall(function() return game:HttpGet(PREVIEW_URL) end)
        if okH and type(body) == "string" and #body > 0 then
            local okW = pcall(writefile, path, body)
            have = okW == true or (#body > 0)
        end
    end
    local candidates = {}
    if have then candidates[#candidates + 1] = path end
    candidates[#candidates + 1] = "preview.png"
    for _, candidate in ipairs(candidates) do
        local okA, asset = pcall(getcustomasset, candidate)
        if okA and type(asset) == "string" and #asset > 0 then
            previewAsset = asset
            break
        end
    end
end)

local function buildGui()
    local okHidden, hidden = pcall(function() return gethui and gethui() end)
    local parent = (okHidden and hidden) or LocalPlayer:WaitForChild("PlayerGui")

    local old = parent:FindFirstChild("RyanBloxFruits")
    if old then old:Destroy() end

    local guiName = "RyanBloxFruits"
    if S.stealth then guiName = "_" .. tostring(math.random(100000, 999999)) end
    local gui = Instance.new("ScreenGui")
    gui.Name = guiName
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    protectInstance(gui)
    S.stealthHook = function()
        if not S.stealth then return end
        protectInstance(gui)
        pcall(function() gui.Name = guiName end)
        if espGui and espGui.Parent then protectInstance(espGui) end
    end

    -- RYAN MODS palette (#070708 / #ededed)
    local C = {
        bg = Color3.fromRGB(7, 7, 8),
        surface1 = Color3.fromRGB(13, 13, 16),
        surface3 = Color3.fromRGB(18, 18, 21),
        surface4 = Color3.fromRGB(22, 22, 26),
        surface5 = Color3.fromRGB(28, 28, 32),
        line2 = Color3.fromRGB(31, 31, 36),
        line4 = Color3.fromRGB(42, 42, 48),
        text1 = Color3.fromRGB(242, 242, 243),
        text3 = Color3.fromRGB(201, 201, 207),
        text4 = Color3.fromRGB(169, 169, 176),
        text6 = Color3.fromRGB(106, 106, 114),
        text8 = Color3.fromRGB(74, 74, 82),
        accent = Color3.fromRGB(237, 237, 237),
        accentInk = Color3.fromRGB(11, 11, 12),
        ok = Color3.fromRGB(102, 218, 133),
        bad = Color3.fromRGB(255, 100, 95),
        badText = Color3.fromRGB(255, 148, 140),
        danger = Color3.fromRGB(226, 52, 57),
        rowOff = Color3.fromRGB(21, 21, 25),
        rowHover = Color3.fromRGB(32, 32, 37),
        rowOn = Color3.fromRGB(34, 34, 40),
        trackOff = Color3.fromRGB(26, 26, 30),
        gold = Color3.fromRGB(247, 188, 80),
    }

    local FONT_DISPLAY = Enum.Font.GothamBlack
    local FONT_MONO = Enum.Font.Code
    local UserInputService = game:GetService("UserInputService")

    local function make(class, props, par)
        local obj = Instance.new(class)
        for k, v in pairs(props) do obj[k] = v end
        obj.Parent = par
        return obj
    end

    local function round(obj, radius)
        return make("UICorner", { CornerRadius = UDim.new(0, radius) }, obj)
    end

    local function stroke(obj, color, transparency, thickness)
        return make("UIStroke", {
            Color = color,
            Transparency = transparency or 0,
            Thickness = thickness or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, obj)
    end

    local function viewportSize()
        local vp
        local camera = Workspace.CurrentCamera
        if camera then vp = camera.ViewportSize end
        if not vp or type(vp.X) ~= "number" or type(vp.Y) ~= "number" then vp = Vector2.new(1080, 1920) end
        return vp
    end

    -- ScreenGui.AbsoluteSize is in the same UI-offset coordinate space as
    -- UDim2 offsets (works with high-DPI mobile scaling); fall back to camera.
    local function uiSize()
        local ok, abs = pcall(function() return gui.AbsoluteSize end)
        if ok and abs and type(abs.X) == "number" and type(abs.Y) == "number"
            and abs.X > 120 and abs.Y > 120 then
            return Vector2.new(abs.X, abs.Y)
        end
        return viewportSize()
    end

    local L = {}
    do
        local UI = uiSize()
        local maxW = math.max(220, UI.X - 16)
        local maxH = math.max(200, UI.Y - 12)
        L.PANEL_W = math.min(maxW, 430, math.max(280, math.floor(UI.X * 0.58)))
        L.PANEL_H = math.min(maxH, 640, math.max(220, math.floor(UI.Y * 0.90)))
        L.compact = L.PANEL_H < 470
        L.HEADER_H = L.compact and 42 or 50
        L.TAB_H = L.compact and 52 or 62
        L.FOOTER_H = L.compact and 70 or 86
        L.BODY_H = L.PANEL_H - L.HEADER_H - L.TAB_H - L.FOOTER_H
        L.BODY_TOP = L.HEADER_H + L.TAB_H
        L.TRACK_TOP, L.TRACK_H = L.BODY_TOP + 4, L.BODY_H - 8
        L.statusH = L.compact and 36 or 46
        L.statusY = 4
        L.unloadY = L.statusY + L.statusH + 3
        L.unloadH = L.compact and 22 or 28
        local overlayH = L.PANEL_H - 12
        local refreshH = L.compact and 22 or 26
        local entryTop = 42
        local gap = L.compact and 2 or 3
        local areaH = overlayH - entryTop - refreshH - 12
        L.listOverlayH = overlayH
        L.listEntryTop = entryTop
        L.listEntryH = math.clamp(math.floor((areaH - gap * 7) / 8), 16, 34)
        L.listEntryStep = L.listEntryH + gap
        L.listRefreshH = refreshH
        L.listRefreshY = overlayH - refreshH - 6
    end

    local function panelPos(offset)
        return UDim2.new(0.5, -math.floor(L.PANEL_W / 2) + (offset or 0), 0.5, -math.floor(L.PANEL_H / 2))
    end

    -- Vector ghost silhouette matching preview.png: always visible fallback
    -- when getcustomasset is unavailable or the image fails to load.
    local function makeGhostArt(parent, size, transparency, z)
        local tr = math.clamp(transparency or 0, 0, 1)
        local holder = make("Frame", {
            Name = "GhostArt",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = z or 5,
        }, parent)
        local body = make("Frame", {
            Position = UDim2.new(0.14, 0, 0.06, 0),
            Size = UDim2.new(0.72, 0, 0.82, 0),
            BackgroundColor3 = C.text1,
            BackgroundTransparency = tr,
            BorderSizePixel = 0,
            ZIndex = z or 5,
        }, holder)
        round(body, math.max(4, math.floor(size * 0.32)))
        local eyeW = math.max(2, math.floor(size * 0.20))
        local eyeH = math.max(2, math.floor(size * 0.14))
        local eyeTr = tr > 0.55 and math.min(1, tr + 0.12) or math.min(1, tr + 0.35)
        for _, cfg in ipairs({ { 0.24, -18 }, { 0.56, 18 } }) do
            local eye = make("Frame", {
                Position = UDim2.new(cfg[1], 0, 0.36, 0),
                Size = UDim2.fromOffset(eyeW, eyeH),
                BackgroundColor3 = C.bg,
                BackgroundTransparency = eyeTr,
                BorderSizePixel = 0,
                Rotation = cfg[2],
                ZIndex = (z or 5) + 1,
            }, holder)
            round(eye, 1)
        end
        local mouth = make("Frame", {
            Position = UDim2.new(0.37, 0, 0.60, 0),
            Size = UDim2.new(0.26, 0, 0, math.max(2, math.floor(size * 0.08))),
            BackgroundColor3 = C.bg,
            BackgroundTransparency = eyeTr,
            BorderSizePixel = 0,
            ZIndex = (z or 5) + 1,
        }, holder)
        round(mouth, 1)
        return holder
    end

    -- soft outer glow behind the glass sheet
    local glow = make("Frame", {
        Name = "Glow",
        Position = panelPos(0),
        Size = UDim2.fromOffset(L.PANEL_W, L.PANEL_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 0,
    }, gui)
    round(glow, 8)
    local glowStroke = stroke(glow, C.accent, 0.9, 2)

    local panel = make("Frame", {
        Name = "Main",
        Position = panelPos(0),
        Size = UDim2.fromOffset(L.PANEL_W, L.PANEL_H),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = true,
        Visible = false,
        ZIndex = 1,
    }, gui)
    round(panel, 5)
    stroke(panel, C.accent, 0.84, 1)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 22, 27)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(11, 11, 13)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 7, 8)),
        }),
    }, panel)

    -- liquid-glass light sweep
    local shimmer = make("Frame", {
        Name = "Shimmer",
        Position = UDim2.new(0, -140, 0, 0),
        Size = UDim2.new(0, 110, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, panel)
    make("UIGradient", {
        Rotation = 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.93),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, shimmer)

    -- floating preview images behind the rows (preview.png or vector fallback)
    local function ghost(size, xOff, yPos, transparency)
        if previewAsset ~= "" then
            return make("ImageLabel", {
                Name = "PreviewImage",
                Position = UDim2.new(1, xOff, 0, yPos),
                Size = UDim2.fromOffset(size, size),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Image = previewAsset,
                ImageTransparency = transparency,
                Visible = true,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 2,
            }, panel)
        end
        local art = makeGhostArt(panel, size, transparency, 2)
        art.Position = UDim2.new(1, xOff, 0, yPos)
        return art
    end
    local ghostScale = L.compact and 0.72 or 1
    local ghostA = ghost(math.floor(54 * ghostScale), -math.floor(76 * ghostScale), math.floor(92 * ghostScale), 0.86)
    local ghostB = ghost(math.floor(34 * ghostScale), -math.floor(136 * ghostScale), math.floor(264 * ghostScale), 0.92)
    local ghostC = ghost(math.floor(24 * ghostScale), 12, math.floor(392 * ghostScale), 0.94)

    -- ------------------------------------------------------------------
    -- Header
    -- ------------------------------------------------------------------
    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, L.HEADER_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, panel)

    local logoSize = L.compact and 28 or 32
    local logo = make("Frame", {
        Name = "Logo",
        Position = UDim2.fromOffset(12, math.floor((L.HEADER_H - logoSize) / 2)),
        Size = UDim2.fromOffset(logoSize, logoSize),
        BackgroundColor3 = C.surface4,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, header)
    round(logo, 3)
    stroke(logo, C.line4, 0, 1)
    make("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = ">_",
        Font = FONT_MONO,
        TextSize = L.compact and 12 or 14,
        TextColor3 = C.text1,
        ZIndex = 5,
    }, logo)

    local heroSize = L.compact and 26 or 34
    local headerRight = 104 + heroSize
    make("TextLabel", {
        Position = UDim2.fromOffset(50, L.compact and 4 or 6),
        Size = UDim2.new(1, -headerRight, 0, L.compact and 18 or 20),
        BackgroundTransparency = 1,
        Text = "R Y A N  M O D S",
        Font = FONT_DISPLAY,
        TextSize = L.compact and 14 or 16,
        TextColor3 = C.text1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, header)
    make("TextLabel", {
        Position = UDim2.fromOffset(51, L.compact and 21 or 27),
        Size = UDim2.new(1, -headerRight, 0, 12),
        BackgroundTransparency = 1,
        Text = "// BLOX FRUITS HUB",
        Font = FONT_MONO,
        TextSize = L.compact and 8 or 9,
        TextColor3 = C.text6,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, header)

    local heroGhost
    if previewAsset ~= "" then
        heroGhost = make("ImageLabel", {
            Name = "HeroPreview",
            Position = UDim2.new(1, -(42 + heroSize), 0, math.floor((L.HEADER_H - heroSize) / 2)),
            Size = UDim2.fromOffset(heroSize, heroSize),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = previewAsset,
            Visible = true,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 5,
        }, header)
    else
        heroGhost = makeGhostArt(header, heroSize, 0, 5)
        heroGhost.Position = UDim2.new(1, -(42 + heroSize), 0, math.floor((L.HEADER_H - heroSize) / 2))
    end

    local closeBtn = make("TextButton", {
        Name = "Close",
        Position = UDim2.new(1, -36, 0, math.floor((L.HEADER_H - 24) / 2)),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Color3.fromRGB(36, 19, 21),
        BorderSizePixel = 0,
        Text = "X",
        Font = FONT_MONO,
        TextSize = 12,
        TextColor3 = C.badText,
        AutoButtonColor = false,
        ZIndex = 5,
    }, header)
    round(closeBtn, 3)
    stroke(closeBtn, C.bad, 0.72, 1)

    make("Frame", {
        Position = UDim2.new(0, 0, 0, L.HEADER_H - 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.line2,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, header)
    make("Frame", {
        Position = UDim2.fromOffset(12, L.HEADER_H - 1),
        Size = UDim2.fromOffset(46, 1),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, header)

    -- ------------------------------------------------------------------
    -- Scrollable content
    -- ------------------------------------------------------------------
    local body = make("ScrollingFrame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, L.BODY_TOP),
        Size = UDim2.new(1, 0, 0, L.BODY_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = true,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 4,
    }, panel)
    pcall(function() body.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, body)

    local rows = {}
    local cursor = 8
    local ROW_H, ROW_GAP = L.compact and 27 or 32, L.compact and 3 or 4
    local suppressClickUntil = 0
    local swipeMoved = false
    local showListOverlay, closeListOverlay, updateListOverlay, switchTab
    local scrollTo
    local contentH = 0
    local pages = {}
    local pageH = {}
    local currentPage, currentTab = content, "farm"
    local activeTab = "farm"

    local function beginTab(id)
        currentTab = id
        local page = pages[id]
        if not page then
            page = make("Frame", {
                Name = "Page_" .. id,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 4,
            }, content)
            pages[id] = page
        end
        currentPage = page
        cursor = 8
    end

    local function endTab()
        pageH[currentTab] = cursor + 8
        currentPage.Size = UDim2.new(1, 0, 0, pageH[currentTab])
    end

    -- Tab bar (4 x 2 grid, fixed below the header)
    local TABS = {
        { id = "farm", label = "FARM" },
        { id = "quest", label = "QUEST" },
        { id = "pvp", label = "PVP" },
        { id = "esp", label = "ESP" },
        { id = "tp", label = "TP" },
        { id = "char", label = "CHAR" },
        { id = "world", label = "WORLD" },
        { id = "system", label = "SYS" },
    }
    local tabBar = make("Frame", {
        Name = "TabBar",
        Position = UDim2.fromOffset(0, L.HEADER_H),
        Size = UDim2.new(1, 0, 0, L.TAB_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, panel)
    make("Frame", {
        Position = UDim2.new(0, 0, 0, L.TAB_H - 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.line2,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, tabBar)
    local tabButtons = {}
    local tabGap = 3
    local tabW = math.floor((L.PANEL_W - 24 - tabGap * 3) / 4)
    local tabBtnH = L.compact and 21 or 24
    local tabRowGap = L.compact and 3 or 4
    local tabStartY = L.compact and 3 or 4
    for i, tab in ipairs(TABS) do
        local col = (i - 1) % 4
        local rowIdx = math.floor((i - 1) / 4)
        local btn = make("TextButton", {
            Name = "Tab_" .. tab.id,
            Position = UDim2.fromOffset(12 + col * (tabW + tabGap), tabStartY + rowIdx * (tabBtnH + tabRowGap)),
            Size = UDim2.fromOffset(tabW, tabBtnH),
            BackgroundColor3 = C.rowOff,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            Text = tab.label,
            Font = FONT_MONO,
            TextSize = L.compact and 8 or 9,
            TextColor3 = C.text6,
            AutoButtonColor = false,
            ZIndex = 5,
        }, tabBar)
        round(btn, 3)
        local st = stroke(btn, C.line2, 0.45, 1)
        tabButtons[tab.id] = { button = btn, stroke = st }
        btn.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            if closeListOverlay then closeListOverlay() end
            if switchTab then switchTab(tab.id) end
        end)
    end

    local function sectionTitle(text)
        local row = make("Frame", {
            Position = UDim2.fromOffset(12, cursor),
            Size = UDim2.new(1, -24, 0, 15),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, currentPage)
        make("TextLabel", {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(0, 150, 1, 0),
            BackgroundTransparency = 1,
            Text = ">_  " .. text,
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
        }, row)
        make("Frame", {
            Position = UDim2.new(0, 96, 0.5, 0),
            Size = UDim2.new(1, -96, 0, 1),
            BackgroundColor3 = C.line2,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, row)
        cursor = cursor + 17
    end

    local function flash(row)
        local f = make("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.9,
            BorderSizePixel = 0,
            ZIndex = 12,
        }, row)
        round(f, 3)
        TweenService:Create(f, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1,
        }):Play()
        task.delay(0.32, function()
            if f and f.Parent then f:Destroy() end
        end)
    end

    local refresh

    local function toggleRow(key, labelText)
        local row = make("TextButton", {
            Name = "Row_" .. key,
            Position = UDim2.fromOffset(12, cursor),
            Size = UDim2.new(1, -24, 0, ROW_H),
            BackgroundColor3 = C.rowOff,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4,
        }, currentPage)
        round(row, 3)
        local rowStroke = stroke(row, C.line2, 0.35, 1)

        local bar = make("Frame", {
            Position = UDim2.fromOffset(0, 5),
            Size = UDim2.fromOffset(2, ROW_H - 10),
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, row)

        local lbl = make("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -92, 1, 0),
            BackgroundTransparency = 1,
            Text = string.upper(labelText),
            Font = FONT_DISPLAY,
            TextSize = 11,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)

        local stateLbl = make("TextLabel", {
            Position = UDim2.new(1, -62, 0, 0),
            Size = UDim2.fromOffset(20, ROW_H),
            BackgroundTransparency = 1,
            Text = "OFF",
            Font = FONT_MONO,
            TextSize = 8,
            TextColor3 = C.text8,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 6,
        }, row)

        local track = make("Frame", {
            Position = UDim2.new(1, -40, 0.5, -10),
            Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = C.trackOff,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, row)
        round(track, 4)

        local knob = make("Frame", {
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = C.text8,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, track)
        round(knob, 999)

        rows[key] = {
            button = row, label = labelText, lbl = lbl, state = stateLbl,
            track = track, knob = knob, bar = bar, stroke = rowStroke,
        }

        row.MouseEnter:Connect(function()
            if S[key] then return end
            TweenService:Create(row, TweenInfo.new(0.14), { BackgroundColor3 = C.rowHover, BackgroundTransparency = 0.02 }):Play()
            TweenService:Create(lbl, TweenInfo.new(0.14), { TextColor3 = C.text1 }):Play()
        end)
        row.MouseLeave:Connect(function()
            refresh()
        end)
        row.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
            S[key] = not S[key]
            if key == "autoSpawn" and not S[key] then S.spawnDone = false end
            if key == "autoFarm" then
                farm.key = nil; farm.kills = 0; farm.accepted = false; farm.lastAcceptAt = -1e9
                if not S.autoFarm then S.fighting = false end
            end
            flash(row)
            refresh()
        end)

        cursor = cursor + ROW_H + ROW_GAP
        return row
    end

    local function actionRow(name, labelText, valueText, onHover)
        local row = make("TextButton", {
            Name = "Row_" .. name,
            Position = UDim2.fromOffset(12, cursor),
            Size = UDim2.new(1, -24, 0, ROW_H),
            BackgroundColor3 = C.rowOff,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4,
        }, currentPage)
        round(row, 3)
        local rowStroke = stroke(row, C.line2, 0.35, 1)
        local bar = make("Frame", {
            Position = UDim2.fromOffset(0, 5),
            Size = UDim2.fromOffset(2, ROW_H - 10),
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, row)
        local lbl = make("TextLabel", {
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -112, 1, 0),
            BackgroundTransparency = 1,
            Text = string.upper(labelText),
            Font = FONT_DISPLAY,
            TextSize = 11,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)
        local value = make("TextLabel", {
            Position = UDim2.new(1, -102, 0, 0),
            Size = UDim2.new(0, 92, 1, 0),
            BackgroundTransparency = 1,
            Text = valueText or "",
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.text1,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 6,
        }, row)
        if onHover then
            row.MouseEnter:Connect(function()
                onHover(row, true)
                TweenService:Create(row, TweenInfo.new(0.14), { BackgroundColor3 = C.rowHover, BackgroundTransparency = 0.02 }):Play()
                TweenService:Create(value, TweenInfo.new(0.14), { TextColor3 = C.gold }):Play()
            end)
            row.MouseLeave:Connect(function()
                onHover(row, false)
                refresh()
                TweenService:Create(row, TweenInfo.new(0.14), { BackgroundColor3 = C.rowOff, BackgroundTransparency = 0.1 }):Play()
                TweenService:Create(value, TweenInfo.new(0.14), { TextColor3 = C.text1 }):Play()
            end)
        end
        cursor = cursor + ROW_H + ROW_GAP
        return row, value, lbl, bar, rowStroke
    end

    -- FARM
    beginTab("farm")
    sectionTitle("F A R M")
    local factionRow, factionValue, _, factionBar = actionRow("factionMode", "Faction Mode", "AUTO  >", function(r, on)
        if not on and rows.factionMode then rows.factionMode.bar.BackgroundTransparency = 1 end
    end)
    rows.factionMode = { button = factionRow, value = factionValue, bar = factionBar, isAction = true }
    factionRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        local idx = 1
        for i, v in ipairs(FACTIONS) do if v == S.factionMode then idx = i end end
        S.factionMode = FACTIONS[idx % #FACTIONS + 1]
        flash(factionRow)
        refresh()
    end)
    toggleRow("autoFarm", "Auto Farm Level")
    toggleRow("remoteM1", "Remote M1 (No Click)")
    toggleRow("autoChest", "Auto Chests (No Farm)")
    toggleRow("autoFruit", "Auto Grab Fruit (No Farm)")
    toggleRow("autoScanKill", "Scan & Kill Living Enemies")
    toggleRow("autoBoss", "Auto Boss Farm")
    toggleRow("autoCollect", "Auto Collect Drops")
    endTab()

    -- QUEST
    beginTab("quest")
    sectionTitle("Q U E S T")
    toggleRow("remoteQuest", "Remote Quest Accept")
    local abandonRow, abandonValue, _, abandonBar = actionRow("abandonQuest", "Abandon Current Quest", "GO  >", function(r, on)
        if not on and rows.abandonQuest then rows.abandonQuest.bar.BackgroundTransparency = 1 end
    end)
    rows.abandonQuest = { button = abandonRow, value = abandonValue, bar = abandonBar, isAction = true }
    abandonRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(abandonRow)
        local okA, res = quietInvoke("AbandonQuest")
        S.status = okA and ("Quest abandoned (" .. tostring(res) .. ")") or "Abandon failed"
        refresh()
    end)
    endTab()

    -- PVP
    beginTab("pvp")
    sectionTitle("C O M B A T")
    toggleRow("superAttack", "Super Attack (Ultra Fast)")
    toggleRow("fastAttack", "Fast Attack (No Cooldown)")
    toggleRow("killAura", "Kill Aura (Nearby)")
    toggleRow("aimbotNpc", "Aimbot NPC (Lock + Hit)")
    toggleRow("aimbotPlayer", "Aimbot Player (Lock + Hit)")
    toggleRow("povAim", "POV Aim (First Person)")
    toggleRow("autoCombo", "Auto Combo Skills")
    toggleRow("autoSkillPve", "Auto PvE Skills")
    toggleRow("autoKen", "Auto Ken (Observation)")
    toggleRow("antiStun", "Anti Stun / Ragdoll")
    toggleRow("antiFling", "Anti Fling")
    toggleRow("noCooldown", "No Cooldown (Boost)")
    toggleRow("autoDash", "Auto Dash (Near Enemy)")
    toggleRow("lowHpEscape", "Low HP Escape")
    toggleRow("antiKnockback", "Anti Knockback")
    toggleRow("bountyHunter", "Bounty Hunter Auto Target")
    cursor = cursor + 3

    sectionTitle("H I T B O X")
    toggleRow("hitboxExpand", "Hitbox Expander")
    local hbRow, hbValue, _, hbBar = actionRow("hitboxSize", "Hitbox Size", "35  >", function(r, on)
        if not on and rows.hitboxSize then rows.hitboxSize.bar.BackgroundTransparency = 1 end
    end)
    rows.hitboxSize = { button = hbRow, value = hbValue, bar = hbBar, isAction = true }
    hbRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        local cur = tonumber(S.hitboxSize) or 35
        local idx = 1
        for i, v in ipairs(HITBOX_SIZES) do if v == cur then idx = i end end
        S.hitboxSize = HITBOX_SIZES[idx % #HITBOX_SIZES + 1]
        flash(hbRow)
        refresh()
    end)
    cursor = cursor + 3

    local killList = {}
    local killStopRow, killStopValue, _, killStopBar = actionRow("killStop", "Stop Kill Player", "NONE", function(r, on)
        if not on and rows.killStop then rows.killStop.bar.BackgroundTransparency = 1 end
    end)
    rows.killStop = { button = killStopRow, value = killStopValue, bar = killStopBar, isAction = true }
    killStopRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        stopKillPlayer("Kill Player stopped")
        flash(killStopRow)
        refresh()
    end)
    local killOpenRow, killOpenValue, _, killOpenBar = actionRow("killOpen", "Kill Player (Select)", "OPEN  >", function(r, on)
        if not on and rows.killOpen then rows.killOpen.bar.BackgroundTransparency = 1 end
    end)
    rows.killOpen = { button = killOpenRow, value = killOpenValue, bar = killOpenBar, isAction = true }
    killOpenRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(killOpenRow)
        showListOverlay("kill")
    end)
    endTab()

    -- ESP
    beginTab("esp")
    sectionTitle("E S P")
    toggleRow("espFruit", "ESP Fruit")
    toggleRow("espPlayer", "ESP Player")
    toggleRow("espNpc", "ESP NPC / Enemy")
    toggleRow("espChest", "ESP Chest")
    endTab()

    -- TELEPORT
    beginTab("tp")
    sectionTitle("T E L E P O R T")
    local tpPlayerRow, tpPlayerValue, _, tpPlayerBar = actionRow("tpPlayer", "Teleport Nearest Player", "GO  >", function(r, on)
        if not on and rows.tpPlayer then rows.tpPlayer.bar.BackgroundTransparency = 1 end
    end)
    local tpNpcRow, tpNpcValue, _, tpNpcBar = actionRow("tpNpc", "Teleport Nearest NPC", "GO  >", function(r, on)
        if not on and rows.tpNpc then rows.tpNpc.bar.BackgroundTransparency = 1 end
    end)
    local tpFruitRow, tpFruitValue, _, tpFruitBar = actionRow("tpFruit", "Teleport Nearest Fruit", "GO  >", function(r, on)
        if not on and rows.tpFruit then rows.tpFruit.bar.BackgroundTransparency = 1 end
    end)
    rows.tpPlayer = { button = tpPlayerRow, value = tpPlayerValue, bar = tpPlayerBar, isAction = true }
    rows.tpNpc = { button = tpNpcRow, value = tpNpcValue, bar = tpNpcBar, isAction = true }
    rows.tpFruit = { button = tpFruitRow, value = tpFruitValue, bar = tpFruitBar, isAction = true }
    tpPlayerRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(tpPlayerRow); rows.tpPlayer.bar.BackgroundTransparency = 0
        teleportAction("player")
    end)
    tpNpcRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(tpNpcRow); rows.tpNpc.bar.BackgroundTransparency = 0
        teleportAction("npc")
    end)
    tpFruitRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(tpFruitRow); rows.tpFruit.bar.BackgroundTransparency = 0
        teleportAction("fruit")
    end)

    local teleList = {}
    local tpListRow, tpListValue, _, tpListBar = actionRow("tpList", "Teleport Target List", "OPEN  >", function(r, on)
        if not on and rows.tpList then rows.tpList.bar.BackgroundTransparency = 1 end
    end)
    rows.tpList = { button = tpListRow, value = tpListValue, bar = tpListBar, isAction = true }
    tpListRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(tpListRow)
        showListOverlay("tele")
    end)
    local islandRow, islandValue, _, islandBar = actionRow("tpIsland", "Teleport Island (List)", "OPEN  >", function(r, on)
        if not on and rows.tpIsland then rows.tpIsland.bar.BackgroundTransparency = 1 end
    end)
    rows.tpIsland = { button = islandRow, value = islandValue, bar = islandBar, isAction = true }
    islandRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(islandRow)
        S.teleMode = "island"
        showListOverlay("tele")
    end)
    toggleRow("instantTp", "Instant Teleport")
    endTab()

    -- CHARACTER
    beginTab("char")
    sectionTitle("C H A R A C T E R")
    toggleRow("autoStats", "Auto Stats")
    local statRow, statValue, statLbl, statBar, statStroke = actionRow("stat", "Stat Allocation", "MELEE  >", function(r, on)
        if not on then rows.stat.bar.BackgroundTransparency = S.autoStats and 0 or 1 end
    end)
    statRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.statIndex = (S.statIndex % #STAT_LIST) + 1
        flash(statRow)
        refresh()
    end)
    rows.stat = { button = statRow, value = statValue, lbl = statLbl, bar = statBar, stroke = statStroke }

    toggleRow("walkSpeedOn", "Walk Speed (On/Off)")
    local speedRow, speedValue, _, speedBar = actionRow("speed", "Speed Value", "320  >", function(r, on)
        if not on and rows.speed then rows.speed.bar.BackgroundTransparency = 1 end
    end)
    rows.speed = { button = speedRow, value = speedValue, bar = speedBar, isAction = true }
    speedRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.speedIndex = (S.speedIndex % #SPEED_LIST) + 1
        S.speed = SPEED_LIST[S.speedIndex]
        flash(speedRow)
        refresh()
    end)

    toggleRow("fly", "Fly (WASD / Space)")
    local flyUpRow, flyUpValue, _, flyUpBar = actionRow("flyUp", "Fly Up (Mobile)", "UP  >", function(r, on)
        if not on and rows.flyUp then rows.flyUp.bar.BackgroundTransparency = 1 end
    end)
    rows.flyUp = { button = flyUpRow, value = flyUpValue, bar = flyUpBar, isAction = true }
    flyUpRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.fly = true
        S.flyVertical = 1
        S.flyVerticalAt = clock()
        flash(flyUpRow)
        refresh()
    end)
    local flyDownRow, flyDownValue, _, flyDownBar = actionRow("flyDown", "Fly Down (Mobile)", "DOWN  >", function(r, on)
        if not on and rows.flyDown then rows.flyDown.bar.BackgroundTransparency = 1 end
    end)
    rows.flyDown = { button = flyDownRow, value = flyDownValue, bar = flyDownBar, isAction = true }
    flyDownRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.fly = true
        S.flyVertical = -1
        S.flyVerticalAt = clock()
        flash(flyDownRow)
        refresh()
    end)
    toggleRow("highJump", "High Jump")
    local jumpRow, jumpValue, _, jumpBar = actionRow("jumpPower", "Jump Power", "100  >", function(r, on)
        if not on and rows.jumpPower then rows.jumpPower.bar.BackgroundTransparency = 1 end
    end)
    rows.jumpPower = { button = jumpRow, value = jumpValue, bar = jumpBar, isAction = true }
    jumpRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        local cur = tonumber(S.jumpPower) or 100
        local idx = 1
        for i, v in ipairs(JUMP_POWERS) do if v == cur then idx = i end end
        S.jumpPower = JUMP_POWERS[idx % #JUMP_POWERS + 1]
        flash(jumpRow)
        refresh()
    end)
    toggleRow("invisible", "Invisibility (Ghost)")
    toggleRow("autoHaki", "Auto Haki (Buso)")
    toggleRow("autoSpawn", "Auto Set Spawn")
    toggleRow("autoEquipMelee", "Auto Equip Melee")
    endTab()

    -- WORLD
    beginTab("world")
    sectionTitle("W O R L D")
    toggleRow("fullbright", "Fullbright")
    toggleRow("noFog", "No Fog")
    toggleRow("lowGraphics", "Low Graphics (FPS)")
    toggleRow("infJump", "Infinite Jump")
    toggleRow("noClip", "No Clip")
    toggleRow("hidePlayers", "Hide Other Players")
    toggleRow("timeStop", "Time Stop (Freeze World)")
    local rewindRow, rewindValue, _, rewindBar = actionRow("rewind", "Time Rewind (Back 5s)", "GO  >", function(r, on)
        if not on and rows.rewind then rows.rewind.bar.BackgroundTransparency = 1 end
    end)
    rows.rewind = { button = rewindRow, value = rewindValue, bar = rewindBar, isAction = true }
    rewindRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(rewindRow)
        rewindAction()
    end)
    endTab()

    -- SYSTEM
    beginTab("system")
    sectionTitle("S Y S T E M")
    toggleRow("stealth", "Stealth / Anti-Scan")
    toggleRow("antiAfk", "Anti AFK")
    toggleRow("antiKick", "Anti Kick")
    toggleRow("autoRejoinDeath", "Auto Rejoin on Death")
    local rejoinRow, rejoinValue, _, rejoinBar = actionRow("rejoin", "Rejoin Server", "GO  >", function(r, on)
        if not on and rows.rejoin then rows.rejoin.bar.BackgroundTransparency = 1 end
    end)
    rows.rejoin = { button = rejoinRow, value = rejoinValue, bar = rejoinBar, isAction = true }
    rejoinRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(rejoinRow)
        S.status = "Rejoining server..."
        pcall(function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
    local hopRow, hopValue, _, hopBar = actionRow("serverHop", "Server Hop (Low Pop)", "GO  >", function(r, on)
        if not on and rows.serverHop then rows.serverHop.bar.BackgroundTransparency = 1 end
    end)
    rows.serverHop = { button = hopRow, value = hopValue, bar = hopBar, isAction = true }
    hopRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(hopRow)
        serverHop()
    end)
    endTab()

    -- ------------------------------------------------------------------
    -- Shared popup list box (Teleport targets / Kill Player targets)
    -- ------------------------------------------------------------------
    local listMode = nil
    local listOverlay = make("Frame", {
        Name = "TargetListOverlay",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(L.PANEL_W - 12, L.listOverlayH),
        BackgroundColor3 = C.surface1,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 60,
    }, panel)
    round(listOverlay, 5)
    stroke(listOverlay, C.accent, 0.45, 1.2)
    local listTitle = make("TextLabel", {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -108, 0, 20),
        BackgroundTransparency = 1,
        Text = "TARGET LIST",
        Font = FONT_MONO,
        TextSize = L.compact and 10 or 11,
        TextColor3 = C.text1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 63,
    }, listOverlay)
    local listSub = make("TextLabel", {
        Position = UDim2.fromOffset(12, 25),
        Size = UDim2.new(1, -24, 0, 12),
        BackgroundTransparency = 1,
        Text = "Tap a target to select",
        Font = FONT_MONO,
        TextSize = 8,
        TextColor3 = C.text6,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 63,
    }, listOverlay)
    local listNextBtn = make("TextButton", {
        Position = UDim2.new(1, -82, 0, 7),
        Size = UDim2.fromOffset(38, 22),
        BackgroundColor3 = C.rowOff,
        BorderSizePixel = 0,
        Text = "TYPE",
        Font = FONT_MONO,
        TextSize = 8,
        TextColor3 = C.text3,
        AutoButtonColor = false,
        ZIndex = 64,
    }, listOverlay)
    round(listNextBtn, 3)
    stroke(listNextBtn, C.line2, 0.35, 1)
    local listCloseBtn = make("TextButton", {
        Position = UDim2.new(1, -40, 0, 7),
        Size = UDim2.fromOffset(30, 22),
        BackgroundColor3 = C.rowOff,
        BorderSizePixel = 0,
        Text = "X",
        Font = FONT_MONO,
        TextSize = 10,
        TextColor3 = C.badText,
        AutoButtonColor = false,
        ZIndex = 64,
    }, listOverlay)
    round(listCloseBtn, 3)
    stroke(listCloseBtn, C.line2, 0.35, 1)

    local listEntries = {}
    for i = 1, 8 do
        local btn = make("TextButton", {
            Name = "ListEntry" .. i,
            Position = UDim2.fromOffset(10, L.listEntryTop + (i - 1) * L.listEntryStep),
            Size = UDim2.new(1, -20, 0, L.listEntryH),
            BackgroundColor3 = C.rowOff,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 62,
        }, listOverlay)
        round(btn, 3)
        stroke(btn, C.line2, 0.45, 1)
        local lbl = make("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 1, 0),
            BackgroundTransparency = 1,
            Text = "—",
            Font = FONT_DISPLAY,
            TextSize = L.compact and 10 or 11,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 63,
        }, btn)
        listEntries[i] = { button = btn, lbl = lbl }
    end
    local listRefreshBtn = make("TextButton", {
        Position = UDim2.fromOffset(10, L.listRefreshY),
        Size = UDim2.new(1, -20, 0, L.listRefreshH),
        BackgroundColor3 = C.rowHover,
        BorderSizePixel = 0,
        Text = "REFRESH LIST",
        Font = FONT_MONO,
        TextSize = 9,
        TextColor3 = C.text1,
        AutoButtonColor = false,
        ZIndex = 63,
    }, listOverlay)
    round(listRefreshBtn, 3)
    stroke(listRefreshBtn, C.line2, 0.3, 1)

    local function trimName(name, maxLen)
        local nm = tostring(name or "?")
        if #nm > maxLen then nm = string.sub(nm, 1, maxLen - 1) .. "…" end
        return nm
    end

    updateListOverlay = function()
        if not listMode then return end
        if listMode == "kill" then
            listTitle.Text = "KILL PLAYER LIST"
            listSub.Text = "Tap a player to teleport + attack continuously"
            listNextBtn.Visible = false
            for i = 1, 8 do
                local entry = listEntries[i]
                local row = killList[i]
                if row then
                    entry.lbl.Text = string.format("%s  HP %d  [%dm]", trimName(row.name, 14), math.floor(row.hp), math.floor(row.dist or 0))
                    entry.lbl.TextColor3 = C.text1
                    entry.button.BackgroundTransparency = 0.05
                else
                    entry.lbl.Text = "—"
                    entry.lbl.TextColor3 = C.text8
                    entry.button.BackgroundTransparency = 0.35
                end
            end
        else
            listTitle.Text = string.upper(S.teleMode) .. " TELEPORT LIST"
            listSub.Text = "Tap a target to teleport"
            listNextBtn.Visible = true
            for i = 1, 8 do
                local entry = listEntries[i]
                local row = teleList[i]
                if row then
                    entry.lbl.Text = string.format("%s  [%dm]", trimName(row.name, 20), math.floor(row.dist or 0))
                    entry.lbl.TextColor3 = C.text1
                    entry.button.BackgroundTransparency = 0.05
                else
                    entry.lbl.Text = "—"
                    entry.lbl.TextColor3 = C.text8
                    entry.button.BackgroundTransparency = 0.35
                end
            end
        end
    end

    closeListOverlay = function()
        listMode = nil
        listOverlay.Visible = false
    end

    showListOverlay = function(mode)
        listMode = mode
        if mode == "kill" then
            killList = collectKillPlayers()
        else
            teleList = collectTeleTargets(S.teleMode)
        end
        updateListOverlay()
        listOverlay.Visible = true
    end

    for i = 1, 8 do
        local btn = listEntries[i].button
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = C.rowHover, BackgroundTransparency = 0.02 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = C.rowOff, BackgroundTransparency = 0.05 }):Play()
        end)
        btn.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            if listMode == "kill" then
                local entry = killList[i]
                if not entry then S.status = "Kill Player: slot empty"; return end
                if startKillPlayer(entry.player) then closeListOverlay() end
            elseif listMode == "tele" then
                local entry = teleList[i]
                if not entry then S.status = "Teleport list: slot empty"; return end
                closeListOverlay()
                teleportToEntry(entry)
            end
        end)
    end
    listNextBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        local order = { "player", "npc", "fruit", "island" }
        local idx = 1
        for i, v in ipairs(order) do if v == S.teleMode then idx = i end end
        S.teleMode = order[idx % #order + 1]
        teleList = collectTeleTargets(S.teleMode)
        updateListOverlay()
    end)
    listRefreshBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        if listMode == "kill" then
            killList = collectKillPlayers()
        else
            teleList = collectTeleTargets(S.teleMode)
        end
        updateListOverlay()
    end)
    listCloseBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        closeListOverlay()
    end)

    local function applyPageHeight()
        contentH = pageH[activeTab] or 0
        content.Size = UDim2.new(1, 0, 0, contentH)
        body.CanvasSize = UDim2.new(0, 0, 0, contentH)
    end

    switchTab = function(id)
        if not pages[id] then return end
        activeTab = id
        for pid, page in pairs(pages) do page.Visible = (pid == id) end
        for pid, info in pairs(tabButtons) do
            local on = pid == id
            info.button.BackgroundColor3 = on and C.rowOn or C.rowOff
            info.button.BackgroundTransparency = on and 0.02 or 0.15
            info.button.TextColor3 = on and C.accent or C.text6
            info.stroke.Color = on and C.accent or C.line2
            info.stroke.Transparency = on and 0.35 or 0.45
        end
        applyPageHeight()
        if scrollTo then scrollTo(0) end
    end
    applyPageHeight()

    -- custom scrollbar thumb
    local scrollThumb = make("Frame", {
        Name = "ScrollThumb",
        Position = UDim2.new(1, -5, 0, L.TRACK_TOP),
        Size = UDim2.fromOffset(2, 48),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
    }, panel)
    round(scrollThumb, 999)

    -- ------------------------------------------------------------------
    -- Footer: live status + unload
    -- ------------------------------------------------------------------
    local footer = make("Frame", {
        Name = "Footer",
        Position = UDim2.new(0, 0, 1, -L.FOOTER_H),
        Size = UDim2.new(1, 0, 0, L.FOOTER_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, panel)
    make("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.line2,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, footer)

    local statusBox = make("Frame", {
        Name = "StatusBox",
        Position = UDim2.fromOffset(12, L.statusY),
        Size = UDim2.new(1, -24, 0, L.statusH),
        BackgroundColor3 = C.surface1,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, footer)
    round(statusBox, 3)
    stroke(statusBox, C.line2, 0.2, 1)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 18, 22)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 9, 11)),
        }),
    }, statusBox)
    make("Frame", {
        Position = UDim2.fromOffset(0, 5),
        Size = UDim2.fromOffset(2, L.statusH - 10),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, statusBox)
    local statusLabel = make("TextLabel", {
        Position = UDim2.fromOffset(10, 2),
        Size = UDim2.new(1, -18, 1, -4),
        BackgroundTransparency = 1,
        Text = ">_ BOOTING...",
        Font = FONT_MONO,
        TextSize = L.compact and 8 or 10,
        TextColor3 = C.text4,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
    }, statusBox)

    local unloadBtn = make("TextButton", {
        Name = "Unload",
        Position = UDim2.fromOffset(12, L.unloadY),
        Size = UDim2.new(1, -24, 0, L.unloadH),
        BackgroundColor3 = C.danger,
        BorderSizePixel = 0,
        Text = "UNLOAD   //   >_",
        Font = FONT_DISPLAY,
        TextSize = L.compact and 10 or 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
        ZIndex = 4,
    }, footer)
    round(unloadBtn, 3)
    stroke(unloadBtn, Color3.fromRGB(255, 255, 255), 0.8, 1)
    unloadBtn.MouseEnter:Connect(function()
        TweenService:Create(unloadBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(255, 82, 86) }):Play()
    end)
    unloadBtn.MouseLeave:Connect(function()
        TweenService:Create(unloadBtn, TweenInfo.new(0.14), { BackgroundColor3 = C.danger }):Play()
    end)

    -- corner tech brackets
    local function bracket(pos, size, anchor)
        return make("Frame", {
            Position = pos,
            Size = size,
            AnchorPoint = anchor or Vector2.new(0, 0),
            BackgroundColor3 = C.accent,
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            ZIndex = 8,
        }, panel)
    end
    bracket(UDim2.fromOffset(0, 0), UDim2.fromOffset(12, 1))
    bracket(UDim2.fromOffset(0, 0), UDim2.fromOffset(1, 12))
    bracket(UDim2.new(1, 0, 1, 0), UDim2.fromOffset(12, 1), Vector2.new(1, 1))
    bracket(UDim2.new(1, 0, 1, 0), UDim2.fromOffset(1, 12), Vector2.new(1, 1))

    refresh = function()
        for key, info in pairs(rows) do
            if key ~= "stat" and type(info) == "table" and info.button and info.label then
                local on = S[key] and true or false
                info.lbl.Text = string.upper(info.label)
                info.lbl.TextColor3 = on and C.text1 or C.text3
                info.button.BackgroundColor3 = on and C.rowOn or C.rowOff
                info.button.BackgroundTransparency = 0.05
                if info.stroke then
                    info.stroke.Color = on and C.accent or C.line2
                    info.stroke.Transparency = on and 0.45 or 0.35
                end
                info.bar.BackgroundTransparency = on and 0 or 1
                info.state.Text = on and "ON" or "OFF"
                info.state.TextColor3 = on and C.accent or C.text8
                info.track.BackgroundColor3 = on and C.accent or C.trackOff
                info.knob.BackgroundColor3 = on and C.accentInk or C.text8
                local goal = UDim2.new(0, on and 20 or 2, 0, 2)
                TweenService:Create(info.knob, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = goal }):Play()
            end
        end
        if rows.stat then
            rows.stat.value.Text = string.upper(STAT_LIST[S.statIndex]) .. "  >"
            local statOn = S.autoStats and true or false
            rows.stat.lbl.TextColor3 = statOn and C.text1 or C.text3
            rows.stat.lbl.Text = "STAT ALLOCATION"
            rows.stat.bar.BackgroundTransparency = statOn and 0 or 1
            rows.stat.stroke.Color = statOn and C.accent or C.line2
            rows.stat.stroke.Transparency = statOn and 0.45 or 0.35
        end
        if rows.speed then
            rows.speed.value.Text = tostring(S.speed) .. "  >"
        end
        if rows.factionMode then
            rows.factionMode.value.Text = string.upper(tostring(S.factionMode or "auto")) .. "  >"
        end
        if rows.hitboxSize then
            rows.hitboxSize.value.Text = tostring(S.hitboxSize or 35) .. "  >"
        end
        if rows.jumpPower then
            rows.jumpPower.value.Text = tostring(S.jumpPower or 100) .. "  >"
        end
        if rows.killStop then
            if S.killTargetName then
                local nm = tostring(S.killTargetName)
                if #nm > 12 then nm = string.sub(nm, 1, 11) .. "…" end
                rows.killStop.value.Text = "STOP " .. nm
                rows.killStop.value.TextColor3 = C.badText
            else
                rows.killStop.value.Text = "NONE"
                rows.killStop.value.TextColor3 = C.text8
            end
        end
        for _, name in ipairs({ "tpPlayer", "tpNpc", "tpFruit", "tpList", "tpIsland", "speed", "abandonQuest", "killStop", "killOpen", "rewind", "rejoin", "flyUp", "flyDown", "factionMode", "hitboxSize", "jumpPower", "serverHop" }) do
            local info = rows[name]
            if info and info.button then
                if not info.hovered then
                    info.button.BackgroundColor3 = C.rowOff
                    info.button.BackgroundTransparency = 0.1
                    if info.bar then info.bar.BackgroundTransparency = 1 end
                    if info.value then info.value.TextColor3 = C.text1 end
                end
            end
        end
        if listMode then updateListOverlay() end
    end
    refresh()

    local function refreshTeleList()
        teleList = collectTeleTargets(S.teleMode)
        if listMode == "tele" then updateListOverlay() end
    end
    local function refreshKillList()
        killList = collectKillPlayers()
        if listMode == "kill" then updateListOverlay() end
    end

    -- ------------------------------------------------------------------
    -- Floating preview launcher (drag + tap to open)
    -- ------------------------------------------------------------------
    local iconBtn = make("TextButton", {
        Name = "RyanIcon",
        Position = UDim2.new(1, -74, 0.32, 0),
        Size = UDim2.fromOffset(54, 54),
        BackgroundColor3 = C.surface4,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = true,
        ZIndex = 30,
    }, gui)
    round(iconBtn, 14)
    local iconStroke = stroke(iconBtn, C.accent, 0.5, 1.5)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 52)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 19)),
        }),
    }, iconBtn)
    make("TextLabel", {
        Position = UDim2.fromOffset(4, 1),
        Size = UDim2.fromOffset(20, 12),
        BackgroundTransparency = 1,
        Text = ">_",
        Font = FONT_MONO,
        TextSize = 9,
        TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 33,
    }, iconBtn)
    local iconGhost = make("Frame", {
        Name = "IconPreview",
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.fromOffset(38, 36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 31,
    }, iconBtn)
    local iconVec = makeGhostArt(iconGhost, 34, 0, 31)
    iconVec.Position = UDim2.fromOffset(2, 1)
    L.iconVec = iconVec
    if previewAsset ~= "" then
        local img = make("ImageLabel", {
            Name = "IconImage",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(38, 36),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = previewAsset,
            ImageTransparency = 0,
            Visible = false,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 32,
        }, iconGhost)
        L.iconImage = img
    end
    make("TextLabel", {
        Position = UDim2.new(0, 0, 1, -11),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundTransparency = 1,
        Text = "R Y A N",
        Font = FONT_MONO,
        TextSize = 7,
        TextColor3 = C.text4,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 33,
    }, iconBtn)

    local panelOpen = false

    local function showPanel()
        if panelOpen then return end
        panelOpen = true
        iconBtn.Visible = false
        panel.Visible = true
        panel.Position = panelPos(28)
        glow.Position = panel.Position
        glow.Visible = true
        TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = panelPos(0),
        }):Play()
    end

    local function hidePanel()
        if not panelOpen then return end
        panelOpen = false
        if closeListOverlay then closeListOverlay() end
        iconBtn.Visible = true
        local tween = TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = panelPos(28),
        })
        tween:Play()
        pcall(function()
            tween.Completed:Connect(function()
                if not panelOpen then panel.Visible = false end
            end)
        end)
        task.delay(0.24, function()
            if not panelOpen and panel then panel.Visible = false end
        end)
    end

    local function togglePanel()
        if panelOpen then hidePanel() else showPanel() end
    end

    -- dragging state
    local dragging, dragStart, startPos = false, nil, nil
    local iconInput, iconMoved, iconStartUser, iconStartPos = nil, false, nil, nil

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    iconBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            iconInput = input
            iconMoved = false
            iconStartUser = input.Position
            local absOk, absPos = pcall(function() return iconBtn.AbsolutePosition end)
            if absOk and absPos and type(absPos.X) == "number" then
                iconStartPos = absPos
            else
                local vp = viewportSize()
                iconStartPos = Vector2.new(vp.X + iconBtn.Position.X.Offset, iconBtn.Position.Y.Scale * vp.Y + iconBtn.Position.Y.Offset)
            end
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End and iconInput == input then
                    local wasMoved = iconMoved
                    iconInput = nil
                    if not wasMoved and S.running then togglePanel() end
                end
            end)
        end
    end)

    scrollTo = function(y)
        local winY = L.BODY_H
        pcall(function()
            local w = body.AbsoluteWindowSize
            if w and type(w.Y) == "number" and w.Y > 0 then winY = w.Y end
        end)
        local maxScroll = math.max(0, contentH - winY)
        local cy = math.clamp(y, 0, maxScroll)
        body.CanvasPosition = Vector2.new(0, cy)
    end
    switchTab("farm")

    local function scrollBy(delta)
        scrollTo(body.CanvasPosition.Y + delta)
    end

    local inputConn = UserInputService.InputChanged:Connect(function(input)
        -- header drag
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
        -- ghost icon drag
        if iconInput and (input == iconInput or input.UserInputType == Enum.UserInputType.Touch)
            and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - iconStartUser
            if math.abs(delta.X) + math.abs(delta.Y) > 8 then iconMoved = true end
            local vp = viewportSize()
            local x = math.clamp(iconStartPos.X + delta.X, 4, math.max(4, vp.X - 58))
            local y = math.clamp(iconStartPos.Y + delta.Y, 4, math.max(4, vp.Y - 58))
            iconBtn.Position = UDim2.new(0, x, 0, y)
        end
        -- mouse wheel scroll (touch scrolling is handled natively by the
        -- ScrollingFrame, which is reliable under mobile game controls)
        if input.UserInputType == Enum.UserInputType.MouseWheel and panelOpen and not listMode then
            scrollBy(-input.Position.Y * 56)
        end
    end)

    closeBtn.MouseEnter:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(70, 28, 31) }):Play()
    end)
    closeBtn.MouseLeave:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(36, 19, 21) }):Play()
    end)

    -- hover status for action rows (value read in refresh)
    for _, name in ipairs({ "tpPlayer", "tpNpc", "tpFruit", "tpList", "speed", "abandonQuest", "killStop", "killOpen", "rewind", "rejoin", "flyUp", "flyDown" }) do
        local info = rows[name]
        info.button.MouseEnter:Connect(function() info.hovered = true end)
        info.button.MouseLeave:Connect(function() info.hovered = false end)
    end

    local t0 = clock()
    local lastStatus = 0
    local lastTele = -10
    local statusConn
    statusConn = RunService.Heartbeat:Connect(function()
        if not gui.Parent then
            if statusConn then statusConn:Disconnect() end
            return
        end
        local now = clock() - t0

        -- shimmer sweep (clipped by the panel)
        local period = 4.4
        local phase = (now % period) / period
        shimmer.Position = UDim2.new(0, -140 + phase * (L.PANEL_W + 180), 0, 0)

        -- preview images float and tilt
        ghostA.Position = UDim2.new(1, -68 + math.sin(now * 0.9) * 5, 0, 92 + math.sin(now * 1.4) * 8)
        ghostA.Rotation = math.sin(now * 0.8) * 9
        ghostB.Position = UDim2.new(1, -128 + math.sin(now * 1.1 + 1.7) * 6, 0, 264 + math.sin(now * 1.6 + 0.5) * 7)
        ghostB.Rotation = math.sin(now * 1.0 + 2.1) * 12
        ghostC.Position = UDim2.new(0, 20 + math.sin(now * 0.7 + 3.0) * 5, 0, 392 + math.sin(now * 1.3 + 1.0) * 6)
        ghostC.Rotation = math.sin(now * 0.9 + 0.7) * 10
        heroGhost.Position = UDim2.new(1, -82, 0, 9 + math.sin(now * 2.2) * 3)
        heroGhost.Rotation = math.sin(now * 1.7) * 10

        -- preview launcher bob + pulse
        iconGhost.Position = UDim2.fromOffset(8, 4 + math.sin(now * 2.4) * 1.5)
        iconGhost.Rotation = math.sin(now * 1.8) * 7
        if L.iconImage and now - (L.iconCheckAt or -1e9) > 0.4 then
            L.iconCheckAt = now
            local okLoad, loaded = pcall(function() return L.iconImage:IsLoaded() end)
            local isLoaded = okLoad and loaded == true
            L.iconImage.Visible = isLoaded
            if L.iconVec then L.iconVec.Visible = not isLoaded end
        end
        iconStroke.Transparency = 0.42 + math.sin(now * 2.6) * 0.2
        iconBtn.BackgroundTransparency = 0.04 + math.sin(now * 1.5) * 0.03

        -- glow pulse follows panel
        glow.Position = panel.Position
        glow.Visible = panelOpen
        glowStroke.Transparency = 0.87 + math.sin(now * 2.1) * 0.06

        -- custom scrollbar
        if panelOpen then
            local winY = L.BODY_H
            pcall(function()
                local w = body.AbsoluteWindowSize
                if w and type(w.Y) == "number" and w.Y > 0 then winY = w.Y end
            end)
            if contentH > winY then
                scrollThumb.Visible = true
                local maxScroll = math.max(1, contentH - winY)
                local thumbH = math.max(28, L.TRACK_H * (winY / contentH))
                local frac = math.clamp(body.CanvasPosition.Y / maxScroll, 0, 1)
                scrollThumb.Size = UDim2.new(0, 2, 0, thumbH)
                scrollThumb.Position = UDim2.new(1, -5, 0, L.TRACK_TOP + frac * (L.TRACK_H - thumbH))
            else
                scrollThumb.Visible = false
            end
        else
            scrollThumb.Visible = false
        end

        if panelOpen and now - lastTele >= 0.7 then
            lastTele = now
            pcall(refreshTeleList)
            pcall(refreshKillList)
        end

        if now - lastStatus >= 0.12 then
            lastStatus = now
            local aimTxt = aim.target and ("  AIM:" .. tostring(aim.target.Name)) or ""
            local killTxt = S.killTargetName and ("  KILL:" .. tostring(S.killTargetName)) or ""
            statusLabel.Text = string.format(
                ">_ SEA %d // %s // LV %s // QUEST %s%s%s\n%s",
                S.sea, string.upper(tostring(currentFaction() or "?")), tostring(S.level ~= 0 and S.level or "?"), tostring(S.lastQuestResult), aimTxt, killTxt, tostring(S.status)
            )
        end
    end)

    local stealthWasOn = S.stealth
    local function stop()
        if not S.running then return end
        S.running = false
        S.autoFarm = false
        S.aimbotNpc = false
        S.aimbotPlayer = false
        S.espFruit = false
        S.espPlayer = false
        S.espNpc = false
        S.espChest = false
        S.fastAttack = false
        S.superAttack = false
        S.hitboxExpand = false
        S.autoEquipMelee = false
        S.autoSkillPve = false
        S.antiStun = false
        S.antiFling = false
        S.noCooldown = false
        S.highJump = false
        S.instantTp = false
        S.antiKick = false
        S.autoDash = false
        S.autoRejoinDeath = false
        S.killAura = false
        S.povAim = false
        S.autoScanKill = false
        S.autoBoss = false
        S.autoCollect = false
        S.autoCombo = false
        S.autoKen = false
        S.lowHpEscape = false
        S.antiKnockback = false
        S.bountyHunter = false
        S.walkSpeedOn = false
        S.fly = false
        S.invisible = false
        S.timeStop = false
        S.fullbright = false
        S.noFog = false
        S.lowGraphics = false
        S.infJump = false
        S.noClip = false
        S.hidePlayers = false
        pcall(function() if statusConn then statusConn:Disconnect() end end)
        pcall(function() if inputConn then inputConn:Disconnect() end end)
        pcall(function() if swipeBegan then swipeBegan:Disconnect() end end)
        pcall(function() if swipeEnded then swipeEnded:Disconnect() end end)
        pcall(function() if S.idledConn then S.idledConn:Disconnect() end end)
        pcall(function() if S.aimConn then S.aimConn:Disconnect() end end)
        pcall(function() if S.jumpConn then S.jumpConn:Disconnect() end end)
        pcall(function() stopKillPlayer() end)
        pcall(function() cleanupFly() end)
        pcall(function() restoreTimeStop() end)
        pcall(function() cleanupEsp() end)
        pcall(function() restorePov() end)
        pcall(function() restoreHitboxes() end)
        pcall(function() applyExtras() end)
        pcall(function() noclip(false) end)
        pcall(function() if S.stealthHook then S.stealthHook = nil end end)
        pcall(function() gui:Destroy() end)
        if env.RyanBF then env.RyanBF = nil end
        if not stealthWasOn then print("[RYAN MODS] stopped") end
    end
    closeBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(closeBtn)
        hidePanel()
    end)
    unloadBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(unloadBtn)
        stop()
    end)
    return stop, togglePanel, iconBtn
end

-- ---------------------------------------------------------------------------
-- Boot
-- ---------------------------------------------------------------------------

S.sea = detectSea()
S.level = readLevel() or 0
S.status = "Ready — turn on Auto Farm Level"

local stop = buildGui()
startThreads()

local exposedStop = stop
if type(newcclosure) == "function" then
    local okC, wrapped = pcall(newcclosure, stop)
    if okC and type(wrapped) == "function" then exposedStop = wrapped end
end
env.RyanBF = { stop = exposedStop, state = S }
if S.stealth then
    env["_" .. tostring(math.random(100000, 999999))] = env.RyanBF
end
if not S.stealth then
    print(string.format("[RYAN MODS] loaded | place=%s | sea=%s | CommF=%s", tostring(game.PlaceId), tostring(S.sea), tostring(getCommF() ~= nil)))
end
