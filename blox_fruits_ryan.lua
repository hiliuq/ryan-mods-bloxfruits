--[[
  Ryan Blox Fruits Hub
  Keyless, self-contained Blox Fruits automation menu.
  - Auto Farm Level  : gather mobs to one point + remote M1 / click fallback
  - Auto Stats / Haki / Set Spawn / Chests / Fruit grab / Anti AFK
  Runs in any Luau executor with standard Roblox APIs (Instance, task, getgenv optional).

  Stop: getgenv().RyanBF.stop()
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
    -- v8 additions
    lang = "vi",
    autoUnstuck = false,
    unstuckDelay = 2,
    smartQuest = false,
    multiTarget = false,
    multiTargetRadius = 60,
    bossTimer = false,
    bossRespawnSec = 120,
    stats = { kills = 0, quests = 0, startedAt = 0, lastKillAt = 0 },
    profile = "DEFAULT",
    panic = false,
    lowFx = false,
    aimPredictOn = false,
    aimPredict = 0.2,
    aimFovOn = false,
    aimFovSize = 220,
    aimSmooth = 0.35,
    aimMaxAngle = 120,
    autoDodge = false,
    targetIgnoreTeam = true,
    targetIgnoreSafe = true,
    targetPriority = "nearest",
    targetWhitelist = {},
    targetBlacklist = {},
    espTracer = false,
    clickTp = false,
    fruitAlert = false,
    comboPreset = 1,
    comboDelay = 0.15,
    customCombo = "Z,X,C,V",
    waypoints = {},
    wpSort = "name",
    bossRespawn = {},
    espEntries = {},
    -- v10: ultra combat, stand-still gather, browser hubs, 31 utilities
    ultraKillAura = false,
    ultraFastAttack = false,
    hitboxSuper = false,
    hitboxSuperSize = 90,
    gatherMobs = false,
    gatherRadius = 150,
    gatherSpeed = 120,
    gatherCount = 0,
    gatherAnchor = nil,
    gatherPoint = nil,
    gatherAnchorMob = nil,
    gatherFocus = nil,
    autoCombat = true,
    currentFarmKey = nil,
    currentFarmMob = nil,
    webHistory = {},
    webNav = {},
    webHubMode = "youtube",
    hudInfo = false,
    hideAccessories = false,
    muteGame = false,
    freezeChar = false,
    autoClicker = false,
    minimalUi = false,
    cameraFov = 70,
    lastResult = "",
    lastCopied = "",
    lastOpenedUrl = "",
    -- v11: 150-feature suite + safe elevated gather anchor
    gatherHeight = 24,
    farmAllBosses = false,
    farmElite = false,
    farmCakePrince = false,
    farmRipIndra = false,
    farmDarkbeard = false,
    farmSoulReaper = false,
    farmTyrant = false,
    autoMastery = false,
    masteryMode = "Sword",
    farmBone = false,
    farmEctoplasm = false,
    farmCocoa = false,
    farmCandy = false,
    farmSeaBeast = false,
    farmLeviathan = false,
    farmTerrorShark = false,
    farmShark = false,
    farmGhostShip = false,
    autoQuest = false,
    autoNewWorld = false,
    autoThirdSea = false,
    autoBartilo = false,
    autoColosseum = false,
    autoSaber = false,
    autoPole = false,
    autoSaw = false,
    autoWarden = false,
    autoSwanGlasses = false,
    styleSuperhuman = false,
    styleDeathStep = false,
    styleSharkman = false,
    styleElectricClaw = false,
    styleDragonTalon = false,
    styleGodhuman = false,
    styleSanguine = false,
    weaponCDK = false,
    weaponTTK = false,
    weaponHallow = false,
    weaponTushita = false,
    weaponYama = false,
    weaponRengoku = false,
    weaponBuddy = false,
    weaponCanvander = false,
    weaponSpikey = false,
    weaponDarkDagger = false,
    weaponSoulGuitar = false,
    weaponKabucha = false,
    weaponAcidum = false,
    weaponSerpent = false,
    buyLegendarySwords = false,
    upgradeWeapons = false,
    enchantWeapons = false,
    raceV2 = false,
    raceV3 = false,
    findMirage = false,
    lookMoon = false,
    findBlueGear = false,
    templeTime = false,
    raceV4Trial = false,
    killTrial = false,
    trainRaceV4 = false,
    buyGears = false,
    rerollRace = false,
    cyborgPuzzle = false,
    ghoulRace = false,
    gachaFruit = false,
    storeFruit = false,
    fruitSniper = false,
    eatFruit = false,
    dropFruit = false,
    buyMicrochip = false,
    startRaid = false,
    raidNextIsland = false,
    awakenFruit = false,
    lawRaid = false,
    doughRaid = false,
    infKenDodge = false,
    aimbotSkill = false,
    aimbotGun = false,
    silentAim = false,
    hopBounty = false,
    enablePvp = false,
    teleSeaTarget = 1,
    infGeppo = false,
    walkWater = false,
    boatSpeed = false,
    autoSail = false,
    collectAzure = false,
    espFlowers = false,
    espMirage = false,
    espKitsune = false,
    espFrozen = false,
    espSeaBeast = false,
    espBoss = false,
    espBerry = false,
    chestHop = false,
    collectBerries = false,
    craftAura = false,
    buyHakiColors = false,
    activeHakiButtons = false,
    prayGravestone = false,
    rollBones = false,
    autoTrade = false,
    redeemCodes = false,
    whiteScreen = false,
    removeParticles = false,
    webhookOn = false,
    webhookUrl = "",
    autoSaveConfig = false,
    -- v12: 50-feature update, Devil Fruit Rain + private gallery (???1)
    autoDojo = false,
    collectDragonEggs = false,
    collectDinoBones = false,
    defendRelic = false,
    dracoRaceV2 = false,
    dracoRaceV4 = false,
    craftDragonheart = false,
    farmBlazeEmber = false,
    espPrehistoric = false,
    espDragonEggs = false,
    bribeSpy = false,
    freezeHydra = false,
    pullLeviathanHeart = false,
    repairBoat = false,
    dodgeSeaBeastRoar = false,
    farmShipRaid = false,
    farmShipwreck = false,
    buyBeastHunterBoat = false,
    craftSharkAnchor = false,
    craftMonsterMagnet = false,
    farmVampireFang = false,
    farmDragonScale = false,
    farmMagmaOre = false,
    farmFishTail = false,
    farmMiniTusk = false,
    farmMysticDroplet = false,
    farmRadioactive = false,
    farmScrapMetal = false,
    farmDemonicWisp = false,
    craftScrolls = false,
    farmObservationV2 = false,
    farmBuso5 = false,
    kaitunMode = false,
    autoBestFruit = false,
    unlockStyles = false,
    unlockSwords = false,
    farmBeliFragments = false,
    accountLogger = false,
    kickLowFps = false,
    customFarmDistance = false,
    attackDelay = 0,
    bypassTeleport = false,
    resetOnStuck = false,
    dodgeBossSkills = false,
    fruitFilter = false,
    fruitWhitelist = {},
    fruitBlacklist = {},
    bountyFilter = "",
    spectatePlayers = false,
    fruitRain = false,
    fruitRainPick = "Dragon",
    farmOffsetX = 0,
    farmOffsetY = 0,
    farmOffsetZ = 0,
    fpsThreshold = 15,
    galleryUnlocked = false,
    galleryIndex = 1,
    accountLog = "",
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

-- Vietnamese interface + status translations (English source keys).
local I18N_VI = {
    ["FARM"]="FARM", ["QUEST"]="NHIỆM VỤ", ["PVP"]="PVP", ["ESP"]="ESP", ["TP"]="DỊCH CHUYỂN", ["CHAR"]="NHÂN VẬT", ["WORLD"]="THẾ GIỚI", ["SYS"]="HỆ THỐNG",
    ["F A R M"]="F A R M", ["Q U E S T"]="N H I Ệ M  V Ụ", ["C O M B A T"]="C H I Ế N  Đ Ấ U", ["H I T B O X"]="H I T B O X",
    ["E S P"]="E S P", ["T E L E P O R T"]="D Ị C H  C H U Y Ể N", ["C H A R A C T E R"]="N H Â N  V Ậ T", ["W O R L D"]="T H Ế  G I Ớ I", ["S Y S T E M"]="H Ệ  T H Ố N G",
    ["Faction Mode"]="Chế độ phe", ["Auto Farm Level"]="Tự động cày cấp", ["Remote M1 (No Click)"]="Remote M1 (Không click)",
    ["Auto Chests (No Farm)"]="Tự mở rương (Không farm)", ["Auto Grab Fruit (No Farm)"]="Tự nhặt trái (Không farm)",
    ["Scan & Kill Living Enemies"]="Quét & giết quái sống", ["Auto Boss Farm"]="Tự động farm Boss", ["Auto Collect Drops"]="Tự thu thập đồ rơi",
    ["Auto Unstuck / Anti Void"]="Chống kẹt / Chống rơi vực", ["Smart Quest"]="Nhiệm vụ thông minh", ["Multi-Target Farm"]="Farm nhiều mục tiêu",
    ["Multi Radius"]="Bán kính đa mục tiêu", ["Boss Respawn Timer"]="Hẹn giờ Boss hồi sinh", ["Boss Respawn Time"]="Thời gian Boss hồi sinh",
    ["Farm Statistics"]="Thống kê farm", ["Reset Statistics"]="Đặt lại thống kê",
    ["Remote Quest Accept"]="Nhận nhiệm vụ từ xa", ["Abandon Current Quest"]="Hủy nhiệm vụ hiện tại",
    ["Super Attack (Ultra Fast)"]="Siêu đánh nhanh", ["Fast Attack (No Cooldown)"]="Đánh nhanh (Không hồi)", ["Kill Aura (Nearby)"]="Kill Aura (Gần)",
    ["Aimbot NPC (Lock + Hit)"]="Aimbot NPC (Khóa + Đánh)", ["Aimbot Player (Lock + Hit)"]="Aimbot người chơi (Khóa + Đánh)",
    ["POV Aim (First Person)"]="POV Aim (Góc nhìn 1)", ["Auto Combo Skills"]="Tự combo kỹ năng", ["Auto PvE Skills"]="Tự kỹ năng PvE",
    ["Auto Ken (Observation)"]="Tự Ken (Quan sát)", ["Anti Stun / Ragdoll"]="Chống choáng / Ngã", ["Anti Fling"]="Chống văng",
    ["No Cooldown (Boost)"]="Không hồi chiêu (Boost)", ["Auto Dash (Near Enemy)"]="Tự lướt (Gần quái)", ["Low HP Escape"]="Trốn khi máu thấp",
    ["Anti Knockback"]="Chống đẩy lùi", ["Bounty Hunter Auto Target"]="Tự tìm truy nã", ["Auto Dodge (Evade)"]="Tự né đòn",
    ["Aim Prediction"]="Dự đoán hướng mục tiêu", ["Prediction Strength"]="Độ dự đoán", ["FOV Circle"]="Vòng FOV", ["FOV Size"]="Cỡ FOV",
    ["Aim Smoothing"]="Độ mượt Aim", ["Aim Max Angle"]="Góc xoay tối đa", ["Combo Preset"]="Bộ combo", ["Combo Delay"]="Độ trễ combo",
    ["Edit Combo Keys"]="Sửa phím combo", ["Ignore Team"]="Bỏ qua đồng đội", ["Ignore Safe Zone"]="Bỏ qua vùng an toàn",
    ["Target Priority"]="Ưu tiên mục tiêu", ["Whitelist Player (Add)"]="Thêm Whitelist", ["Blacklist Player (Add)"]="Thêm Blacklist",
    ["Clear Target Lists"]="Xóa danh sách mục tiêu", ["Hitbox Expander"]="Mở rộng Hitbox", ["Hitbox Size"]="Cỡ Hitbox",
    ["Stop Kill Player"]="Dừng Kill Player", ["Kill Player (Select)"]="Kill Player (Chọn)",
    ["ESP Fruit"]="ESP Trái", ["ESP Player"]="ESP Người chơi", ["ESP NPC / Enemy"]="ESP Quái / NPC", ["ESP Chest"]="ESP Rương",
    ["ESP Tracer"]="Đường chỉ ESP", ["Fruit Alert"]="Báo trái hiếm", ["Fruit Alert Log"]="Lịch sử báo trái",
    ["Teleport Nearest Player"]="Tới người chơi gần nhất", ["Teleport Nearest NPC"]="Tới NPC gần nhất", ["Teleport Nearest Fruit"]="Tới trái gần nhất",
    ["Teleport Target List"]="Danh sách dịch chuyển", ["Teleport Island (List)"]="Danh sách đảo", ["Instant Teleport"]="Dịch chuyển tức thì",
    ["Save Waypoint"]="Lưu Waypoint", ["Waypoint List"]="Danh sách Waypoint", ["Click TP (Tap World)"]="Click TP (Chạm thế giới)",
    ["Auto Stats"]="Tự cộng điểm", ["Stat Allocation"]="Phân bổ điểm", ["Walk Speed (On/Off)"]="Tốc độ chạy (Bật/Tắt)", ["Speed Value"]="Tốc độ",
    ["Fly (WASD / Space)"]="Bay (WASD / Space)", ["Fly Up (Mobile)"]="Bay lên (Mobile)", ["Fly Down (Mobile)"]="Bay xuống (Mobile)",
    ["High Jump"]="Nhảy cao", ["Jump Power"]="Lực nhảy", ["Invisibility (Ghost)"]="Tàng hình (Ma)", ["Auto Haki (Buso)"]="Tự Haki (Buso)",
    ["Auto Set Spawn"]="Tự đặt điểm hồi sinh", ["Auto Equip Melee"]="Tự trang bị cận chiến",
    ["Fullbright"]="Sáng toàn màn", ["No Fog"]="Tắt sương mù", ["Low Graphics (FPS)"]="Đồ họa thấp (FPS)", ["Infinite Jump"]="Nhảy vô hạn",
    ["No Clip"]="Xuyên vật thể", ["Hide Other Players"]="Ẩn người chơi khác", ["Time Stop (Freeze World)"]="Dừng thời gian (Đóng băng)",
    ["Time Rewind (Back 5s)"]="Tua thời gian (Lùi 5s)", ["Stealth / Anti-Scan"]="Tàng hình / Chống quét", ["Anti AFK"]="Chống AFK", ["Anti Kick"]="Chống kick",
    ["Auto Rejoin on Death"]="Tự vào lại khi chết", ["Rejoin Server"]="Vào lại server", ["Server Hop (Random)"]="Đổi server (Ngẫu nhiên)",
    ["Language"]="Ngôn ngữ", ["Config Profile"]="Hồ sơ cấu hình", ["Save Profile"]="Lưu hồ sơ", ["Load Profile"]="Tải hồ sơ",
    ["Low FX (Auto FPS)"]="Hiệu ứng thấp (Tự FPS)", ["Feature Search"]="Tìm chức năng",
    ["Capability Diagnostics"]="Chẩn đoán Executor", ["Panic Hide"]="Ẩn khẩn cấp", ["Hotkeys Info"]="Thông tin phím tắt",
    ["TARGET LIST"]="DANH SÁCH MỤC TIÊU", ["Tap a target to select"]="Chạm mục tiêu để chọn", ["Tap a target to teleport"]="Chạm mục tiêu để dịch chuyển",
    ["KILL PLAYER LIST"]="DANH SÁCH KILL PLAYER", ["Tap a player to teleport + attack continuously"]="Chạm người chơi để bám và đánh liên tục",
    ["REFRESH LIST"]="LÀM MỚI DANH SÁCH", ["TYPE"]="LOẠI", ["TELEPORT LIST"]="DANH SÁCH DỊCH CHUYỂN",
    ["WAYPOINT LIST"]="DANH SÁCH WAYPOINT", ["Tap to teleport / toggle delete"]="Chạm để dịch chuyển / bật xóa",
    ["DELETE: OFF"]="XÓA: TẮT", ["DELETE: ON"]="XÓA: BẬT", ["SORT: NAME"]="XẾP: TÊN", ["SORT: DIST"]="XẾP: KHOẢNG CÁCH",
    ["FARM STATS"]="THỐNG KÊ FARM", ["FRUIT ALERT LOG"]="LỊCH SỬ BÁO TRÁI", ["DIAGNOSTICS"]="CHẨN ĐOÁN", ["SEARCH FEATURES"]="TÌM CHỨC NĂNG",
    ["Type a feature name..."]="Nhập tên chức năng...", ["R Y A N  M O D S"]="R Y A N  M O D S",
    ["// BLOX FRUITS HUB"]="// BLOX FRUITS HUB", ["R Y A N"]="R Y A N",
    ["Starting..."]="Đang khởi động...", ["Ready — turn on Auto Farm Level"]="Sẵn sàng — bật Tự động cày cấp",
    ["Waiting for character..."]="Đang chờ nhân vật...", ["Reading level..."]="Đang đọc cấp độ...",
    ["No quest data for level %s"]="Không có dữ liệu nhiệm vụ cho cấp %s",
    ["Lv %d [%s]: waiting to accept %s (%s)"]="Cấp %d [%s]: chờ nhận %s (%s)",
    ["Lv %d [%s]: accepting %s (%s x%d)"]="Cấp %d [%s]: đang nhận %s (%s x%d)",
    ["Lv %d: accept failed: %s"]="Cấp %d: nhận nhiệm vụ thất bại: %s",
    ["Lv %d: %s — waiting for %s (%d/%d)"]="Cấp %d: %s — chờ %s (%d/%d)",
    ["Lv %d: %s — fighting %s (%d/%d)"]="Cấp %d: %s — đang đánh %s (%d/%d)",
    ["Quest mismatch; re-accepting %s"]="Lệch nhiệm vụ; nhận lại %s", ["Chest"]="Rương", ["Fruit: %s"]="Trái: %s",
    ["Kill Player: target is dead or missing"]="Kill Player: mục tiêu chết hoặc không có", ["Kill Player -> %s"]="Kill Player -> %s",
    ["Kill Player: %s dead"]="Kill Player: %s đã chết", ["Kill Player: target left"]="Kill Player: mục tiêu đã rời", ["Kill Player stopped"]="Đã dừng Kill Player",
    ["LOW HP -> Escape teleport"]="MÁU THẤP -> Dịch chuyển trốn", ["Collect: %s"]="Thu thập: %s",
    ["Time Rewind: no history yet"]="Tua thời gian: chưa có lịch sử", ["Time Rewind..."]="Đang tua thời gian...", ["Time Rewind done"]="Tua thời gian xong",
    ["Teleport: no character"]="Dịch chuyển: không có nhân vật", ["Teleport: no %s found"]="Dịch chuyển: không tìm thấy %s",
    ["Teleport -> %s"]="Dịch chuyển -> %s", ["Teleport: target is gone"]="Dịch chuyển: mục tiêu đã mất", ["Teleport: target is dead"]="Dịch chuyển: mục tiêu đã chết",
    ["Teleport: target position invalid"]="Dịch chuyển: vị trí mục tiêu không hợp lệ", ["Teleport: island invalid"]="Dịch chuyển: đảo không hợp lệ",
    ["Died: rejoining server..."]="Đã chết: đang vào lại server...", ["Server hop: searching..."]="Đổi server: đang tìm...",
    ["Server hop: no server found"]="Đổi server: không tìm thấy server", ["Server hop: %d players..."]="Đổi server: %d người chơi...",
    ["Server hop failed: %s"]="Đổi server thất bại: %s", ["Farm error: %s"]="Lỗi auto farm: %s",
    ["Spawn set (%s)"]="Đã đặt điểm hồi sinh (%s)", ["SetSpawnPoint failed"]="Đặt điểm hồi sinh thất bại",
    ["Boss: %s"]="Boss: %s", ["Boss: none found"]="Boss: không tìm thấy", ["Scan & kill: %s"]="Quét & giết: %s",
    ["Scan: no living enemies in 350 studs"]="Quét: không có quái sống trong 350 studs",
    ["Quest abandoned (%s)"]="Đã hủy nhiệm vụ (%s)", ["Abandon failed"]="Hủy nhiệm vụ thất bại", ["Rejoining server..."]="Đang vào lại server...",
    ["Kill Player: slot empty"]="Kill Player: ô trống", ["Teleport list: slot empty"]="Danh sách dịch chuyển: ô trống",
    ["Anti-Void: restored to safe point"]="Chống rơi vực: đã đưa về điểm an toàn", ["Auto Unstuck: nudged free"]="Chống kẹt: đã đẩy thoát",
    ["Boss timer: %s in %ds"]="Hẹn giờ Boss: %s còn %ds", ["Smart Quest: choosing best quest"]="Nhiệm vụ thông minh: đang chọn tối ưu",
    ["Fruit spawned: %s"]="Trái vừa xuất hiện: %s", ["Waypoint saved: %s"]="Đã lưu waypoint: %s", ["Waypoint removed: %s"]="Đã xóa waypoint: %s",
    ["Waypoint list empty"]="Danh sách waypoint trống", ["Profile saved: %s"]="Đã lưu hồ sơ: %s", ["Profile loaded: %s"]="Đã tải hồ sơ: %s",
    ["Profile not found: %s"]="Không có hồ sơ: %s", ["Language: Tiếng Việt"]="Ngôn ngữ: Tiếng Việt", ["Language: English"]="Ngôn ngữ: English",
    ["Panic stopped all actions"]="Ẩn khẩn cấp: đã dừng mọi hành động", ["Statistics reset"]="Đã đặt lại thống kê",
    ["Aim blocked: no target"]="Aim: không có mục tiêu", ["Target added to whitelist: %s"]="Đã thêm vào whitelist: %s",
    ["Target added to blacklist: %s"]="Đã thêm vào blacklist: %s", ["Target lists cleared"]="Đã xóa danh sách mục tiêu",
    ["Combo keys saved: %s"]="Đã lưu phím combo: %s", ["Search: no match"]="Tìm kiếm: không khớp",
    ["Minimized"]="Đã thu gọn", ["expand"]="mở rộng", ["stats.kills"]="Quái đã giết", ["stats.quests"]="Nhiệm vụ xong",
    ["stats.time"]="Thời gian chạy", ["stats.rate"]="Tốc độ (quái/phút)", ["stats.profile"]="Hồ sơ", ["stats.fps"]="FPS ước tính",
    ["ON"]="BẬT", ["OFF"]="TẮT", ["OK"]="OK", ["NO"]="KHÔNG",
    ["Unstuck Delay"]="Độ trễ chống kẹt", ["Auto Dodge!"]="Tự né!",
    ["Tap a player to select"]="Chạm người chơi để chọn", ["Tap a target to select"]="Chạm mục tiêu để chọn",
    ["Tap to teleport / toggle delete"]="Chạm để dịch chuyển / bật xóa",
    -- v9 combat
    ["Ultra Kill Aura (Auto Combat)"]="Ultra Kill Aura (Tự chiến)",
    ["Ultra Fast Attack (200/s)"]="Siêu đánh nhanh (200/s)",
    ["Hitbox Super (Mega)"]="Hitbox siêu to (Mega)",
    ["Hitbox Super Size"]="Cỡ Hitbox siêu to",
    ["Gather Quest Mobs (Farm)"]="Gom quái nhiệm vụ (Farm)",
    ["Gather Radius"]="Bán kính gom quái",
    ["Gather Speed"]="Tốc độ gom quái",
    ["Auto Enable Combat (Farm/PVP)"]="Tự bật chiến đấu (Farm/PVP)",
    -- v9 web hub
    ["YouTube Hub"]="YouTube Hub", ["Google Hub"]="Google Hub", ["Google Hub (Browser)"]="Google Hub (Trình duyệt)",
    -- v9 share / copy
    ["Copy Loader"]="Sao chép Loader", ["Copy Script Info"]="Sao chép thông tin script",
    ["Copy Server Job ID"]="Sao chép Job ID server", ["Copy Player List"]="Sao chép danh sách người chơi",
    ["Copy Coordinates"]="Sao chép tọa độ", ["Copy Status"]="Sao chép trạng thái",
    ["Copy Quest Info"]="Sao chép thông tin nhiệm vụ", ["Copy Waypoints"]="Sao chép Waypoint",
    -- v9 display
    ["Info HUD"]="Bảng thông tin HUD", ["Camera FOV"]="Góc nhìn Camera (FOV)",
    ["Reset Camera"]="Đặt lại Camera", ["Hide Accessories"]="Ẩn phụ kiện",
    ["Mute Game Sounds"]="Tắt âm thanh game", ["Minimal UI"]="Giao diện tối giản",
    -- v9 tools
    ["Random Picker"]="Chọn ngẫu nhiên",
    ["About Script"]="Giới thiệu script", ["Server Info"]="Thông tin server",
    ["Password Generator"]="Tạo mật khẩu", ["Text Counter"]="Đếm ký tự văn bản",
    ["UPPERCASE Text"]="Chữ IN HOA",
    ["lowercase Text"]="chữ thường",
    -- v9 char / teleport
    ["Freeze Character (Anchor)"]="Đóng băng nhân vật (Neo)", ["Auto Clicker"]="Tự click",
    ["Respawn Character"]="Hồi sinh nhân vật", ["Teleport to Spawn"]="Tới điểm hồi sinh",
    ["Teleport Quest Giver"]="Tới NPC nhận nhiệm vụ", ["Teleport Farm Spot"]="Tới chỗ farm nhiệm vụ",
    ["Teleport Nearest Boss"]="Tới Boss gần nhất", ["Teleport Nearest Chest"]="Tới rương gần nhất",
    -- v9 hub / overlay
    ["W E B   &   S E A R C H"]="W E B   &   T Ì M   K I Ế M",
    ["H U D   &   D I S P L A Y"]="H U D   &   H I Ể N   T H Ị",
    ["S H A R E   &   C O P Y"]="C H I A   S Ẻ   &   S A O   C H É P",
    ["T O O L S   &   I N F O"]="C Ô N G   C Ụ   &   T H Ô N G   T I N",
    ["C H A R   &   T P"]="N H Â N   V Ậ T   &   T P",
    ["YOUTUBE HUB"]="YOUTUBE HUB", ["GOOGLE HUB"]="GOOGLE HUB",
    ["SEARCH"]="TÌM", ["SWITCH"]="ĐỔI", ["GO"]="MỞ", ["BACK"]="LÙI", ["FWD"]="TIẾN", ["HOME"]="TRANG CHỦ", ["REFRESH"]="TẢI LẠI",
    ["Search Google or type URL..."]="Tìm Google hoặc nhập URL...", ["Search YouTube or paste link..."]="Tìm YouTube hoặc dán liên kết...",
    ["History cleared"]="Đã xóa lịch sử",
    ["ABOUT SCRIPT"]="GIỚI THIỆU SCRIPT",
    ["SERVER INFO"]="THÔNG TIN SERVER",
    ["Opened in browser: %s"]="Đã mở trình duyệt: %s",
    ["Link copied (browser unavailable): %s"]="Đã sao chép link (không mở được trình duyệt): %s",
    ["Open link failed: %s"]="Mở link thất bại: %s", ["Copied: %s"]="Đã sao chép: %s",
    ["Clipboard unavailable; result: %s"]="Không có clipboard; kết quả: %s",
    ["Auto combat enabled"]="Đã tự bật chiến đấu",
    ["Camera FOV: %s"]="FOV Camera: %s", ["Camera reset"]="Đã đặt lại camera",
    ["Result: %s"]="Kết quả: %s", ["Invalid expression"]="Biểu thức không hợp lệ",
    ["Respawn requested"]="Đã yêu cầu hồi sinh", ["Search query empty"]="Chưa nhập nội dung tìm kiếm",
    ["Gather: %d mobs"]="Gom: %d quái", ["No quest giver"]="Không có NPC nhiệm vụ",
    ["No farm spot"]="Không có chỗ farm", ["No boss found"]="Không tìm thấy Boss",
    ["No chest found"]="Không tìm thấy rương", ["No spawn found"]="Không tìm thấy điểm hồi sinh",
}

local function tr(text, ...)
    local source = tostring(text)
    local out = source
    if S.lang == "vi" then out = I18N_VI[source] or source end
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, out, ...)
        if ok then return formatted end
    end
    return out
end

local function trLabel(text)
    local v = tr(text)
    if S.lang == "en" then return string.upper(v) end
    return v
end


-- ---------------------------------------------------------------------------
-- v8 persistence helpers (JSON profiles / runtime / waypoints)
-- ---------------------------------------------------------------------------

local PROFILE_PATH = "ryan_mods_v8_profiles.json"
local RUNTIME_PATH = "ryan_mods_v8_state.json"
local WAYPOINT_PATH = "ryan_mods_v8_waypoints.json"

local function httpService()
    local ok, svc = pcall(function() return game:GetService("HttpService") end)
    if ok and svc then return svc end
    return nil
end

local function jsonEncode(value)
    local svc = httpService()
    if svc and type(svc.JSONEncode) == "function" then
        local ok, raw = pcall(function() return svc:JSONEncode(value) end)
        if ok and type(raw) == "string" then return raw end
    end
    return nil
end

local function jsonDecode(raw)
    local svc = httpService()
    if svc and type(svc.JSONDecode) == "function" then
        local ok, data = pcall(function() return svc:JSONDecode(raw) end)
        if ok then return data end
    end
    return nil
end

local function loadJsonFile(path, fallback)
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return fallback end
    local okF, exists = pcall(isfile, path)
    if not okF or not exists then return fallback end
    local okR, raw = pcall(readfile, path)
    if not okR or type(raw) ~= "string" or #raw == 0 then return fallback end
    local data = jsonDecode(raw)
    if data == nil then return fallback end
    return data
end

local function saveJsonFile(path, value)
    if type(writefile) ~= "function" then return false end
    local raw = jsonEncode(value)
    if not raw then return false end
    local ok = pcall(writefile, path, raw)
    return ok == true
end

local function loadWaypoints()
    local data = loadJsonFile(WAYPOINT_PATH, nil)
    if type(data) == "table" then return data end
    return {}
end

local function persistWaypoints()
    saveJsonFile(WAYPOINT_PATH, S.waypoints or {})
end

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

-- v9: Farm LV / Kill Player automatically enables the combined combat suite
-- (Ultra Kill Aura + Ultra Fast Attack + Hitbox Super + Gather Mobs).
S.autoEnableCombat = function()
    if not S.autoCombat then return false end
    local changed = false
    local flags = { "killAura", "ultraKillAura", "ultraFastAttack", "hitboxSuper", "gatherMobs" }
    for _, key in ipairs(flags) do
        if not S[key] then S[key] = true; changed = true end
    end
    if changed then
        if type(S.refreshGui) == "function" then pcall(S.refreshGui) end
        S.status = tr("Auto combat enabled")
    end
    return changed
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
    if S.hitboxSuper then
        local base = math.max(tonumber(S.hitboxSize) or 35, tonumber(S.hitboxSuperSize) or 90)
        return math.max(M1.maxDist, base + 80)
    end
    if S.hitboxExpand then
        return math.max(M1.maxDist, (tonumber(S.hitboxSize) or 35) + 80)
    end
    if S.ultraKillAura or S.ultraFastAttack then
        return math.max(M1.maxDist, tonumber(S.auraRadius) or 60)
    end
    return M1.maxDist
end

local function collectHits(target, prof)
    local root = getRoot()
    if not root then return nil, {}, nil end
    local myPos = root.Position
    local maxDist = combatRange()
    local extraRange = maxDist
    if S.ultraKillAura or S.ultraFastAttack or S.hitboxSuper then
        extraRange = math.max(maxDist, tonumber(S.auraRadius) or 60, tonumber(S.gatherRadius) or 0)
    end
    if S.multiTarget and S.autoFarm then
        extraRange = math.max(maxDist, tonumber(S.multiTargetRadius) or 60, (tonumber(S.hitboxSize) or 35) + 80)
        if S.hitboxSuper then extraRange = math.max(extraRange, tonumber(S.hitboxSuperSize) or 90) end
    end
    local maxExtra = S.hitboxExpand and 18 or M1.maxExtra
    if S.multiTarget and S.autoFarm then maxExtra = math.max(maxExtra, 18) end
    if S.ultraKillAura or S.ultraFastAttack or S.hitboxSuper then maxExtra = math.max(maxExtra, 42) end
    local function inRange(part, range)
        local ok, pos = pcall(function() return part.Position end)
        return ok and pos and (pos - myPos).Magnitude <= (range or maxDist)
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
    local extraCap = (S.hitboxSuper or S.ultraKillAura or S.ultraFastAttack) and 90 or 60
    if prof.allParts then
        for _, enemy in ipairs(enemies) do
            for _, part in ipairs(enemy:GetChildren()) do
                if part:IsA("BasePart") and inRange(part, extraRange) then
                    extras[#extras + 1] = { enemy, part }
                    if #extras >= extraCap then break end
                end
            end
            if #extras >= extraCap then break end
        end
    else
        for _, enemy in ipairs(enemies) do
            if #extras >= maxExtra then break end
            if enemy ~= primaryModel then
                local part = enemyHitPart(enemy)
                if part and inRange(part, extraRange) then extras[#extras + 1] = { enemy, part } end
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
    if S.ultraFastAttack then rate = 240
    elseif S.superAttack then rate = 130
    elseif S.fastAttack or forceFast then rate = 55
    elseif S.killAura or S.ultraKillAura or S.autoFarm then rate = 22 end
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
    local reps = S.ultraFastAttack and 3 or (S.superAttack and 2 or 1)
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
                controller.increment = S.ultraFastAttack and 8 or (S.superAttack and 5 or 3)
                if S.hitboxSuper then
                    controller.hitboxMagnitude = math.max(220, (tonumber(S.hitboxSuperSize) or 90) * 5)
                else
                    controller.hitboxMagnitude = S.hitboxExpand and math.max(150, (tonumber(S.hitboxSize) or 35) * 4) or 120
                end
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
-- v10: Gather mobs to ONE point in front of a fixed standing spot.
-- The character is parked at the anchor (never teleports to each mob), every
-- matching mob is pulled to the same gather point, and the attack logic keeps
-- swinging with remote M1 + real click fallback so damage is actually dealt.
-- ---------------------------------------------------------------------------
do
    local gathered = {}
    local lastAt = 0
    local function restoreGathered()
        for model, data in pairs(gathered) do
            if model and model.Parent and data and data.cframe then
                local hrp = model:FindFirstChild("HumanoidRootPart")
                if hrp then pcall(function() hrp.CFrame = data.cframe end) end
            end
        end
        table.clear(gathered)
        S.gatherCount = 0
        S.gatherAnchor = nil
        S.gatherPoint = nil
        S.gatherAnchorMob = nil
        S.gatherGround = nil
    end
    S.cleanupGather = restoreGathered
    local function establishAnchor(root, myPos)
        local look = Vector3.new(0, 0, -1)
        local okCF, cf = pcall(function() return root.CFrame end)
        if okCF and cf then
            local okL, lv = pcall(function() return cf.LookVector end)
            if okL and lv then
                local flat = Vector3.new(lv.X, 0, lv.Z)
                if flat.Magnitude > 0.01 then look = flat.Unit end
            end
        end
        -- v11: stand well ABOVE the ground anchor so clustered melee mobs
        -- cannot reach the player while our attacks still reach them below.
        local height = math.clamp(tonumber(S.gatherHeight) or 24, 10, 80)
        S.gatherGround = myPos
        S.gatherAnchor = myPos + Vector3.new(0, height, 0)
        S.gatherPoint = myPos + look * 4
    end
    S.gatherTick = function()
        if not S.gatherMobs or not S.running then
            if next(gathered) ~= nil or S.gatherAnchor ~= nil then restoreGathered() end
            return
        end
        local combatOn = S.autoFarm or S.killAura or S.ultraKillAura or S.killTargetName or S.autoBoss or S.autoScanKill
        if not combatOn then
            if next(gathered) ~= nil or S.gatherAnchor ~= nil then restoreGathered() end
            return
        end
        local root = getRoot()
        if not root then return end
        local now = clock()
        local dt = now - lastAt
        if not (dt > 0) or dt > 0.25 then dt = 1 / 60 end
        lastAt = now
        local folder = Workspace:FindFirstChild("Enemies")
        if not folder then return end
        local radius = tonumber(S.gatherRadius) or 150
        local speed = tonumber(S.gatherSpeed) or 120
        local mob = (S.autoFarm and S.currentFarmMob) or nil
        local myPos = root.Position
        if not validPos(myPos) then return end
        -- New mob / user teleported while not fighting: drop the old anchor
        if S.gatherAnchor ~= nil and S.gatherAnchorMob ~= mob and not S.fighting then
            restoreGathered()
        end
        if S.gatherAnchor ~= nil and not S.fighting and (myPos - S.gatherAnchor).Magnitude > 14 then
            restoreGathered()
        end
        local height = math.clamp(tonumber(S.gatherHeight) or 24, 10, 80)
        local center = S.gatherGround or ((S.gatherAnchor and S.gatherAnchor - Vector3.new(0, height, 0)) or myPos)
        local list = {}
        for _, enemy in ipairs(folder:GetChildren()) do
            if enemy:IsA("Model") and enemyAlive(enemy) and (not mob or enemyNameMatches(enemy.Name, mob)) then
                local hrp = enemy:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local okP, pos = pcall(function() return hrp.Position end)
                    if okP and validPos(pos) and (pos - center).Magnitude <= radius then
                        list[#list + 1] = { model = enemy, hrp = hrp, pos = pos }
                    end
                end
            end
        end
        if #list == 0 then
            if not S.fighting then
                if S.gatherAnchor ~= nil or next(gathered) ~= nil then restoreGathered() end
            else
                S.gatherCount = 0
            end
            return
        end
        if S.gatherAnchor == nil then
            establishAnchor(root, myPos)
            S.gatherAnchorMob = mob
        end
        local anchor = S.gatherAnchor
        local ground = S.gatherGround or (anchor - Vector3.new(0, height, 0))
        local point = S.gatherPoint or (ground + Vector3.new(0, 0, -4))
        -- Hold the character at the fixed anchor (and clear velocity)
        placeRoot(root, anchor)
        local seen = {}
        local count = 0
        for _, row in ipairs(list) do
            local enemy, hrp, pos = row.model, row.hrp, row.pos
            seen[enemy] = true
            if not gathered[enemy] then
                local okCF, cf = pcall(function() return hrp.CFrame end)
                gathered[enemy] = { cframe = okCF and cf or nil }
            end
            count = count + 1
            -- Every mob converges to the SAME point (no rings/spread)
            local delta = point - pos
            local d = delta.Magnitude
            if d > 0.05 then
                local step = math.min(d, math.max(8, speed * dt * 2.5))
                local newPos = pos + delta.Unit * step
                pcall(function() hrp.CFrame = CFrame.new(newPos) end)
            end
            pcall(function()
                if hrp.AssemblyLinearVelocity ~= nil then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
                if hrp.Velocity ~= nil then hrp.Velocity = Vector3.new(0, 0, 0) end
            end)
        end
        for model in pairs(gathered) do
            if not model.Parent or not enemyAlive(model) then gathered[model] = nil end
        end
        S.gatherCount = count
        -- Re-park after mob movement so attacks cannot drag the player around
        placeRoot(root, anchor)
    end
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
    local keep = function() return (S.autoFarm or S.autoQuest or S.autoNewWorld or S.autoThirdSea) and S.running end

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
    local keep = keepFn or function() return (S.autoFarm or S.autoQuest or S.autoNewWorld or S.autoThirdSea) and S.running end
    local started = clock()
    local useRemote = S.remoteM1 and ensureNet()
    local head = nil
    local lastHp, lastHpAt = nil, clock()
    local lastClick, lastEquip = -10, -10
    local reached = false
    S.fighting = true
    local ultra = S.ultraKillAura or S.ultraFastAttack
    -- v12: always hover directly above the mob's head (instead of 3 studs
    -- above HRP next to its body) so melee mobs cannot hit the farm character.
    local function farmStandPoint(epos)
        local topOffset = 8
        local head = enemy.FindFirstChild and enemy:FindFirstChild("Head")
        if head then
            local okH, hp = pcall(function() return head.Position end)
            if okH and hp and validPos(hp) then
                local rel = hp.Y - epos.Y
                local okS2, sz = pcall(function() return head.Size end)
                local halfH = (okS2 and sz and tonumber(sz.Y)) and (tonumber(sz.Y) * 0.5) or 0.6
                -- Head expander scales the Head to 50 studs while fighting; use the
                -- original-sized cap so we stay right above the real head, not 30+ up.
                halfH = math.clamp(halfH, 0.4, 3)
                topOffset = math.max(7, rel + halfH + 3.5)
            end
        end
        local ox, oy, oz = 0, 0, 0
        if S.customFarmDistance then
            ox = tonumber(S.farmOffsetX) or 0
            oy = tonumber(S.farmOffsetY) or 0
            oz = tonumber(S.farmOffsetZ) or 0
        end
        local y = math.clamp(topOffset + oy, 6, 80)
        return epos + Vector3.new(ox, y, oz)
    end
    while S.running and keep() and enemyAlive(enemy) and enemy.Parent do
        if clock() - started > 60 then break end
        local root = getRoot()
        if not root then break end
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if not ehrp then break end
        local epos = ehrp.Position
        if not validPos(epos) then break end
        -- v10 gather: choose the stand point once (near the target only if it
        -- is out of gather range), then stay parked while mobs come to us.
        local gathering = false
        if S.gatherMobs then
            if S.gatherAnchor == nil then
                local gpos = root.Position
                local gr = tonumber(S.gatherRadius) or 150
                if validPos(gpos) and (epos - gpos).Magnitude > math.max(40, gr - 15) then
                    local dir = Vector3.new(epos.X - gpos.X, 0, epos.Z - gpos.Z)
                    if dir.Magnitude > 0.1 then dir = dir.Unit else dir = Vector3.new(0, 0, -1) end
                    placeRoot(root, epos - dir * 6)
                end
            end
            if type(S.gatherTick) == "function" then pcall(S.gatherTick) end
            gathering = S.gatherAnchor ~= nil
            if gathering then placeRoot(root, S.gatherAnchor) end
        end
        local now = clock()
        local dest = farmStandPoint(epos)
        if gathering then
            -- parked at anchor; gatherTick moves the mobs and holds root
        elseif not reached then
            tweenTo(dest, S.speed, function() return keep() and enemyAlive(enemy) end)
            reached = true
        else
            placeRoot(root, dest)
        end
        if not useRemote then
            local clickGap = (S.ultraFastAttack and 0.012 or (S.fastAttack and 0.02 or 0.06)) + (tonumber(S.attackDelay) or 0)
            if now - lastClick >= clickGap then
                lastClick = now
                if S.ultraFastAttack or S.fastAttack or S.superAttack or S.noCooldown then boostCombatFramework() end
                if now - lastEquip > (S.ultraFastAttack and 0.25 or 0.5) then
                    lastEquip = now
                    ensureWeapon()
                end
                if not head then head = makeHeadExpander(enemy) end
                head.apply()
                local char = getChar()
                local held = char and char:FindFirstChildOfClass("Tool")
                if held then pcall(function() held:Activate() end) end
                clickAttack()
            end
        else
            local equipGap = S.ultraFastAttack and 0.25 or (S.fastAttack and 0.5 or 1.5)
            if now - lastEquip > equipGap then lastEquip = now; ensureWeapon() end
            if S.ultraFastAttack or S.fastAttack or S.superAttack or S.noCooldown then boostCombatFramework() end
            remoteSwing(enemy)
            -- Real foreground M1 swings run alongside remote M1 in gather mode
            -- so the character visibly attacks and stacked mobs take real damage.
            if gathering and now - lastClick >= (S.ultraFastAttack and 0.04 or 0.09) then
                lastClick = now
                if not head then head = makeHeadExpander(enemy) end
                head.apply()
                local char = getChar()
                local held = char and char:FindFirstChildOfClass("Tool")
                if held then pcall(function() held:Activate() end) end
                clickAttack()
            end
            local hum = enemy:FindFirstChildOfClass("Humanoid")
            local hp = hum and hum.Health or 0
            if lastHp == nil or hp < lastHp - 0.01 then
                lastHp, lastHpAt = hp, now
            elseif hp > lastHp then
                lastHp = hp
                lastHpAt = now
            end
            local fallbackDelay = gathering and 0.75 or 1.1
            if now - lastHpAt > fallbackDelay and now - lastClick > (gathering and 0.1 or 0.18) then
                lastClick = now
                ensureWeapon()
                local char = getChar()
                local held = char and char:FindFirstChildOfClass("Tool")
                if held then pcall(function() held:Activate() end) end
                if not head then head = makeHeadExpander(enemy) end
                head.apply()
                if not gathering then placeRoot(root, dest) end
                clickAttack()
            end
            if now - lastHpAt > 2.2 and now - started > 2.2 then
                useRemote = false
                if not head then head = makeHeadExpander(enemy) end
                if not gathering then placeRoot(root, dest) end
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
        if gathering and S.gatherAnchor ~= nil then placeRoot(root, S.gatherAnchor) end
        task.wait(1 / 60)
    end
    S.fighting = false
    if head then head.restore() end
    local hum = enemy:FindFirstChildOfClass("Humanoid")
    local killed = (hum == nil) or (hum.Health <= 0)
    if killed and S.stats then
        S.stats.kills = (tonumber(S.stats.kills) or 0) + 1
        S.stats.lastKillAt = clock()
    end
    return killed
end

-- ---------------------------------------------------------------------------
-- Auto Farm Level loop
-- ---------------------------------------------------------------------------

local farm = { key = nil, kills = 0, accepted = false, lastAcceptAt = -1e9, staleKills = 0, forceAbandon = false, graceUntil = 0, rewardCounted = false }

-- Smart quest picks the best unlocked quest in the current sea: fewer kills,
-- closer spawn, living enemies already nearby, and higher-level reward.
local function smartQuestKey(sea, level, team)
    if sea == 1 and level < 10 then return selectQuestKey(sea, level, team) end
    local list = LevelRanges[sea]
    if not list then return selectQuestKey(sea, level, team) end
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local bestKey, bestScore = nil, math.huge
    for _, row in ipairs(list) do
        local key = row[3]
        local info = QuestMob[key]
        if info and QuestGiver[key] and level >= row[1] and (level - row[1]) <= 120 then
            local mob, kills = info[1], math.max(1, tonumber(info[2]) or 8)
            local spot = farmPos(key) or spawnCentroid(mob)
            local hasSpot = spot ~= nil and validPos(spot)
            local dist = hasSpot and (spot - myPos).Magnitude or 5000
            local nearby = #scanLivingEnemies(mob)
            local estTime = kills * 0.55 + dist / 220 + (nearby == 0 and 5 or 0) - math.min(nearby, 5) * 0.35
            local reward = math.max(1, (tonumber(row[2]) or level + 10) / 5)
            local score = estTime / reward
            if score < bestScore then bestScore = score; bestKey = key end
        end
    end
    return bestKey or selectQuestKey(sea, level, team)
end

local function farmStep()
    if S.autoEnableCombat then S.autoEnableCombat() end
    local root = getRoot()
    if not root then S.status = tr("Waiting for character..."); task.wait(0.3); return end
    local level = readLevel()
    if not level then S.status = tr("Reading level..."); task.wait(0.3); return end
    S.level = level
    S.sea = detectSea()
    local team = currentFaction()
    local key
    if S.smartQuest then
        if farm.key and farm.accepted and QuestMob[farm.key] then
            local activeMatch = trackerMatchesMob(QuestMob[farm.key][1])
            if activeMatch ~= false then key = farm.key end
        end
        key = key or smartQuestKey(S.sea, level, team)
    else
        key = selectQuestKey(S.sea, level, team)
    end
    if not key then S.status = tr("No quest data for level %s", tostring(level)); task.wait(1); return end
    local info = QuestMob[key]
    local mob, need = info[1], info[2]
    S.currentFarmKey = key
    S.currentFarmMob = mob

    local prevAccepted = farm.accepted
    local prevKey = farm.key
    if farm.key ~= key then
        farm.key = key
        farm.kills = 0
        farm.accepted = false
        farm.staleKills = 0
        farm.rewardCounted = false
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
    if completed and not farm.rewardCounted then
        farm.rewardCounted = true
        if S.stats then S.stats.quests = (tonumber(S.stats.quests) or 0) + 1 end
    end
    if (not farm.accepted) or completed then
        local now = clock()
        if now - farm.lastAcceptAt < 3 then
            S.status = tr("Lv %d [%s]: waiting to accept %s (%s)", level, string.upper(tostring(team or "?")), key, mob)
            task.wait(0.25)
            return
        end
        farm.lastAcceptAt = now
        local abandonFirst = (not completed) and (farm.forceAbandon or (prevAccepted and prevKey ~= nil and prevKey ~= key))
        S.status = tr("Lv %d [%s]: accepting %s (%s x%d)", level, string.upper(tostring(team or "?")), key, mob, need)
        local ok, why = acceptQuest(key, abandonFirst)
        if ok then
            farm.accepted = true
            farm.kills = 0
            farm.staleKills = 0
            farm.forceAbandon = false
            farm.rewardCounted = false
            farm.graceUntil = clock() + 1.5
        else
            S.status = tr("Lv %d: accept failed: %s", level, tr(tostring(why)))
            task.wait(1)
        end
        return
    end

    local living = scanLivingEnemies(mob)
    local target = living[1] and living[1].model or nil
    if S.multiTarget and #living > 1 then
        local radius = tonumber(S.multiTargetRadius) or 60
        local bestRow, bestScore = living[1], math.huge
        for i, row in ipairs(living) do
            local count = 0
            for j, other in ipairs(living) do
                if i ~= j and validPos(row.pos) and validPos(other.pos) and (row.pos - other.pos).Magnitude <= radius then
                    count = count + 1
                end
            end
            local score = (row.dist or 0) - count * radius * 0.65
            if score < bestScore then bestScore = score; bestRow = row end
        end
        target = bestRow.model
    end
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
        S.status = tr("Lv %d: %s — waiting for %s (%d/%d)", level, key, mob, farm.kills, need)
        if spot then
            tweenTo(spot, S.speed, function()
                return (S.autoFarm or S.autoQuest or S.autoNewWorld or S.autoThirdSea) and farm.key == key and selectQuestKey(detectSea(), readLevel() or level, currentFaction()) == key
            end)
        end
        holdAt(spot, 0.25)
        return
    end

    S.status = tr("Lv %d: %s — fighting %s (%d/%d)", level, key, target.Name, farm.kills, need)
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
                S.status = tr("Quest mismatch; re-accepting %s", tostring(key))
            end
        else
            farm.staleKills = 0
        end
    end
    task.wait(1 / 60)
end

-- ---------------------------------------------------------------------------
-- v8: Auto Unstuck / Anti Void (relative to the last safe point, so deep
-- areas such as Submerged at Y = -2058 are not mistaken for the void)
-- ---------------------------------------------------------------------------

local unstuck = { lastPos = nil, lastMoveAt = 0, safePos = nil, lastSafeAt = -1e9, lastFixAt = -1e9 }

local function fallbackSafePos()
    if farm.key then
        local p = farmPos(farm.key)
        if validPos(p) then return p end
    end
    if Pos then
        for _, k in ipairs({ "submerged" .. "", "pirateStarter", "sea1First", "jungle" }) do
            local p = Pos[k]
            if validPos(p) then return p end
        end
        for _, name in ipairs({ "Submerged1Spot", "pirateStarter", "sea1First", "jungle", "desert" }) do
            local p = Pos[name]
            if validPos(p) then return p end
        end
    end
    return nil
end

local function unstuckTick()
    if not S.autoUnstuck then
        unstuck.lastPos = nil
        unstuck.lastMoveAt = clock()
        return
    end
    local root, hum = getRoot()
    if not root then return end
    local now = clock()
    local okP, p = pcall(function() return root.Position end)
    local valid = okP and validPos(p)

    -- remember a safe point only while not falling fast
    if valid then
        local vy = 0
        pcall(function() vy = (root.AssemblyLinearVelocity or root.Velocity).Y or 0 end)
        if (not unstuck.safePos or now - unstuck.lastSafeAt > 0.8) and vy > -35 then
            unstuck.safePos = p
            unstuck.lastSafeAt = now
        end
    end

    -- void / NaN / far below the last safe Y
    local tooLow = (not valid) or (unstuck.safePos and p.Y < unstuck.safePos.Y - 800) or (valid and p.Y < -12000)
    if tooLow and now - unstuck.lastFixAt > 1.2 then
        local dest = unstuck.safePos or fallbackSafePos()
        if dest then
            unstuck.lastFixAt = now
            placeRoot(root, dest + Vector3.new(0, 5, 0))
            pcall(function() if root.Anchored then root.Anchored = false end end)
            S.status = tr("Anti-Void: restored to safe point")
            unstuck.lastPos = dest
            unstuck.lastMoveAt = now
            return
        end
    end

    local active = S.autoFarm or S.autoBoss or S.autoScanKill or S.autoChest or S.autoFruit or S.autoCollect
    if not active or S.fighting or S.killTargetName or S.fly or S.quiet or S.panic then
        unstuck.lastPos = valid and p or nil
        unstuck.lastMoveAt = now
        return
    end
    pcall(function() if root.Anchored then root.Anchored = false end end)
    if not valid then return end

    local moveMag = 0
    if hum then
        pcall(function() moveMag = hum.MoveDirection.Magnitude end)
    end
    local speed = 0
    pcall(function() speed = (root.AssemblyLinearVelocity or root.Velocity).Magnitude end)
    if not unstuck.lastPos then unstuck.lastPos = p; unstuck.lastMoveAt = now end
    local moved = (p - unstuck.lastPos).Magnitude
    if moved > 1.2 or speed > 3 or moveMag < 0.05 then
        unstuck.lastPos = p
        unstuck.lastMoveAt = now
        return
    end
    local delay = tonumber(S.unstuckDelay) or 2
    if now - unstuck.lastMoveAt >= delay and now - unstuck.lastFixAt > 2.5 then
        unstuck.lastFixAt = now
        local dest = p + Vector3.new(6, 8, 0)
        if unstuck.safePos and (p - unstuck.safePos).Magnitude > 12 then
            dest = unstuck.safePos + Vector3.new(0, 6, 0)
        end
        placeRoot(root, dest)
        S.status = tr("Auto Unstuck: nudged free")
        unstuck.lastPos = dest
        unstuck.lastMoveAt = now
    end
end

-- ---------------------------------------------------------------------------
-- Secondary loops
-- ---------------------------------------------------------------------------

-- Smart chests: nearest chest first, remember failed/stuck chests longer.
local function chestTick()
    local root = getRoot()
    if not root then return end
    local now = clock()
    local myPos = root.Position
    local candidates, seen = {}, {}
    local function consider(chest, part)
        if not chest or not part then return end
        local k = instKey(chest)
        if seen[k] then return end
        if now - (S.chestHandled[k] or -1e9) <= 4 then return end
        local ok, pos = pcall(function() return part.Position end)
        if not ok or not validPos(pos) then return end
        local dist = (pos - myPos).Magnitude
        if dist > 2600 then return end
        seen[k] = true
        candidates[#candidates + 1] = { key = k, obj = chest, pos = pos, dist = dist }
    end
    local chestModels = Workspace:FindFirstChild("ChestModels")
    if chestModels then
        for _, chest in ipairs(chestModels:GetChildren()) do
            local part = chest:FindFirstChild("RootPart") or chest:FindFirstChildWhichIsA("BasePart")
            consider(chest, part)
        end
    end
    for _, inst in ipairs(Workspace:GetChildren()) do
        if inst:IsA("BasePart") and (inst.Name == "Chest1" or inst.Name == "Chest2" or inst.Name == "Chest3") and inst.Transparency < 1 then
            consider(inst, inst)
        end
    end
    table.sort(candidates, function(a, b) return a.dist < b.dist end)
    for i = 1, math.min(3, #candidates) do
        local c = candidates[i]
        S.status = tr("Chest")
        local dest = c.pos + Vector3.new(0, 3, 0)
        local keep = function() return S.autoChest and S.running and not S.autoFarm end
        local arrived = tweenTo(dest, S.speed, keep)
        if arrived and keep() then
            S.chestHandled[c.key] = clock()
            holdAt(dest, 0.15)
            return
        elseif keep() then
            S.chestHandled[c.key] = clock() + 25
        end
    end
end

-- Smart fruits: nearest fruit first; unreachable ones are skipped for a while.
local function fruitTick()
    local root = getRoot()
    if not root then return end
    local now = clock()
    local myPos = root.Position
    local candidates = {}
    for _, inst in ipairs(Workspace:GetChildren()) do
        if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true)
            and not (type(S.fruitFilterPass) == "function" and not S.fruitFilterPass(inst.Name)) then
            local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
            if handle then
                local k = instKey(handle)
                if now - (S.fruitBlock[k] or -1e9) > 60 then
                    local ok, pos = pcall(function() return handle.Position end)
                    if ok and validPos(pos) and (pos - myPos).Magnitude <= 2600 then
                        candidates[#candidates + 1] = { key = k, obj = inst, handle = handle, pos = pos, dist = (pos - myPos).Magnitude }
                    end
                end
            end
        end
    end
    table.sort(candidates, function(a, b) return a.dist < b.dist end)
    for i = 1, math.min(3, #candidates) do
        local c = candidates[i]
        S.status = tr("Fruit: %s", c.obj.Name)
        local dest = c.pos + Vector3.new(0, 3, 0)
        local keep = function() return S.autoFruit and S.running and not S.autoFarm end
        local arrived = tweenTo(dest, S.speed, keep)
        if arrived and keep() then
            task.wait(0.3)
            if c.handle.Parent then
                holdAt(dest, 0.5, function() return S.autoFruit and S.running end)
                if c.handle.Parent then S.fruitBlock[c.key] = clock() + 60 end
            end
            return
        elseif keep() then
            S.fruitBlock[c.key] = clock() + 30
        end
    end
end

-- Fruit Alert: notify when a new fruit appears, keep recent history.
local fruitAlertHistory = {}
local fruitAlertSeen = {}
local fruitAlertPrimed = false

local function fruitAlertScan()
    if not S.fruitAlert and not fruitAlertPrimed then return end
    local now = clock()
    local current = {}
    for _, inst in ipairs(Workspace:GetChildren()) do
        if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
            local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
            if handle then
                local k = instKey(inst)
                current[k] = { key = k, name = inst.Name, at = now }
            end
        end
    end
    if not fruitAlertPrimed then
        for k in pairs(current) do fruitAlertSeen[k] = true end
        fruitAlertPrimed = true
        return
    end
    for k, row in pairs(current) do
        if not fruitAlertSeen[k] then
            fruitAlertSeen[k] = true
            if S.fruitAlert then
                table.insert(fruitAlertHistory, 1, { name = row.name, at = now })
                while #fruitAlertHistory > 20 do table.remove(fruitAlertHistory) end
                S.status = tr("Fruit spawned: %s", row.name)
                if type(S.notify) == "function" then pcall(S.notify, tr("Fruit spawned: %s", row.name)) end
                pcall(function()
                    local SoundService = game:GetService("SoundService")
                    local sound = Instance.new("Sound")
                    sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
                    sound.Volume = 0.5
                    sound.Parent = SoundService
                    sound:Play()
                    task.delay(1.5, function() pcall(function() sound:Destroy() end) end)
                end)
            end
        end
    end
    for k in pairs(fruitAlertSeen) do
        if not current[k] then fruitAlertSeen[k] = nil end
    end
end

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

-- ---------------------------------------------------------------------------
-- ESP (Fruit / Player / NPC / Chest)
-- ---------------------------------------------------------------------------

local espGui = nil
local aim = { target = nil, part = nil, pos = nil, lastAttack = 0, lastEquip = 0 }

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
    local entry = S.espEntries[key]
    if not entry then return end
    pcall(function() if entry.highlight then entry.highlight:Destroy() end end)
    pcall(function() if entry.billboard then entry.billboard:Destroy() end end)
    pcall(function() if entry.tracer then entry.tracer:Destroy() end end)
    S.espEntries[key] = nil
end

local function cleanupEsp()
    for key in pairs(S.espEntries) do removeEsp(key) end
    if espGui then pcall(function() espGui:Destroy() end); espGui = nil end
end

local function espColor(kind)
    if kind == "fruit" then return Color3.fromRGB(247, 188, 80) end
    if kind == "player" then return Color3.fromRGB(255, 100, 95) end
    if kind == "boss" then return Color3.fromRGB(214, 120, 255) end
    if kind == "chest" then return Color3.fromRGB(102, 218, 133) end
    return Color3.fromRGB(237, 237, 237)
end

local function espStateText(plr, hum, enemy)
    if plr then
        if S.killTargetName == plr.Name then return "FIGHT" end
        local okSafe, safe = pcall(function() return plr:GetAttribute("InSafeZone") or plr:GetAttribute("SafeZone") end)
        if okSafe and safe == true then return "SAFE" end
        local okCombat, combat = pcall(function() return plr:GetAttribute("InCombat") end)
        if okCombat and combat == true then return "COMBAT" end
    end
    if hum then
        local okSt, st = pcall(function() return hum:GetState() end)
        if okSt and st then
            local name = tostring(st):match("%.([%w]+)$") or tostring(st)
            if name == "Seated" or name == "PlatformStanding" or name == "Ragdoll" or name == "FallingDown" then return "DOWN" end
            if name == "Jumping" or name == "Freefall" then return "AIR" end
        end
        if hum.Sit then return "SIT" end
    end
    if enemy then return "ENEMY" end
    return "IDLE"
end

local function updateEspTracer(entry, cam, vp)
    local tracer = entry.tracer
    if not tracer then return end
    if not S.espTracer or not entry.part or not entry.part.Parent or not cam or type(cam.WorldToViewportPoint) ~= "function" then
        tracer.Visible = false
        return
    end
    local ok, sp, onScreen = pcall(function() return cam:WorldToViewportPoint(entry.part.Position) end)
    if not ok or not sp or onScreen == false then
        tracer.Visible = false
        return
    end
    local cx, cy = vp.X * 0.5, vp.Y
    local dx, dy = sp.X - cx, sp.Y - cy
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 4 then tracer.Visible = false; return end
    tracer.Visible = true
    tracer.Position = UDim2.fromOffset(cx + dx * 0.5, cy + dy * 0.5)
    tracer.Size = UDim2.fromOffset(len, 1)
    tracer.Rotation = math.deg(math.atan2(dy, dx))
    tracer.BackgroundColor3 = espColor(entry.kind)
end

local function espTick()
    local any = S.espFruit or S.espPlayer or S.espNpc or S.espChest or S.espTracer
    if type(S.v11EspOn) == "function" then
        local okV, extra = pcall(S.v11EspOn)
        if okV and extra then any = true end
    end
    if not any then
        if next(S.espEntries) ~= nil or espGui then cleanupEsp() end
        return
    end
    local gui = ensureEspGui()
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local seen = {}
    local showTracers = S.espTracer and (S.espFruit or S.espPlayer or S.espNpc or S.espChest or (type(S.v11EspOn) == "function" and S.v11EspOn()))

    local function add(obj, kind, part, label, hum, status)
        if not obj or not part or not part.Parent then return end
        local key = kind .. ":" .. instKey(obj)
        seen[key] = true
        local dist = root and (part.Position - myPos).Magnitude or 0
        local hp, maxHp = 100, 100
        if hum then
            hp = tonumber(hum.Health) or 0
            maxHp = math.max(1, tonumber(hum.MaxHealth) or 100)
        end
        local text = string.format("%s  [%dm]", label, math.floor(dist))
        local entry = S.espEntries[key]
        if not entry or entry.part ~= part or not entry.highlight or not entry.highlight.Parent or not entry.billboard or not entry.billboard.Parent then
            if entry then
                pcall(function() entry.highlight:Destroy() end)
                pcall(function() entry.billboard:Destroy() end)
                pcall(function() if entry.tracer then entry.tracer:Destroy() end end)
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
            billboard.Size = UDim2.fromOffset(170, 34)
            billboard.StudsOffset = Vector3.new(0, 3.0, 0)
            billboard.MaxDistance = 2000
            billboard.Parent = part

            local tag = Instance.new("TextLabel")
            tag.BackgroundTransparency = 0.35
            tag.BackgroundColor3 = Color3.fromRGB(7, 7, 8)
            tag.BorderSizePixel = 0
            tag.Size = UDim2.new(1, 0, 0, 15)
            tag.Text = text
            tag.Font = Enum.Font.Code
            tag.TextSize = 10
            tag.TextColor3 = color
            tag.TextXAlignment = Enum.TextXAlignment.Center
            tag.Parent = billboard

            local hpBg = Instance.new("Frame")
            hpBg.Name = "HPBack"
            hpBg.Position = UDim2.new(0, 5, 0, 18)
            hpBg.Size = UDim2.new(1, -10, 0, 5)
            hpBg.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
            hpBg.BorderSizePixel = 0
            hpBg.Parent = billboard

            local hpFill = Instance.new("Frame")
            hpFill.Name = "HPFill"
            hpFill.Position = UDim2.fromOffset(0, 0)
            hpFill.Size = UDim2.fromScale(1, 1)
            hpFill.BackgroundColor3 = Color3.fromRGB(102, 218, 133)
            hpFill.BorderSizePixel = 0
            hpFill.Parent = hpBg

            local stateLbl = Instance.new("TextLabel")
            stateLbl.Name = "State"
            stateLbl.Position = UDim2.new(0, 0, 0, 23)
            stateLbl.Size = UDim2.new(1, 0, 0, 11)
            stateLbl.BackgroundTransparency = 1
            stateLbl.Text = string.format("%s  HP %d/%d", status or "", math.floor(hp), math.floor(maxHp))
            stateLbl.Font = Enum.Font.Code
            stateLbl.TextSize = 9
            stateLbl.TextColor3 = color
            stateLbl.TextXAlignment = Enum.TextXAlignment.Center
            stateLbl.Parent = billboard

            local tracer = Instance.new("Frame")
            tracer.Name = "RyanESP_Tracer"
            tracer.AnchorPoint = Vector2.new(0.5, 0.5)
            tracer.BackgroundColor3 = color
            tracer.BackgroundTransparency = 0.35
            tracer.BorderSizePixel = 0
            tracer.Visible = false
            tracer.ZIndex = 2
            tracer.Parent = gui

            S.espEntries[key] = {
                highlight = highlight, billboard = billboard, tag = tag, part = part, kind = kind,
                hpFill = hpFill, stateLbl = stateLbl, tracer = tracer,
            }
        else
            entry.tag.Text = text
            entry.highlight.FillColor = espColor(kind)
            entry.highlight.OutlineColor = espColor(kind)
            entry.highlight.Adornee = obj
            entry.highlight.FillTransparency = 0.72
            entry.kind = kind
        end
        local live = S.espEntries[key]
        if live then
            local ratio = math.clamp(hp / maxHp, 0, 1)
            if live.hpFill then
                live.hpFill.Size = UDim2.fromScale(ratio, 1)
                if ratio > 0.55 then live.hpFill.BackgroundColor3 = Color3.fromRGB(102, 218, 133)
                elseif ratio > 0.25 then live.hpFill.BackgroundColor3 = Color3.fromRGB(247, 188, 80)
                else live.hpFill.BackgroundColor3 = Color3.fromRGB(255, 100, 95) end
            end
            if live.stateLbl then
                live.stateLbl.Text = string.format("%s  HP %d/%d", status or "", math.floor(hp), math.floor(maxHp))
            end
            live.tracer.Visible = showTracers
        end
    end

    if S.espFruit then
        for _, inst in ipairs(Workspace:GetChildren()) do
            if (inst:IsA("Tool") or inst:IsA("Model")) and string.find(string.lower(inst.Name), "fruit", 1, true) then
                local handle = inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart")
                add(inst, "fruit", handle, inst.Name, nil, "FRUIT")
            end
        end
    end
    if S.espPlayer then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 then
                    add(plr.Character, "player", hrp, plr.Name .. " " .. tostring(math.floor(hum.Health)) .. "hp", hum, espStateText(plr, hum, nil))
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
                    local hum = enemy:FindFirstChildOfClass("Humanoid")
                    local kind = isBossModel and isBossModel(enemy) and "boss" or "npc"
                    add(enemy, kind, hrp, (kind == "boss" and "[BOSS] " or "") .. enemy.Name, hum, espStateText(nil, hum, true))
                end
            end
        end
    end
    if S.espChest then
        local chestModels = Workspace:FindFirstChild("ChestModels")
        if chestModels then
            for _, chest in ipairs(chestModels:GetChildren()) do
                local part = chest:FindFirstChild("RootPart") or chest:FindFirstChildWhichIsA("BasePart")
                add(chest, "chest", part, "Chest", nil, "LOOT")
            end
        end
        for _, inst in ipairs(Workspace:GetChildren()) do
            if inst:IsA("BasePart") and (inst.Name == "Chest1" or inst.Name == "Chest2" or inst.Name == "Chest3") and inst.Transparency < 1 then
                add(inst, "chest", inst, inst.Name, nil, "LOOT")
            end
        end
    end

    if type(S.v11EspExtra) == "function" then pcall(S.v11EspExtra, add) end

    for key, entry in pairs(S.espEntries) do
        if not seen[key] or not entry.part or not entry.part.Parent then removeEsp(key) end
    end

    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or viewportSize()
    for _, entry in pairs(S.espEntries) do updateEspTracer(entry, cam, vp) end
end

-- ---------------------------------------------------------------------------
-- Aimbot (Player / NPC camera lock + swing when in reach)
-- ---------------------------------------------------------------------------

local function playerBountyValue(plr)
    local bounty = 0
    pcall(function()
        local ls = plr:FindFirstChild("leaderstats")
        local b = ls and (ls:FindFirstChild("Bounty") or ls:FindFirstChild("PirateBounty"))
        bounty = b and tonumber(b.Value) or 0
    end)
    return bounty or 0
end

local function targetAllowed(plr)
    if not plr or plr == LocalPlayer then return false end
    local nm = string.lower(tostring(plr.Name))
    local bl = S.targetBlacklist
    if type(bl) == "table" and (bl[nm] or bl[tostring(plr.Name)]) then return false end
    local wl = S.targetWhitelist
    if type(wl) == "table" then
        local has = false
        for k, v in pairs(wl) do
            if v then has = true; break end
        end
        if has then
            local found = false
            for k, v in pairs(wl) do
                if v and string.lower(tostring(k)) == nm then found = true; break end
            end
            if not found then return false end
        end
    end
    if S.targetIgnoreTeam then
        local okP, pt = pcall(function() return plr.Team end)
        local okL, lt = pcall(function() return LocalPlayer.Team end)
        if okP and okL and pt ~= nil and lt ~= nil and pt == lt then return false end
    end
    if S.targetIgnoreSafe then
        local okA, safe = pcall(function() return plr:GetAttribute("InSafeZone") or plr:GetAttribute("SafeZone") end)
        if okA and safe == true then return false end
        local okF, ff = pcall(function()
            local ch = plr.Character
            return ch and ch:FindFirstChild("ForceField") ~= nil
        end)
        if okF and ff then return false end
    end
    return true
end

local function targetRank(row)
    local priority = S.targetPriority or "nearest"
    if priority == "lowhp" then return (row.hp or 0) / math.max(1, row.maxHp or 100) end
    if priority == "bounty" then return -(row.bounty or 0) end
    return row.dist or 0
end

local function smoothCameraLook(camera, camPos, targetPos)
    local goal = CFrame.lookAt(camPos, targetPos)
    local smooth = math.clamp(tonumber(S.aimSmooth) or 0.35, 0, 1)
    local alpha = math.clamp(1 - smooth * 0.85, 0.08, 1)
    if alpha >= 0.999 then camera.CFrame = goal; return end
    local ok, mixed = pcall(function() return camera.CFrame:Lerp(goal, alpha) end)
    if ok and mixed then camera.CFrame = mixed else camera.CFrame = goal end
end

local function predictedPos(model, part)
    local pos = part.Position
    if not S.aimPredictOn then return pos end
    local hrp = model and model:FindFirstChild("HumanoidRootPart")
    local vel = Vector3.new(0, 0, 0)
    pcall(function()
        vel = (hrp and (hrp.AssemblyLinearVelocity or hrp.Velocity))
            or ((part.AssemblyLinearVelocity or part.Velocity))
            or Vector3.new(0, 0, 0)
    end)
    return pos + vel * (tonumber(S.aimPredict) or 0.2)
end

local function aimPick()
    local root = getRoot()
    if not root then return nil, nil, nil end
    local camera = Workspace.CurrentCamera
    local vp = camera and camera.ViewportSize
    local camPos = camera and camera.CFrame and camera.CFrame.Position
    local look = camera and camera.CFrame and camera.CFrame.LookVector
    local best, bestPart, bestPos, bestDist = nil, nil, nil, math.huge
    local function consider(model, part, plr)
        if not model or not part or not part.Parent then return end
        if plr and not targetAllowed(plr) then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        local pos = predictedPos(model, part)
        if S.aimFovOn and camera and vp and type(camera.WorldToViewportPoint) == "function" then
            local ok, sp, onScreen = pcall(function() return camera:WorldToViewportPoint(pos) end)
            if ok and sp then
                if onScreen == false then return end
                local dx, dy = sp.X - vp.X * 0.5, sp.Y - vp.Y * 0.5
                local radius = (tonumber(S.aimFovSize) or 220) * 0.5
                if dx * dx + dy * dy > radius * radius then return end
            end
        end
        if camera and camPos and look and (tonumber(S.aimMaxAngle) or 120) < 359 then
            local dir = pos - camPos
            if dir.Magnitude > 0.01 then
                local dot = math.clamp(look:Dot(dir.Unit), -1, 1)
                local angle = math.deg(math.acos(dot))
                if angle > (tonumber(S.aimMaxAngle) or 120) * 0.5 then return end
            end
        end
        local d = (pos - root.Position).Magnitude
        if d < bestDist then best, bestPart, bestPos, bestDist = model, part, pos, d end
    end
    if S.aimbotPlayer then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                consider(plr.Character, plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart"), plr)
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
    return best, bestPart, bestPos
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
        aim.part = nil
        aim.pos = nil
        restorePov()
        return
    end
    local camera = Workspace.CurrentCamera
    local root = getRoot()
    if not camera or not root then aim.target = nil; aim.part = nil; aim.pos = nil; restorePov(); return end
    local target, part, tpos = aimPick()
    aim.target = target
    aim.part = part
    aim.pos = tpos
    if not target or not part then restorePov(); return end
    tpos = tpos or part.Position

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
        pcall(function() smoothCameraLook(camera, camPos, tpos) end)
    else
        restorePov()
        pcall(function() smoothCameraLook(camera, camera.CFrame.Position, tpos) end)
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
    if S.invokeBusy then return end
    local auto = S.autoCombat and (S.autoFarm or S.killTargetName or S.autoBoss or S.autoScanKill)
    if not (S.killAura or S.ultraKillAura or auto) then return end
    local list = scanLivingEnemies(nil)
    if #list == 0 then return end
    local radius = tonumber(S.auraRadius) or 60
    if S.hitboxSuper or S.ultraKillAura or S.ultraFastAttack then
        radius = math.max(radius, 140)
    end
    local best = nil
    for _, row in ipairs(list) do
        if (row.dist or 1e9) <= radius then best = row; break end
    end
    if not best then return end
    local now = clock()
    local equipGap = S.ultraFastAttack and 0.25 or (S.superAttack and 0.35 or 0.8)
    if now - (aim.auraEquip or -10) > equipGap then
        aim.auraEquip = now
        ensureWeapon()
    end
    if S.ultraFastAttack or S.superAttack or S.fastAttack or S.noCooldown then boostCombatFramework() end
    if S.remoteM1 and ensureNet() then
        local ok = remoteSwing(best.model, S.superAttack or S.ultraFastAttack)
        if not ok and S.ultraFastAttack and now - (aim.auraClick or -10) > 0.02 then
            aim.auraClick = now
            clickAttack()
        end
    elseif now - (aim.auraClick or -10) > (S.ultraFastAttack and 0.015 or S.superAttack and 0.025 or 0.08) then
        aim.auraClick = now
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
        S.status = tr("Kill Player: target is dead or missing")
        return false
    end
    if S.autoEnableCombat then S.autoEnableCombat() end
    kill.target = player
    S.killTargetName = player.Name
    kill.lastHp = hum.Health
    kill.lastHpAt = clock()
    kill.lastEquip = 0
    kill.lastClick = 0
    kill.startedAt = clock()
    S.status = tr("Kill Player -> %s", player.Name)
    return true
end

local function collectKillPlayers()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and targetAllowed(plr) then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and validPos(hrp.Position) then
                out[#out + 1] = {
                    player = plr, model = plr.Character, name = plr.Name,
                    hp = hum.Health, maxHp = hum.MaxHealth or 100,
                    bounty = playerBountyValue(plr),
                    dist = (hrp.Position - myPos).Magnitude, pos = hrp.Position,
                }
            end
        end
    end
    local bf = tostring(S.bountyFilter or "")
    table.sort(out, function(a, b)
        if bf == "Low HP" and (a.hp or 0) ~= (b.hp or 0) then return (a.hp or 0) < (b.hp or 0) end
        if bf == "High Bounty" and (a.bounty or 0) ~= (b.bounty or 0) then return (a.bounty or 0) > (b.bounty or 0) end
        if bf == "Nearest" and (a.dist or 0) ~= (b.dist or 0) then return (a.dist or 0) < (b.dist or 0) end
        local ra, rb = targetRank(a), targetRank(b)
        if ra == rb then return (a.dist or 0) < (b.dist or 0) end
        return ra < rb
    end)
    return out
end

local function killPlayerTick()
    -- auto bounty hunter: filtered candidates, priority nearest / low HP / bounty
    if S.bountyHunter and not S.killTargetName then
        local list = collectKillPlayers()
        local best = nil
        for _, row in ipairs(list) do
            if (row.bounty or 0) > 0 then best = row.player; break end
        end
        if best then startKillPlayer(best) end
    end

    if not S.killTargetName and not kill.target then return end
    local plr = kill.target
    if not plr or not plr.Parent then
        plr = Players:FindFirstChild(S.killTargetName or "")
        kill.target = plr
    end
    if not plr then stopKillPlayer(tr("Kill Player: target left")); return end
    S.killTargetName = plr.Name
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or hum.Health <= 0 or not hrp then
        stopKillPlayer(tr("Kill Player: %s dead", plr.Name))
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
        local aimPoint = predictedPos(char, hrp) + Vector3.new(0, 1, 0)
        pcall(function()
            camera.CameraType = Enum.CameraType.Scriptable
            smoothCameraLook(camera, camPos, aimPoint)
        end)
    end

    if S.ultraFastAttack or S.fastAttack or S.superAttack then boostCombatFramework() end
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
local COMBO_PRESETS = {
    { name = "DEFAULT", keys = { "Z", "X", "C", "V" } },
    { name = "FRUIT", keys = { "Z", "X", "C", "V", "X" } },
    { name = "SWORD", keys = { "Z", "X", "C" } },
    { name = "CUSTOM", keys = { "Z", "X", "C", "V" } },
}

local function parseComboKeys(text)
    local keys = {}
    for token in string.gmatch(tostring(text or ""), "[^,%s]+") do
        local keyName = string.upper(token)
        if Enum.KeyCode[keyName] then keys[#keys + 1] = keyName end
        if #keys >= 10 then break end
    end
    if #keys == 0 then keys = { "Z", "X", "C", "V" } end
    return keys
end

local function activeCombo()
    local idx = tonumber(S.comboPreset) or 1
    local preset = COMBO_PRESETS[((idx - 1) % #COMBO_PRESETS) + 1]
    if preset.name == "CUSTOM" then return preset, parseComboKeys(S.customCombo) end
    return preset, preset.keys
end

local function autoComboTick()
    if not S.autoCombo then return end
    local now = clock()
    local delay = math.clamp(tonumber(S.comboDelay) or 0.15, 0.05, 1)
    if now - (kill.lastCombo or -1e9) < delay then return end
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
    local _, keys = activeCombo()
    if #keys == 0 then return end
    S.comboIndex = ((tonumber(S.comboIndex) or 0) % #keys) + 1
    local keyName = keys[S.comboIndex]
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

local function autoDodgeTick()
    if not S.autoDodge then return end
    local root = getRoot()
    if not root or S.fly then return end
    local now = clock()
    if now - (S.dodgeLastAt or -1e9) < 1.25 then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and targetAllowed(plr) then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local delta = root.Position - hrp.Position
                local dist = delta.Magnitude
                if dist > 0.1 and dist <= 38 then
                    local vel = Vector3.new(0, 0, 0)
                    pcall(function() vel = hrp.AssemblyLinearVelocity or hrp.Velocity or Vector3.new(0, 0, 0) end)
                    local approaching = (vel.Magnitude > 4 and (delta:Dot(vel) > 0)) or dist <= 16
                    if approaching then
                        local flat = Vector3.new(delta.X, 0, delta.Z)
                        if flat.Magnitude < 0.1 then flat = Vector3.new(1, 0, 0) end
                        flat = flat.Unit
                        local side = Vector3.new(-flat.Z, 0, flat.X)
                        S.dodgeLastAt = now
                        pcall(function()
                            root.AssemblyLinearVelocity = side * 120 + Vector3.new(0, 32, 0)
                        end)
                        S.status = tr("Auto Dodge!")
                        return
                    end
                end
            end
        end
    end
end

local function autoKenTick()
    if not S.autoKen then return end
    local now = clock()
    if now - kill.lastKen < 5 then return end
    local root = getRoot()
    if not root then return end
    local near = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and targetAllowed(plr) then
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
    S.status = tr("LOW HP -> Escape teleport")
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

local function scanBosses()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    local myLevel = tonumber(S.level) or 0
    local folders = { Workspace:FindFirstChild("Enemies"), Workspace:FindFirstChild("Bosses") }
    for _, folder in ipairs(folders) do
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") and enemyAlive(model) and isBossModel(model) then
                    local hrp = model:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local okP, pos = pcall(function() return hrp.Position end)
                        if okP and validPos(pos) then
                            local okLv, lv = pcall(function()
                                local n = tonumber(string.match(tostring(model.Name), "[Ll][Vv]%.?%s*(%d+)"))
                                if n then return n end
                                local hm = model:FindFirstChildOfClass("Humanoid")
                                if hm and (hm.MaxHealth or 0) > 0 then return math.floor(hm.MaxHealth / 50) end
                                return nil
                            end)
                            if not okLv then lv = nil end
                            local diff = lv and myLevel > 0 and math.abs(lv - myLevel) or 0
                            out[#out + 1] = { model = model, pos = pos, dist = (pos - myPos).Magnitude, level = lv, diff = diff }
                        end
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.diff == b.diff then return a.dist < b.dist end
        return a.diff < b.diff
    end)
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
                            S.status = tr("Collect: %s", inst.Name)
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
        S.status = tr("Time Rewind: no history yet")
        return
    end
    local snapshots = {}
    for i = 1, #moveHistory do snapshots[i] = moveHistory[i] end
    table.clear(moveHistory)
    histLastPos = nil
    S.status = tr("Time Rewind...")
    task.spawn(function()
        for i = #snapshots, 1, -1 do
            if not S.running then break end
            local root = getRoot()
            if not root then break end
            placeRoot(root, snapshots[i])
            task.wait(0.018)
        end
        S.status = tr("Time Rewind done")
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
    if not root then S.status = tr("Teleport: no character"); return end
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
        S.status = tr("Teleport: no %s found", kind)
        return
    end
    local dest = targetPos + Vector3.new(0, 3, 0)
    S.status = tr("Teleport -> %s", tostring(label))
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
        S.status = tr("Teleport: target is gone")
        return
    end
    if entry.kind == "island" then
        teleportToIsland(entry)
        return
    end
    if not entry.model or not entry.model.Parent then
        S.status = tr("Teleport: target is gone")
        return
    end
    local part
    if entry.kind == "fruit" then
        part = entry.model:FindFirstChild("Handle") or entry.model:FindFirstChildWhichIsA("BasePart")
    else
        local hum = entry.model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then S.status = tr("Teleport: target is dead"); return end
        part = entry.model:FindFirstChild("HumanoidRootPart") or entry.model:FindFirstChild("Head")
    end
    local ok, pos = pcall(function() return part and part.Position end)
    if not part or not ok or not validPos(pos) then
        S.status = tr("Teleport: target position invalid")
        return
    end
    local dest = pos + Vector3.new(0, 3, 0)
    S.status = tr("Teleport -> %s", tostring(entry.name))
    tweenTo(dest, S.speed, function() return S.running end)
    holdAt(dest, 0.2)
end

-- ---------------------------------------------------------------------------
-- Extra toggles: Fullbright / No Fog / Low Graphics / Hide Players / NoClip
-- ---------------------------------------------------------------------------

local savedEnv = { fullbright = nil, noFog = nil, lowGraphics = nil, lowFx = nil }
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
        if S.lowFx then
            if not savedEnv.lowFx then
                savedEnv.lowFx = { GlobalShadows = Lighting.GlobalShadows, list = {} }
                Lighting.GlobalShadows = false
                local effects = {}
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
                        or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
                        effects[#effects + 1] = d
                        if #effects >= 350 then break end
                    end
                end
                for _, d in ipairs(effects) do
                    local okE, en = pcall(function() return d.Enabled end)
                    if okE then
                        savedEnv.lowFx.list[#savedEnv.lowFx.list + 1] = { obj = d, enabled = en }
                        pcall(function() d.Enabled = false end)
                    end
                end
            end
        elseif savedEnv.lowFx then
            local sv = savedEnv.lowFx
            for _, row in ipairs(sv.list or {}) do
                pcall(function() if row.obj and row.obj.Parent then row.obj.Enabled = row.enabled end end)
            end
            Lighting.GlobalShadows = sv.GlobalShadows
            savedEnv.lowFx = nil
        end
    end

    -- v9: camera FOV
    pcall(function()
        local camera = Workspace.CurrentCamera
        if camera and tonumber(S.cameraFov) then
            camera.FieldOfView = tonumber(S.cameraFov) or 70
        end
    end)

    -- v9: mute game sounds (restorable)
    savedEnv.sound = savedEnv.sound or {}
    local okSnd, SoundService = pcall(function() return game:GetService("SoundService") end)
    if okSnd and SoundService then
        if S.muteGame then
            local count = 0
            for _, d in ipairs(SoundService:GetDescendants()) do
                if d:IsA("Sound") then
                    if savedEnv.sound[d] == nil then
                        local okV, v = pcall(function() return d.Volume end)
                        if okV then savedEnv.sound[d] = v end
                    end
                    pcall(function() d.Volume = 0 end)
                    count = count + 1
                    if count >= 400 then break end
                end
            end
        elseif next(savedEnv.sound) ~= nil then
            for obj, vol in pairs(savedEnv.sound) do
                pcall(function() if obj and obj.Parent then obj.Volume = vol end end)
            end
            table.clear(savedEnv.sound)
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
        -- v9: hide accessories
        savedEnv.accessory = savedEnv.accessory or {}
        for _, acc in ipairs(char:GetChildren()) do
            local okAcc, isAcc = pcall(function() return acc:IsA("Accessory") or acc:IsA("Accoutrement") end)
            if okAcc and isAcc then
                for _, part in ipairs(acc:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if S.hideAccessories then
                            if savedEnv.accessory[part] == nil then
                                local okT, tr = pcall(function() return part.Transparency end)
                                savedEnv.accessory[part] = okT and tr or 0
                            end
                            pcall(function()
                                part.LocalTransparencyModifier = 1
                                part.Transparency = 1
                            end)
                        elseif savedEnv.accessory[part] ~= nil then
                            local orig = savedEnv.accessory[part]
                            pcall(function()
                                part.Transparency = orig
                                part.LocalTransparencyModifier = S.invisible and 1 or 0
                            end)
                            savedEnv.accessory[part] = nil
                        end
                    end
                end
            end
        end
        -- v9: freeze character by anchoring root
        local rootF = getRoot()
        if rootF then
            if S.freezeChar then
                if not savedEnv.anchor then
                    local okA, a = pcall(function() return rootF.Anchored end)
                    savedEnv.anchor = { root = rootF, value = okA and a or false }
                end
                pcall(function() rootF.Anchored = true end)
            elseif savedEnv.anchor then
                local savedA = savedEnv.anchor
                if savedA.root then pcall(function() savedA.root.Anchored = savedA.value end) end
                savedEnv.anchor = nil
            end
        end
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
    local superOn = S.hitboxSuper
    if not S.hitboxExpand and not superOn then
        if next(hitboxSaved) ~= nil then restoreHitboxes() end
        return
    end
    local size
    if superOn then
        size = math.clamp(math.max(tonumber(S.hitboxSize) or 35, tonumber(S.hitboxSuperSize) or 90), 20, 220)
    else
        size = math.clamp(tonumber(S.hitboxSize) or 35, 8, 120)
    end
    local partNames = superOn
        and { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso" }
        or { "Head", "HumanoidRootPart" }
    local seen = {}
    local folder = Workspace:FindFirstChild("Enemies")
    if folder then
        for _, enemy in ipairs(folder:GetChildren()) do
            if enemy:IsA("Model") and enemyAlive(enemy) then
                for _, partName in ipairs(partNames) do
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
    S.status = tr("Died: rejoining server...")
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
        S.status = tr("Teleport: island invalid")
        return
    end
    S.status = tr("Teleport -> %s", tostring(entry.name))
    tweenTo(entry.pos, S.speed, function() return S.running end)
    holdAt(entry.pos, 0.15)
end

local function serverHop()
    S.status = tr("Server hop: searching...")
    task.spawn(function()
        local ok, err = pcall(function()
            local placeId = game.PlaceId
            local url = "https://games.roblox.com/v1/games/" .. tostring(placeId)
                .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
            local raw = game:HttpGet(url)
            local http = game:GetService("HttpService")
            local data = http:JSONDecode(raw)
            local currentJob = game.JobId
            local list = {}
            for _, srv in ipairs((data and data.data) or {}) do
                local playing = tonumber(srv.playing)
                if srv.id and srv.id ~= currentJob and playing then
                    list[#list + 1] = { id = srv.id, playing = playing }
                end
            end
            if #list == 0 then
                S.status = tr("Server hop: no server found")
                return
            end
            local chosen = list[math.random(1, #list)]
            local pick = chosen.id
            local low = chosen.playing
            S.status = tr("Server hop: %d players...", low)
            game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, pick, LocalPlayer)
        end)
        if not ok then S.status = tr("Server hop failed: %s", tostring(err)) end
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

S.cleanupAimFov = function()
    local st = S.aimFovState
    if st then
        if st.ring then pcall(function() st.ring:Destroy() end) end
        if st.gui then pcall(function() st.gui:Destroy() end) end
    end
    S.aimFovState = nil
end

S.updateAimFov = function()
    if not S.aimFovOn then
        if S.aimFovState then S.cleanupAimFov() end
        return
    end
    local camera = Workspace.CurrentCamera
    local vp = camera and camera.ViewportSize or viewportSize and viewportSize()
    if not vp then vp = Vector2.new(1080, 1920) end
    if not S.aimFovState or not S.aimFovState.gui or not S.aimFovState.gui.Parent then
        local okHidden, hidden = pcall(function() return gethui and gethui() end)
        local parent = (okHidden and hidden) or LocalPlayer:WaitForChild("PlayerGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "RyanBF_FOV"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 9997
        gui.IgnoreGuiInset = true
        gui.Parent = parent
        protectInstance(gui)
        local ring = Instance.new("Frame")
        ring.Name = "FovRing"
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ring
        local outline = Instance.new("UIStroke")
        outline.Thickness = 1.5
        outline.Color = Color3.fromRGB(237, 237, 237)
        outline.Transparency = 0.25
        outline.Parent = ring
        ring.Parent = gui
        S.aimFovState = { gui = gui, ring = ring }
    end
    local size = math.max(24, tonumber(S.aimFovSize) or 220)
    S.aimFovState.ring.Size = UDim2.fromOffset(size, size)
    S.aimFovState.ring.Position = UDim2.new(0, vp.X * 0.5, 0, vp.Y * 0.5)
end

S.startClickTp = function()
    if S.clickTpConn then return end
    local uis = game:GetService("UserInputService")
    S.clickTpConn = uis.InputBegan:Connect(function(input, processed)
        if processed or not S.running or S.panic or not S.clickTp then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local camera = Workspace.CurrentCamera
        local root = getRoot()
        if not camera or not root then return end
        local ok, ray = pcall(function() return camera:ScreenPointToRay(input.Position.X, input.Position.Y) end)
        if not ok or not ray then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local filter = {}
        local char = getChar()
        if char then filter[#filter + 1] = char end
        params.FilterDescendantsInstances = filter
        local okR, hit = pcall(function() return Workspace:Raycast(ray.Origin, ray.Direction * 2000, params) end)
        if okR and hit and hit.Position and validPos(hit.Position) then
            placeRoot(root, hit.Position + Vector3.new(0, 3.5, 0))
            S.status = tr("Teleport -> %s", "Click TP")
        end
    end)
end

-- ---------------------------------------------------------------------------
-- v10: 31 utilities + browser hubs helpers
-- (wrapped in a closure to keep the main chunk below the Lua local limit)
-- ---------------------------------------------------------------------------
do (function()
    local function copyText(text)
        local s = tostring(text or "")
        S.lastCopied = s
        local fn = setclipboard or toclipboard
        if type(fn) == "function" then
            local ok = pcall(fn, s)
            if ok then return true end
        end
        return false
    end

    local function openUrl(url)
        S.lastOpenedUrl = tostring(url or "")
        local ok = false
        if type(url) == "string" and #url > 0 then
            local okS, svc = pcall(function() return game:GetService("GuiService") end)
            if okS and svc then
                ok = pcall(function() svc:OpenBrowserWindow(url) end)
            end
        end
        if ok then
            S.status = tr("Opened in browser: %s", url)
        else
            local copied = copyText(url)
            if copied then
                S.status = tr("Link copied (browser unavailable): %s", url)
            else
                S.status = tr("Open link failed: %s", url)
            end
        end
        return ok
    end

    local function urlEncode(str)
        return (string.gsub(tostring(str or ""), "([^%w%-%_%.%~])", function(c)
            return string.format("%%%02X", string.byte(c))
        end))
    end

    local function addWebHistory(mode, query)
        if mode ~= "youtube" and mode ~= "google" then return end
        query = tostring(query or ""):match("^%s*(.-)%s*$")
        if query == "" then return end
        S.webHistory = S.webHistory or {}
        for i, row in ipairs(S.webHistory) do
            if row.mode == mode and string.lower(tostring(row.q or "")) == string.lower(query) then
                table.remove(S.webHistory, i)
                break
            end
        end
        table.insert(S.webHistory, 1, { mode = mode, q = query })
        while #S.webHistory > 12 do table.remove(S.webHistory) end
        if type(S.saveRuntime) == "function" then pcall(S.saveRuntime) end
    end

    local function nearestChestPos()
        local root = getRoot()
        local myPos = root and root.Position or Vector3.new(0, 0, 0)
        local bestPos, bestDist = nil, math.huge
        local function consider(part)
            if not part then return end
            local okP, p = pcall(function() return part.Position end)
            if okP and validPos(p) then
                local d = (p - myPos).Magnitude
                if d < bestDist then bestPos, bestDist = p, d end
            end
        end
        local models = Workspace:FindFirstChild("ChestModels")
        if models then
            for _, chest in ipairs(models:GetChildren()) do
                consider(chest:FindFirstChild("RootPart") or chest:FindFirstChildWhichIsA("BasePart"))
            end
        end
        for _, inst in ipairs(Workspace:GetChildren()) do
            if inst:IsA("BasePart") and (inst.Name == "Chest1" or inst.Name == "Chest2" or inst.Name == "Chest3") then
                consider(inst)
            end
        end
        return bestPos
    end

    local LOADER_URL = "https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/blox_fruits_ryan.lua?v=12"
    local ABOUT_TEXT = table.concat({
        "RYAN MODS — Blox Fruits Hub v12",
        "Loader: loadstring(game:HttpGet(\"" .. LOADER_URL .. "\"))()",
        "Browser Hub + 200 features + Fruit Rain + private gallery (???1)",
        "Repo: https://github.com/hiliuq/ryan-mods-bloxfruits",
    }, "\n")

    local function ask(ctx, title, defaultText, cb)
        if ctx and type(ctx.prompt) == "function" then
            ctx.prompt(tr(title), defaultText or "", cb)
            return true
        end
        return false
    end

    local function done(ctx)
        if ctx and type(ctx.refresh) == "function" then pcall(ctx.refresh) end
    end

    local function copyResult(text, label)
        local copied = copyText(text)
        if copied then
            S.status = tr("Copied: %s", tostring(label or text))
        else
            S.status = tr("Clipboard unavailable; result: %s", tostring(text):sub(1, 100))
        end
        done(nil)
        return copied
    end

    S.openExternalUrl = openUrl
    S.copyText = copyText
    S.addWebHistory = addWebHistory
    S.urlEncode = urlEncode

    S.runUtil = function(key, ctx)
        local root = getRoot()
        if key == "youtubeHub" then
            if ctx and ctx.openHub then ctx.openHub("youtube") end
        elseif key == "googleHub" then
            if ctx and ctx.openHub then ctx.openHub("google") end
        elseif key == "copyLoader" then
            local text = "loadstring(game:HttpGet(\"" .. LOADER_URL .. "\"))()"
            copyResult(text, text)
        elseif key == "copyAbout" then
            copyResult(ABOUT_TEXT, "script info")
        elseif key == "copyServerId" then
            local jobId = "?"
            pcall(function() jobId = tostring(game.JobId) end)
            copyResult(jobId, jobId)
        elseif key == "copyPlayers" then
            local names = {}
            for _, plr in ipairs(Players:GetPlayers()) do names[#names + 1] = plr.Name end
            if #names == 0 then names[1] = LocalPlayer.Name end
            local text = table.concat(names, ", ")
            copyResult(text, text)
        elseif key == "copyCoords" then
            local text = "0, 0, 0"
            if root and root.Position then
                local p = root.Position
                text = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
            end
            copyResult(text, text)
        elseif key == "copyStatus" then
            copyResult(tostring(S.status or ""), "status")
        elseif key == "copyQuest" then
            local text = string.format("Sea %s | Lv %s | Faction %s | Quest %s | Mob %s",
                tostring(S.sea or "?"), tostring(S.level or "?"), tostring(currentFaction() or "?"),
                tostring(S.currentFarmKey or "-"), tostring(S.currentFarmMob or "-"))
            copyResult(text, text)
        elseif key == "copyWaypoints" then
            local raw = jsonEncode(S.waypoints or {}) or "[]"
            copyResult(raw, "waypoints")
        elseif key == "cameraFov" then
            local list = { 70, 85, 100, 120 }
            local cur = tonumber(S.cameraFov) or 70
            local idx = 1
            for i, v in ipairs(list) do if v == cur then idx = i end end
            S.cameraFov = list[idx % #list + 1]
            pcall(function()
                local camera = Workspace.CurrentCamera
                if camera then camera.FieldOfView = S.cameraFov end
            end)
            S.status = tr("Camera FOV: %s", tostring(S.cameraFov))
            done(ctx)
        elseif key == "resetCamera" then
            S.cameraFov = 70
            pcall(function()
                local camera = Workspace.CurrentCamera
                if camera then
                    camera.FieldOfView = 70
                    camera.CameraType = Enum.CameraType.Custom
                end
            end)
            S.status = tr("Camera reset")
            done(ctx)
        elseif key == "randomPick" then
            ask(ctx, "Random Picker", "A, B, C", function(text)
                local items = {}
                for token in string.gmatch(tostring(text or ""), "[^,]+") do
                    local t = token:match("^%s*(.-)%s*$")
                    if t ~= "" then items[#items + 1] = t end
                end
                if #items == 0 then S.status = tr("Invalid expression"); done(ctx); return end
                local pick = items[math.random(1, #items)]
                S.lastResult = pick
                copyText(pick)
                S.status = tr("Result: %s", pick)
                done(ctx)
            end)
        elseif key == "aboutScript" then
            if ctx and type(ctx.list) == "function" then ctx.list("about") end
        elseif key == "serverInfo" then
            if ctx and type(ctx.list) == "function" then ctx.list("server") end
        elseif key == "passwordGen" then
            ask(ctx, "Password Generator", "16", function(text)
                local len = math.clamp(tonumber(text) or 16, 4, 64)
                local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*-_=+"
                local out = {}
                for i = 1, len do
                    local idx = math.random(1, #chars)
                    out[i] = chars:sub(idx, idx)
                end
                local pwd = table.concat(out)
                S.lastResult = pwd
                copyText(pwd)
                S.status = tr("Result: %s", pwd)
                done(ctx)
            end)
        elseif key == "textStats" then
            ask(ctx, "Text Counter", "", function(text)
                local str = tostring(text or "")
                local _, words = string.gsub(str, "%S+", "")
                local _, nl = string.gsub(str, "\n", "")
                local summary = string.format("Chars: %d | Words: %d | Lines: %d", #str, words, nl + 1)
                S.lastResult = summary
                copyText(summary)
                S.status = summary
                done(ctx)
            end)
        elseif key == "caseUpper" then
            ask(ctx, "UPPERCASE Text", "", function(text)
                local out = string.upper(tostring(text or ""))
                S.lastResult = out
                copyText(out)
                S.status = tr("Result: %s", out:sub(1, 100))
                done(ctx)
            end)
        elseif key == "caseLower" then
            ask(ctx, "lowercase Text", "", function(text)
                local out = string.lower(tostring(text or ""))
                S.lastResult = out
                copyText(out)
                S.status = tr("Result: %s", out:sub(1, 100))
                done(ctx)
            end)
        elseif key == "respawnChar" then
            local char = getChar()
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.Health = 0 end) end
            S.status = tr("Respawn requested")
            done(ctx)
        elseif key == "teleportSpawn" then
            local pos = nil
            pcall(function()
                local rl = LocalPlayer.RespawnLocation
                if rl and rl.Position and type(rl.Position.X) == "number" then pos = rl.Position end
            end)
            if not pos then
                pcall(function()
                    local sp = Workspace:FindFirstChildWhichIsA("SpawnLocation")
                    if sp and sp.Position then pos = sp.Position end
                end)
            end
            if not pos and Pos then
                pos = Pos.pirateStarter or Pos.sea1First or Pos.jungle
            end
            if root and pos and validPos(pos) then
                placeRoot(root, pos + Vector3.new(0, 3, 0))
                S.status = tr("Teleport -> %s", "Spawn")
            else
                S.status = tr("No spawn found")
            end
            done(ctx)
        elseif key == "teleportQuest" or key == "teleportFarmSpot" then
            local key2 = S.currentFarmKey
            if not key2 then
                key2 = selectQuestKey(detectSea(), readLevel() or S.level or 1, currentFaction())
            end
            local pos = nil
            if key2 then
                if key == "teleportQuest" then pos = giverPos(key2) else pos = farmPos(key2) end
            end
            if root and pos and validPos(pos) then
                placeRoot(root, pos + Vector3.new(0, 3, 0))
                S.status = tr("Teleport -> %s", key == "teleportQuest" and "Quest Giver" or "Farm Spot")
            else
                S.status = tr(key == "teleportQuest" and "No quest giver" or "No farm spot")
            end
            done(ctx)
        elseif key == "teleportBoss" then
            local pick = scanBosses()[1]
            local pos = pick and pick.pos
            if root and pos and validPos(pos) then
                placeRoot(root, pos + Vector3.new(0, 3, 0))
                S.status = tr("Teleport -> %s", tostring(pick.model and pick.model.Name or "Boss"))
            else
                S.status = tr("No boss found")
            end
            done(ctx)
        elseif key == "teleportChest" then
            local pos = nearestChestPos()
            if root and pos and validPos(pos) then
                placeRoot(root, pos + Vector3.new(0, 3, 0))
                S.status = tr("Teleport -> %s", "Chest")
            else
                S.status = tr("No chest found")
            end
            done(ctx)
        end
        done(ctx)
    end

    S.utilDefs = {
        -- WEB (2)
        { key = "youtubeHub", group = "web", label = "YouTube Hub", value = "OPEN  >" },
        { key = "googleHub", group = "web", label = "Google Hub (Browser)", value = "OPEN  >" },
        -- DISPLAY (6)
        { key = "hudInfo", group = "display", label = "Info HUD", kind = "toggle" },
        { key = "cameraFov", group = "display", label = "Camera FOV", value = "70  >" },
        { key = "resetCamera", group = "display", label = "Reset Camera" },
        { key = "hideAccessories", group = "display", label = "Hide Accessories", kind = "toggle" },
        { key = "muteGame", group = "display", label = "Mute Game Sounds", kind = "toggle" },
        { key = "minimalUi", group = "display", label = "Minimal UI", kind = "toggle" },
        -- SHARE & COPY (8)
        { key = "copyLoader", group = "share", label = "Copy Loader" },
        { key = "copyAbout", group = "share", label = "Copy Script Info" },
        { key = "copyServerId", group = "share", label = "Copy Server Job ID" },
        { key = "copyPlayers", group = "share", label = "Copy Player List" },
        { key = "copyCoords", group = "share", label = "Copy Coordinates" },
        { key = "copyStatus", group = "share", label = "Copy Status" },
        { key = "copyQuest", group = "share", label = "Copy Quest Info" },
        { key = "copyWaypoints", group = "share", label = "Copy Waypoints" },
        -- TOOLS & INFO (7)
        { key = "randomPick", group = "tools", label = "Random Picker" },
        { key = "aboutScript", group = "tools", label = "About Script", value = "OPEN  >" },
        { key = "serverInfo", group = "tools", label = "Server Info", value = "OPEN  >" },
        { key = "passwordGen", group = "tools", label = "Password Generator" },
        { key = "textStats", group = "tools", label = "Text Counter" },
        { key = "caseUpper", group = "tools", label = "UPPERCASE Text" },
        { key = "caseLower", group = "tools", label = "lowercase Text" },
        -- CHAR & TP (8)
        { key = "freezeChar", group = "char", label = "Freeze Character (Anchor)", kind = "toggle" },
        { key = "autoClicker", group = "char", label = "Auto Clicker", kind = "toggle" },
        { key = "respawnChar", group = "char", label = "Respawn Character" },
        { key = "teleportSpawn", group = "char", label = "Teleport to Spawn" },
        { key = "teleportQuest", group = "char", label = "Teleport Quest Giver" },
        { key = "teleportFarmSpot", group = "char", label = "Teleport Farm Spot" },
        { key = "teleportBoss", group = "char", label = "Teleport Nearest Boss" },
        { key = "teleportChest", group = "char", label = "Teleport Nearest Chest" },
    }
end)() end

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
                S.status = tr("Farm error: %s", tostring(err))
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
                    S.status = okSpawn and tr("Spawn set (%s)", tostring(res)) or tr("SetSpawnPoint failed")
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
                fruitAlertScan()
                if S.v11 and type(S.v11.tick) == "function" then pcall(S.v11.tick) end
                if S.v12 and type(S.v12.tick) == "function" then pcall(S.v12.tick) end
                S.updateAimFov()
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

    S.startClickTp()

    -- aimbot camera lock + swing
    S.aimConn = RunService.Heartbeat:Connect(function()
        if not S.running then return end
        if type(S.gatherTick) == "function" then pcall(S.gatherTick) end
        local okAura, errAura = pcall(killAuraTick)
        if not okAura then warnThrottled("auraErr", tostring(errAura), 10) end
        if S.autoClicker and not S.invokeBusy then
            local nowAC = clock()
            if nowAC - (S.lastAutoClick or -1e9) >= 0.05 then
                S.lastAutoClick = nowAC
                pcall(clickAttack)
            end
        end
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
        pcall(unstuckTick)
        pcall(autoDodgeTick)
        if S.v11 and type(S.v11.fast) == "function" then pcall(S.v11.fast) end
        if S.v12 and type(S.v12.fast) == "function" then pcall(S.v12.fast) end
    end)

    -- v11: group-1/group-4 targeted farm loops (bosses, events, sea beasts)
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.v11 and type(S.v11.loop) == "function" then S.v11.loop() end
                if S.v12 and type(S.v12.loop) == "function" then S.v12.loop() end
            end)
            if not ok then warnThrottled("v11LoopErr", tostring(err), 15) end
            task.wait(0.2)
        end
    end)

    -- v11: Auto Quest / Auto New World / Auto Third Sea quest progression
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                local questDrive = S.autoQuest or S.autoNewWorld or S.autoThirdSea
                if questDrive and not S.autoFarm and not S.killTargetName and not S.autoBoss and not S.autoScanKill then
                    farmStep()
                else
                    task.wait(0.2)
                end
            end)
            if not ok then
                S.fighting = false
                S.status = tr("Quest error: %s", tostring(err))
                warnThrottled("v11QuestErr", tostring(err), 15)
                task.wait(0.5)
            end
        end
    end)

    -- boss farm (independent of quest, yields to Kill Player and Auto Farm)
    task.spawn(function()
        while S.running do
            local ok, err = pcall(function()
                if S.autoBoss and not S.autoFarm and not S.killTargetName then
                    local list = scanBosses()
                    local pick = list[1]
                    if pick then
                        local bname = pick.model.Name
                        S.status = tr("Boss: %s", bname)
                        local killed = fightEnemy(pick.model, function()
                            return S.running and S.autoBoss and not S.autoFarm and not S.killTargetName
                        end)
                        if killed then
                            local waitSec = tonumber(S.bossRespawnSec) or 120
                            S.bossRespawn[bname] = clock() + waitSec
                        end
                    else
                        if S.bossTimer then
                            local soonName, soonAt = nil, math.huge
                            local now = clock()
                            for name, at in pairs(S.bossRespawn) do
                                if at > now - 5 and at < soonAt then soonName, soonAt = name, at end
                            end
                            if soonName then
                                local remain = math.max(0, math.ceil(soonAt - now))
                                S.status = tr("Boss timer: %s in %ds", soonName, remain)
                                task.wait(remain > 0 and 0.5 or 0.2)
                            else
                                S.status = tr("Boss: none found")
                                task.wait(1)
                            end
                        else
                            S.status = tr("Boss: none found")
                            task.wait(1)
                        end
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
                        S.status = tr("Scan & kill: %s", pick.Name)
                        fightEnemy(pick, function() return S.running and S.autoScanKill and not S.autoFarm end)
                    else
                        S.status = tr("Scan: no living enemies in 350 studs")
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

local PREVIEW_URL = "https://raw.githubusercontent.com/hiliuq/ryan-mods-bloxfruits/main/preview.png?v=12"
local previewAsset = ""
pcall(function()
    if type(getcustomasset) ~= "function" then return end
    local path = "ryan_mods_preview_v12.png"
    local have = false
    if type(isfile) == "function" then
        local okF, exists = pcall(isfile, path)
        have = okF and exists == true
    end
    if not have and type(writefile) == "function" then
        local urls = {
            PREVIEW_URL,
            "https://cdn.jsdelivr.net/gh/hiliuq/ryan-mods-bloxfruits@main/preview.png?v=12",
        }
        for _, url in ipairs(urls) do
            local okH, body = pcall(function() return game:HttpGet(url) end)
            if okH and type(body) == "string" and #body > 0 and string.sub(body, 1, 4) == "\137PNG" then
                local okW, wrote = pcall(writefile, path, body)
                if okW and wrote ~= false then
                    have = true
                    break
                end
            end
        end
    end
    if not have then return end
    local okA, asset = pcall(getcustomasset, path)
    if okA and type(asset) == "string" and #asset > 0 then
        previewAsset = asset
    end
end)

S.collectSelectablePlayers = function()
    local out = {}
    local root = getRoot()
    local myPos = root and root.Position or Vector3.new(0, 0, 0)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and validPos(hrp.Position) then
                out[#out + 1] = {
                    player = plr, name = plr.Name,
                    hp = hum.Health, maxHp = hum.MaxHealth or 100,
                    dist = (hrp.Position - myPos).Magnitude,
                }
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

S.capabilities = function()
    local caps = {}
    local function has(name, checker)
        local ok, res = pcall(checker)
        caps[#caps + 1] = { name = name, ok = ok and res == true }
    end
    has("writefile", function() return type(writefile) == "function" end)
    has("readfile", function() return type(readfile) == "function" end)
    has("isfile", function() return type(isfile) == "function" end)
    has("getcustomasset", function() return type(getcustomasset) == "function" end)
    has("gethui", function() return type(gethui) == "function" end)
    has("keypress", function() return type(keypress) == "function" end)
    has("hookmetamethod", function() return type(hookmetamethod) == "function" end)
    has("firesignal", function() return type(firesignal) == "function" end)
    has("setclipboard", function() return type(setclipboard) == "function" end)
    has("cloneref", function() return type(cloneref) == "function" end)
    has("HttpGet", function() return type(game.HttpGet) == "function" end)
    has("HttpService", function() return type(game:GetService("HttpService")) ~= nil end)
    return caps
end

S.diagLines = function()
    local caps = S.capabilities()
    local lines = {}
    for _, row in ipairs(caps) do
        lines[#lines + 1] = { text = string.format("%-16s  %s", row.name, row.ok and tr("OK") or tr("NO")), good = row.ok }
    end
    lines[#lines + 1] = { text = string.format("%-16s  %s", "Runtime", tostring(env and env.RyanBF ~= nil)), good = true }
    return lines
end

S.profileFields = {}
do
    local chunks = {
        {
            "factionMode", "autoFarm", "remoteM1", "autoChest", "autoFruit", "autoScanKill", "autoBoss", "autoCollect",
            "autoUnstuck", "unstuckDelay", "smartQuest", "multiTarget", "multiTargetRadius", "bossTimer", "bossRespawnSec",
            "remoteQuest", "superAttack", "fastAttack", "killAura", "aimbotNpc", "aimbotPlayer", "povAim", "autoCombo",
            "autoSkillPve", "autoKen", "antiStun", "antiFling", "noCooldown", "autoDash", "lowHpEscape", "antiKnockback",
            "bountyHunter", "autoDodge", "aimPredictOn", "aimPredict", "aimFovOn", "aimFovSize", "aimSmooth", "aimMaxAngle",
            "comboPreset", "comboDelay", "customCombo", "targetIgnoreTeam", "targetIgnoreSafe", "targetPriority",
        },
        {
            "hitboxExpand", "hitboxSize", "espFruit", "espPlayer", "espNpc", "espChest", "espTracer", "fruitAlert",
            "instantTp", "clickTp", "autoStats", "statIndex", "walkSpeedOn", "speed", "speedIndex", "fly", "highJump",
            "jumpPower", "invisible", "autoHaki", "autoSpawn", "autoEquipMelee", "fullbright", "noFog", "lowGraphics",
            "lowFx", "infJump", "noClip", "hidePlayers", "timeStop", "stealth", "antiAfk", "antiKick", "autoRejoinDeath",
            "lang",
        },
        {
            "ultraKillAura", "ultraFastAttack", "hitboxSuper", "hitboxSuperSize", "gatherMobs", "gatherRadius",
            "gatherSpeed", "gatherHeight", "autoCombat", "hudInfo", "hideAccessories", "muteGame", "freezeChar", "autoClicker",
            "minimalUi", "cameraFov",
        },
    }
    for _, chunk in ipairs(chunks) do
        for _, name in ipairs(chunk) do S.profileFields[#S.profileFields + 1] = name end
    end
end

-- ---------------------------------------------------------------------------
-- v11: 150-feature engine (farming, weapons, race, fruits, PvP, movement,
-- ESP, items, server/security). Wrapped in a closure so the main chunk stays
-- under Lua's 200-local limit. All actions are client-side best effort.
-- ---------------------------------------------------------------------------
do (function()
    local V11 = {}
    S.v11 = V11

    local function matchAny(name, patterns)
        local low = string.lower(tostring(name or ""))
        for _, p in ipairs(patterns or {}) do
            if string.find(low, string.lower(tostring(p)), 1, true) then return true end
        end
        return false
    end

    local function rootPartOf(inst)
        if not inst then return nil end
        if inst:IsA("BasePart") then return inst end
        local hrp = inst:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then return hrp end
        local okP, pp = pcall(function() return inst.PrimaryPart end)
        if okP and pp then
            local okB, isB = pcall(function() return pp:IsA("BasePart") end)
            if okB and isB then return pp end
        end
        local ok, part = pcall(function() return inst:FindFirstChildWhichIsA("BasePart") end)
        if ok and part then return part end
        local okC, kids = pcall(function() return inst:GetChildren() end)
        if okC and kids then
            for _, c in ipairs(kids) do
                if c:IsA("BasePart") then return c end
            end
        end
        return nil
    end

    local function scanObjects(patterns, limit, humanoidOnly)
        local out, seen = {}, {}
        local root = getRoot()
        local myPos = root and root.Position or Vector3.new(0, 0, 0)
        local cap = limit or 40
        local function consider(inst, hitPart)
            if #out >= cap or not inst or not hitPart or not hitPart.Parent then return end
            local key = instKey(inst)
            if seen[key] then return end
            local okP, pos = pcall(function() return hitPart.Position end)
            if not okP or not validPos(pos) then return end
            local hum = nil
            if inst:IsA("Model") then
                local okH, h = pcall(function() return inst:FindFirstChildOfClass("Humanoid") end)
                if okH then hum = h end
            end
            if humanoidOnly and not hum then return end
            if hum and hum.Health <= 0 then return end
            seen[key] = true
            out[#out + 1] = { obj = inst, part = hitPart, hum = hum, pos = pos, dist = (pos - myPos).Magnitude, name = tostring(inst.Name) }
        end
        local function inspect(inst)
            if not inst then return end
            if inst:IsA("Model") then
                if matchAny(inst.Name, patterns) then
                    consider(inst, rootPartOf(inst))
                else
                    local okC, kids = pcall(function() return inst:GetChildren() end)
                    if okC and kids then
                        for i, c in ipairs(kids) do
                            if i > 24 then break end
                            if c:IsA("BasePart") and matchAny(c.Name, patterns) then consider(inst, c) end
                        end
                    end
                end
            elseif inst:IsA("BasePart") and matchAny(inst.Name, patterns) then
                consider(inst, inst)
            end
        end
        local okW, wsKids = pcall(function() return Workspace:GetChildren() end)
        if okW and wsKids then
            for _, inst in ipairs(wsKids) do inspect(inst) end
        end
        for _, folderName in ipairs({ "Enemies", "Bosses", "SeaBeasts", "Fruits", "ChestModels" }) do
            local folder = Workspace:FindFirstChild(folderName)
            if folder then
                local okF, kids = pcall(function() return folder:GetChildren() end)
                if okF and kids then
                    for _, inst in ipairs(kids) do inspect(inst) end
                end
            end
        end
        table.sort(out, function(a, b) return a.dist < b.dist end)
        return out
    end

    local function hasTool(patterns)
        local char = getChar()
        local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
        local function scan(container)
            if not container then return nil end
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and matchAny(tool.Name, patterns) then return tool end
            end
            return nil
        end
        return scan(char) or scan(bag)
    end

    local function equipAny(patterns)
        local tool = hasTool(patterns)
        if not tool then return nil end
        local char = getChar()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local parent = tool.Parent
        if parent == char then return tool end
        if hum and tool.Parent then pcall(function() hum:EquipTool(tool) end) end
        return tool
    end

    local FRUIT_NAMES = {
        "rocket","spin","chop","spring","bomb","smoke","spike","flame","falcon","ice","sand","dark",
        "diamond","light","rubber","barrier","ghost","magma","quake","buddha","love","spider","sound",
        "phoenix","portal","rumble","pain","blizzard","gravity","mammoth","t-rex","trex","dough","shadow",
        "control","spirit","dragon","leopard","kitsune","venom","gas","eat","food","dough",
    }
    local function findFruitTool()
        local char = getChar()
        local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
        local function scan(container)
            if not container then return nil end
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local low = string.lower(tool.Name)
                    local isFruit = string.find(low, "fruit", 1, true) ~= nil or matchAny(low, FRUIT_NAMES)
                    if isFruit then
                        local okT, tip = pcall(function() return tostring(tool.ToolTip or "") end)
                        if okT and (string.find(string.lower(tip), "fruit", 1, true) or string.find(string.lower(tip), "blox fruit", 1, true)) then isFruit = true end
                        if isFruit and not string.find(low, "saver", 1, true) then return tool end
                    end
                end
            end
            return nil
        end
        return scan(char) or scan(bag)
    end

    local function firePrompt(prompt)
        if not prompt then return false end
        local ok = pcall(function()
            if type(fireproximityprompt) == "function" then fireproximityprompt(prompt); return true end
            return false
        end)
        if ok and ok ~= false then return true end
        pcall(function() prompt:InputHoldBegin() end)
        pcall(function() prompt:InputHoldEnd() end)
        return true
    end

    local function interactNpc(names, posKeys)
        local row = scanObjects(names, 12, false)[1]
        local root = getRoot()
        if row and root then
            local part = row.part
            local okD, prompts = pcall(function() return row.obj:GetDescendants() end)
            if okD and prompts then
                for _, d in ipairs(prompts) do
                    if d:IsA("ProximityPrompt") then firePrompt(d) end
                end
            end
            if (row.pos - root.Position).Magnitude > 18 then
                tweenTo(row.pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
            end
            return row
        end
        local p = Pos
        if p and posKeys then
            for _, k in ipairs(posKeys) do
                local pos = p[k]
                if pos and validPos(pos) and root then
                    if (pos - root.Position).Magnitude > 20 then
                        tweenTo(pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
                    end
                    return { obj = nil, part = nil, pos = pos, name = tostring(k) }
                end
            end
        end
        return nil
    end

    local function notifyWebhook(text)
        if not S.webhookOn or type(S.webhookUrl) ~= "string" or #S.webhookUrl < 8 then return end
        local body = jsonEncode({ username = "RYAN MODS", content = "[Blox Fruits] " .. tostring(text) }) or tostring(text)
        local ok = false
        local fn = rawget(getfenv and getfenv() or _G, "request") or _G.request or _G.http_request
        if type(fn) == "function" then
            ok = pcall(fn, {
                Url = S.webhookUrl, Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = body,
            })
        end
        if not ok then
            local syn = _G.syn
            if syn and type(syn.request) == "function" then
                ok = pcall(syn.request, {
                    Url = S.webhookUrl, Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = body,
                })
            end
        end
        if not ok then pcall(function() game:HttpGet(S.webhookUrl .. "?content=" .. (S.urlEncode and S.urlEncode(body) or "")) end) end
    end
    S.v11SendWebhook = notifyWebhook

    -- Optional notification hook used by existing Fruit Alert.
    if type(S.notify) ~= "function" then S.notify = function(msg) pcall(notifyWebhook, msg) end end

    -- Fight/collect target definitions for farming features.
    local FIGHT = {
        farmAllBosses = { label = "All Bosses", allBosses = true },
        farmElite = { label = "Elite Hunters", patterns = { "elite", "hunter", "bounty" } },
        farmCakePrince = { label = "Cake Prince / Dough King", patterns = { "cake prince", "dough king", "cake" }, spawnRemote = "CakePrince", pos = { "cakeLand2", "cakeLand1" } },
        farmRipIndra = { label = "Rip_Indra", patterns = { "rip indra", "rip_indra", "indra" }, spawnRemote = "Indra", pos = { "hotSide", "coldSide" } },
        farmDarkbeard = { label = "Darkbeard", patterns = { "darkbeard", "dark beard" }, pos = { "magma", "prison" } },
        farmSoulReaper = { label = "Soul Reaper", patterns = { "soul reaper", "reaper" }, pos = { "hauntedCastle1", "graveyard" } },
        farmTyrant = { label = "Tyrant / Raid Boss", patterns = { "tyrant", "titan", "raid boss", "ancient one", "awakened" }, pos = { "tiki1", "hydra1" } },
        farmBone = { label = "Bone (Haunted Castle)", patterns = { "skeleton", "bone", "posessed", "mummy" }, pos = { "hauntedCastle2", "hauntedCastle1" } },
        farmEctoplasm = { label = "Ectoplasm", patterns = { "ghost", "ectoplasm", "soul", "reaper" }, pos = { "graveyard", "hauntedShip1" } },
        farmCocoa = { label = "Cocoa / Conjured Cocoa", patterns = { "cocoa", "candy cane", "conjured", "chocolate" }, pos = { "chocolate1", "cakeLand1" } },
        farmCandy = { label = "Candy / Holiday", patterns = { "candy", "gingerbread", "holiday", "snowman" }, pos = { "winterCastle", "iceCream" } },
        farmSeaBeast = { label = "Sea Beasts", patterns = { "sea beast", "seabeast", "terror shark", "leviathan", "shark" } },
        farmLeviathan = { label = "Leviathan", patterns = { "leviathan", "frozen" }, pos = { "northPole", "winterCastle" } },
        farmTerrorShark = { label = "Terror Shark", patterns = { "terror shark", "terrorshark", "shark" } },
        farmShark = { label = "Piranha / Shark", patterns = { "piranha", "shark", "fish" } },
        farmGhostShip = { label = "Ghost Ship / Pirate Raid", patterns = { "ghost ship", "pirate raid", "ship", "ghost" }, pos = { "hauntedShip1", "port" } },
    }
    V11.FIGHT = FIGHT

    -- NPC / tool / quest-chain routines (groups 2, 3, 1 quest chains).
    local INFO = {
        autoBartilo = { tools = { "Sword" }, npcs = { "Bartilo", "Musketeer" }, pos = { "roseKingdom", "jungle" }, remote = { "Bartilo" } },
        autoColosseum = { tools = { "Saber" }, npcs = { "Colosseum", "Gladiator", "Bartilo" }, pos = { "colosseum" }, remote = { "Colosseum" } },
        autoSaber = { tools = { "Saber" }, npcs = { "Saber Expert", "Musketeer", "Bartilo" }, pos = { "jungle", "colosseum" }, remote = { "SaberExpert" } },
        autoPole = { tools = { "Pole" }, npcs = { "Pole", "Thunder God" }, pos = { "sky1", "sky3" }, remote = { "Pole" } },
        autoSaw = { tools = { "Saw", "Shark Saw" }, npcs = { "The Saw", "Thief" }, pos = { "jungle", "desert" }, remote = { "Saw" } },
        autoWarden = { tools = { "Warden" }, npcs = { "Warden", "Prison Guard" }, pos = { "prison" }, remote = { "Warden" } },
        autoSwanGlasses = { tools = { "Swan Glasses" }, npcs = { "Don Swan", "Swan" }, pos = { "mansion" }, remote = { "DonSwan" } },
        styleSuperhuman = { tools = { "Superhuman" }, npcs = { "Martial Arts Master", "Black Leg" }, pos = { "sea1First", "pirateVillage" }, remote = { "BlackLeg" }, train = true },
        styleDeathStep = { tools = { "Death Step" }, npcs = { "Black Leg", "Death Step" }, pos = { "iceCream", "pirateVillage" }, remote = { "DeathStep" }, train = true },
        styleSharkman = { tools = { "Sharkman Karate" }, npcs = { "Sharkman", "Martial Arts Master" }, pos = { "underwater" }, remote = { "SharkmanKarate" }, train = true },
        styleElectricClaw = { tools = { "Electric Claw" }, npcs = { "Electric Claw", "Martial Arts Master" }, pos = { "sky1", "sky3" }, remote = { "ElectricClaw" }, train = true },
        styleDragonTalon = { tools = { "Dragon Talon" }, npcs = { "Dragon Talon", "Sage" }, pos = { "hydra1", "hydra2" }, remote = { "DragonTalon" }, train = true },
        styleGodhuman = { tools = { "Godhuman" }, npcs = { "Godhuman", "Ancient Monk" }, pos = { "turtleCenter", "hauntedCastle1" }, remote = { "Godhuman" }, train = true },
        styleSanguine = { tools = { "Sanguine Art" }, npcs = { "Sanguine", "Vampire" }, pos = { "hauntedCastle1", "graveyard" }, remote = { "SanguineArt" }, train = true },
        weaponCDK = { tools = { "Cursed Dual Katana", "CDK" }, npcs = { "Cursed Dual Katana", "Katana" }, pos = { "hauntedCastle1" }, remote = { "CDK" } },
        weaponTTK = { tools = { "True Triple Katana", "TTK" }, npcs = { "True Triple Katana", "Swordsmith" }, pos = { "wano", "hydra1" }, remote = { "TTK" } },
        weaponHallow = { tools = { "Hallow Scythe" }, npcs = { "Hallow", "Reaper" }, pos = { "hauntedCastle1", "graveyard" }, remote = { "Hallow" } },
        weaponTushita = { tools = { "Tushita" }, npcs = { "Tushita", "Sword Dealer" }, pos = { "hydra1", "sky1" }, remote = { "Tushita" } },
        weaponYama = { tools = { "Yama" }, npcs = { "Yama", "Sword Dealer" }, pos = { "hydra1", "wano" }, remote = { "Yama" } },
        weaponRengoku = { tools = { "Rengoku" }, npcs = { "Rengoku", "Sword Dealer" }, pos = { "wano", "hydra1" }, remote = { "Rengoku" } },
        weaponBuddy = { tools = { "Buddy Sword" }, npcs = { "Buddy", "Sword Dealer" }, pos = { "jungle", "desert" }, remote = { "BuddySword" } },
        weaponCanvander = { tools = { "Canvander" }, npcs = { "Canvander", "Sword Dealer" }, pos = { "port", "tiki1" }, remote = { "Canvander" } },
        weaponSpikey = { tools = { "Spikey Trident" }, npcs = { "Spikey", "Sword Dealer" }, pos = { "underwater", "magma" }, remote = { "SpikeyTrident" } },
        weaponDarkDagger = { tools = { "Dark Dagger" }, npcs = { "Dark Dagger", "Sword Dealer" }, pos = { "graveyard", "hauntedCastle1" }, remote = { "DarkDagger" } },
        weaponSoulGuitar = { tools = { "Soul Guitar" }, npcs = { "Soul Guitar", "Skeleton" }, pos = { "graveyard", "hauntedCastle1" }, remote = { "SoulGuitar" } },
        weaponKabucha = { tools = { "Kabucha" }, npcs = { "Kabucha", "Gun Dealer" }, pos = { "sky1", "desert" }, remote = { "Kabucha" } },
        weaponAcidum = { tools = { "Acidum Rifle" }, npcs = { "Acidum", "Gun Dealer" }, pos = { "factory", "prison" }, remote = { "Acidum" } },
        weaponSerpent = { tools = { "Serpent Bow" }, npcs = { "Serpent", "Bow" }, pos = { "greatTree", "hydra1" }, remote = { "SerpentBow" } },
        buyLegendarySwords = { npcs = { "Legendary Sword Dealer", "Sword Dealer" }, pos = { "sea1First", "desert", "port" }, remote = { "LegendarySwordDealer" } },
        upgradeWeapons = { npcs = { "Blacksmith", "Weapon Dealer" }, pos = { "pirateVillage", "sea1First" }, remote = { "Blacksmith", "UpgradeWeapon" } },
        enchantWeapons = { npcs = { "Dragon Talon Sage", "Sage" }, pos = { "hydra1" }, remote = { "Enchant", "DragonTalonSage" } },
        raceV2 = { npcs = { "Arowe", "Ancient Monk", "Tortoise", "Alchemist" }, pos = { "jungle", "sky1" }, remote = { "RaceV2" } },
        raceV3 = { npcs = { "Tortoise", "Ancient Monk" }, pos = { "turtleCenter", "turtleEntrance" }, remote = { "RaceV3" } },
        templeTime = { npcs = { "Temple of Time", "Time" }, pos = { "sky4", "sky5" }, remote = { "TempleOfTime" } },
        raceV4Trial = { npcs = { "Ancient Monk", "Trial" }, pos = { "turtleCenter" }, remote = { "RaceV4" } },
        trainRaceV4 = { npcs = { "Ancient Monk" }, pos = { "turtleCenter" }, remote = { "RaceV4", "Train" } },
        buyGears = { npcs = { "Ancient Monk", "Gear" }, pos = { "turtleCenter" }, remote = { "BuyGear" } },
        rerollRace = { npcs = { "Alchemist", "Reroll" }, pos = { "sky1", "turtleCenter" }, remote = { "RerollRace" } },
        cyborgPuzzle = { npcs = { "Cyborg", "Doctor" }, pos = { "factory" }, remote = { "Cyborg" } },
        ghoulRace = { npcs = { "Ghoul", "Ancient Monk" }, pos = { "graveyard", "hauntedCastle1" }, remote = { "Ghoul" } },
        buyMicrochip = { npcs = { "Advanced Weapon Dealer", "Weapon Dealer", "Tortoise" }, pos = { "turtleCenter", "sea1First" }, remote = { "BuyMicrochip", "Microchip" } },
        startRaid = { npcs = { "Raid", "Tortoise", "Advanced Weapon Dealer" }, pos = { "turtleCenter", "sea1First" }, remote = { "Raids", "Start" } },
        lawRaid = { npcs = { "Law", "Tortoise" }, pos = { "turtleCenter" }, remote = { "Raids", "Law" } },
        doughRaid = { npcs = { "Raid", "Tortoise" }, pos = { "turtleCenter" }, remote = { "Raids", "Dough" } },
        craftAura = { npcs = { "Aura Crafting", "Master of Auras", "Witch" }, pos = { "sea1First", "jungle" }, remote = { "AuraCraft", "CraftAura" } },
        buyHakiColors = { npcs = { "Master of Auras", "Aura" }, pos = { "sea1First", "jungle" }, remote = { "BuyHakiColor", "HakiColor" } },
        activeHakiButtons = { npcs = { "Master of Auras", "Shrine" }, pos = { "sea1First" }, remote = { "SummonHaki", "ActiveHaki" } },
        prayGravestone = { npcs = { "Gravestone", "Grave", "Tombstone" }, pos = { "hauntedCastle1", "graveyard" }, remote = { "Pray", "TryLuck" } },
        rollBones = { npcs = { "Gravestone", "Bone", "Grave" }, pos = { "hauntedCastle1", "graveyard" }, remote = { "RollBones", "Bones" } },
    }
    V11.INFO = INFO

    local REMOTE_CODES = {
        "KITT_RESET","Sub2Unlock","Sub2Unlock2","Sub2Unlock3","Sub2Unlock4","THEGREATACE","2024UPD6",
        "FountainCity","NoobSword","FruitNotifier","BloxFruits","Axiore","TantaiGaming","STRAWHAT",
        "DEATHSTEP","MagicTicket","BANANA","CODE",
    }

    local cooldowns = {}
    local function canRun(key, gap)
        local now = clock()
        if now - (cooldowns[key] or -1e9) < (gap or 1) then return false end
        cooldowns[key] = now
        return true
    end

    local function doInfo(key, info)
        if hasTool(info.tools or {}) then
            local tool = equipAny(info.tools or {})
            if info.train and tool then
                local list = scanLivingEnemies(nil)
                if list[1] and list[1].dist <= 70 then
                    if canRun("v11train_" .. key, 0.14) then
                        pcall(function() tool:Activate() end)
                        clickAttack()
                        if S.remoteM1 and ensureNet() then remoteSwing(list[1].model, true) end
                    end
                elseif canRun(key, 2) then
                    S.status = tr("V11: training %s", tool.Name)
                end
            elseif canRun(key, 3) then
                S.status = tr("V11: owned %s", tostring((info.tools or {})[1] or key))
            end
            return true
        end
        if not canRun(key, 1.6) then return false end
        local row = interactNpc(info.npcs or {}, info.pos)
        local remotes = info.remote or {}
        local okAny, res = false, nil
        for _, r in ipairs(remotes) do
            local args = info.args or {}
            if #args == 0 then args = { info.tools and info.tools[1] or r } end
            local ok, out = quietInvoke(r, table.unpack(args, 1, #args))
            if ok then okAny = true; res = out end
            break
        end
        S.status = tr("V11: %s -> %s", tostring(key), row and row.name or (okAny and tostring(res) or "searching"))
        return false
    end

    -- Server hopping helpers (low pop / random / job id).
    local function hopByFilter(mode, jobId)
        local placeId = game.PlaceId
        local function finish()
            if jobId and #tostring(jobId) > 3 then
                S.status = tr("Joining Job ID: %s", tostring(jobId))
                game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, tostring(jobId), LocalPlayer)
                return true
            end
            local ok, err = pcall(function()
                local url = "https://games.roblox.com/v1/games/" .. tostring(placeId)
                    .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
                local raw = game:HttpGet(url)
                local http = game:GetService("HttpService")
                local data = http:JSONDecode(raw)
                local currentJob = game.JobId
                local pick, best = nil, nil
                local list = (data and data.data) or {}
                if mode == "random" and #list > 0 then
                    local idx = math.random(1, #list)
                    local srv = list[idx]
                    if srv and srv.id and srv.id ~= currentJob then pick = srv.id; best = tonumber(srv.playing) or 0 end
                else
                    for _, srv in ipairs(list) do
                        local playing = tonumber(srv.playing)
                        if srv.id and srv.id ~= currentJob and playing then
                            if best == nil or playing < best then pick, best = srv.id, playing end
                        end
                    end
                end
                if not pick then S.status = tr("Server hop: no server found"); return end
                S.status = tr("Server hop: %d players...", best or 0)
                game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, pick, LocalPlayer)
            end)
            if not ok then S.status = tr("Server hop failed: %s", tostring(err)) end
            return ok
        end
        S.status = tr("Server hop: searching...")
        local spawned = false
        pcall(function()
            if type(task) == "function" then task.spawn(finish)
            elseif _G.task and _G.task.spawn then _G.task.spawn(finish)
            else finish() end
            spawned = true
        end)
        if not spawned then finish() end
        return true
    end
    S.v11Hop = hopByFilter

    -- Action rows (one-shot operations).
    S.runV11 = function(key, ctx)
        local root = getRoot()
        local function done()
            if ctx and type(ctx.refresh) == "function" then pcall(ctx.refresh) end
            if type(S.refreshGui) == "function" then pcall(S.refreshGui) end
        end
        if key == "teleSea" then
            local nextSea = ((tonumber(S.teleSeaTarget) or 1) % 3) + 1
            S.teleSeaTarget = nextSea
            local places = { [1] = 2753915549, [2] = 4442272183, [3] = 7449423635 }
            local targetPlace = places[nextSea]
            if detectSea() == nextSea then
                S.status = tr("V11: already in Sea %d", nextSea)
            else
                S.status = tr("V11: teleporting to Sea %d", nextSea)
                pcall(function()
                    game:GetService("TeleportService"):Teleport(targetPlace, LocalPlayer)
                end)
            end
            done()
        elseif key == "tpKitsune" then
            local row = scanObjects({ "kitsune" }, 6, false)[1]
            if row and root then
                placeRoot(root, row.pos + Vector3.new(0, 4, 0))
                S.status = tr("Teleport -> %s", "Kitsune Island")
            else
                S.status = tr("Teleport: no Kitsune found")
            end
            done()
        elseif key == "openFruitShop" then
            local row = interactNpc({ "Blox Fruit Dealer", "Cousin", "Fruit Dealer" }, { "sea1First", "jungle" })
            S.status = tr("V11: Fruit Shop (%s)", row and tostring(row.name) or "open")
            done()
        elseif key == "openInventory" then
            pcall(function()
                if type(keypress) == "function" then keypress(Enum.KeyCode.Backpack) end
            end)
            local row = interactNpc({ "Title Specialist", "Title" }, { "sea1First", "pirateVillage" })
            S.status = tr("V11: Inventory (%s)", row and tostring(row.name) or "open")
            done()
        elseif key == "jobJoin" then
            if ctx and type(ctx.prompt) == "function" then
                ctx.prompt(tr("Job ID Joiner"), tostring(game.JobId or ""), function(text)
                    local jobId = tostring(text or ""):match("^%s*(.-)%s*$")
                    if jobId ~= "" then hopByFilter("job", jobId) end
                end)
            end
            done()
        elseif key == "hopLowPlayer" then
            hopByFilter("low")
            done()
        elseif key == "webhookSet" then
            if ctx and type(ctx.prompt) == "function" then
                ctx.prompt(tr("Webhook URL"), tostring(S.webhookUrl or ""), function(text)
                    local url = tostring(text or ""):match("^%s*(.-)%s*$")
                    S.webhookUrl = url
                    if url ~= "" then S.webhookOn = true end
                    S.status = tr("V11: webhook saved")
                    if S.saveRuntime then pcall(S.saveRuntime) end
                    done()
                end)
            end
            done()
        end
    end

    -- Fast per-frame movement/visual handlers.
    V11.fast = function()
        if not S.running then return end
        local root, hum = getRoot()
        if root and hum then
            if S.infGeppo and not S.fly and not S.quiet then
                local now = clock()
                if now - (V11.lastGeppo or -1e9) > 0.12 then
                    V11.lastGeppo = now
                    local p = root.Position
                    placeRoot(root, p + Vector3.new(0, 1.4, 0))
                    pcall(function() root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 48, root.AssemblyLinearVelocity.Z) end)
                end
            end
            if S.walkWater and not S.fly and not S.quiet then
                local okR, hit = pcall(function()
                    local params = RaycastParams.new()
                    params.FilterDescendantsInstances = { getChar() }
                    return Workspace:Raycast(root.Position + Vector3.new(0, 12, 0), Vector3.new(0, -120, 0), params)
                end)
                if okR and hit then
                    local isWater = false
                    pcall(function()
                        if hit.Material == Enum.Material.Water then isWater = true end
                        local inst = hit.Instance
                        if inst and matchAny(inst.Name, { "water", "sea", "ocean" }) then isWater = true end
                    end)
                    if isWater and hit.Position and validPos(hit.Position) then
                        placeRoot(root, Vector3.new(root.Position.X, hit.Position.Y + 4, root.Position.Z))
                    end
                end
            end
            if S.boatSpeed or S.autoSail then
                local okSeat, seat = pcall(function()
                    local ws = Workspace:GetDescendants()
                    for i, d in ipairs(ws) do
                        if i > 1200 then break end
                        if d:IsA("VehicleSeat") then return d end
                    end
                    return nil
                end)
                if okSeat and seat then
                    pcall(function() seat:Sit(hum) end)
                    pcall(function()
                        local v = seat.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
                        local dir = S.autoSail and (seat.CFrame and seat.CFrame.LookVector or Vector3.new(1, 0, 0)) or Vector3.new(0, 0, 0)
                        local speed = S.boatSpeed and 140 or 90
                        seat.AssemblyLinearVelocity = Vector3.new(dir.X * speed, v.Y, dir.Z * speed)
                    end)
                end
            end
        end
        if S.lookMoon then
            local cam = Workspace.CurrentCamera
            if cam and cam.CFrame then
                pcall(function()
                    local p = cam.CFrame.Position
                    local target = p + Vector3.new(0, 1000, 0)
                    cam.CFrame = CFrame.lookAt(p, target)
                end)
            end
        end
        -- white screen
        if S.whiteScreen then
            if not V11.whiteGui or not V11.whiteGui.Parent then
                local okHidden, hidden = pcall(function() return gethui and gethui() end)
                local parent = (okHidden and hidden) or LocalPlayer:WaitForChild("PlayerGui")
                local gui = Instance.new("ScreenGui")
                gui.Name = "RyanBF_White"
                gui.DisplayOrder = 9996
                gui.IgnoreGuiInset = true
                gui.Parent = parent
                local frame = Instance.new("Frame")
                frame.Size = UDim2.new(1, 0, 1, 0)
                frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                frame.BorderSizePixel = 0
                frame.Parent = gui
                V11.whiteGui = gui
            end
        elseif V11.whiteGui then
            pcall(function() V11.whiteGui:Destroy() end)
            V11.whiteGui = nil
        end
    end

    -- Slow tick: non-fight automation (runs in the secondary action loop).
    V11.tick = function()
        if not S.running then return end
        local root = getRoot()

        -- Quest chains & NPC/tool routines (groups 1-3, 8)
        for key, info in pairs(INFO) do
            if S[key] then pcall(doInfo, key, info) end
        end

        -- Auto Mastery: equip matching category and swing at nearby enemies.
        if S.autoMastery then
            local mode = tostring(S.masteryMode or "Sword")
            local found = nil
            if mode == "Fruit" then found = findFruitTool()
            elseif mode == "Gun" then found = hasTool({ "gun", "pistol", "rifle", "shotgun", "bow", "cannon", "sling" })
            else found = hasTool({ "sword", "katana", "blade", "saber", "trident", "scythe", "dagger", "cursed", "hallow", "tushita", "yama", "rengoku", "buddy", "canvander", "spikey", "serpent", "soul" }) end
            if found then
                local char = getChar()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and found.Parent ~= char then pcall(function() hum:EquipTool(found) end) end
                local list = scanLivingEnemies(nil)
                if list[1] and list[1].dist <= 90 and canRun("v11mastery", 0.12) then
                    pcall(function() found:Activate() end)
                    clickAttack()
                    if S.remoteM1 and ensureNet() then remoteSwing(list[1].model, true) end
                    S.status = tr("V11: mastery %s", mode)
                end
            elseif canRun("v11masteryNone", 3) then
                S.status = tr("V11: no %s weapon for mastery", mode)
            end
        end

        -- Combat helpers
        if S.autoQuest or S.autoNewWorld or S.autoThirdSea then
            local targetSea = S.autoThirdSea and 3 or (S.autoNewWorld and 2 or nil)
            if targetSea and detectSea() < targetSea and canRun("v11seaProg", 4) then
                local lv = readLevel() or 1
                local need = targetSea == 2 and 700 or 1500
                if lv >= need then
                    local places = { [2] = 4442272183, [3] = 7449423635 }
                    S.status = tr("V11: sailing to Sea %d", targetSea)
                    pcall(function() game:GetService("TeleportService"):Teleport(places[targetSea], LocalPlayer) end)
                end
            end
        end

        if S.aimbotSkill or S.aimbotGun or S.silentAim then
            local list = scanLivingEnemies(nil)
            local target = list[1]
            if not target and (S.aimbotPlayer or S.silentAim) then
                local myPos = root and root.Position or Vector3.new(0, 0, 0)
                local bestD = 250
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local h = plr.Character:FindFirstChild("HumanoidRootPart")
                        local hm = plr.Character:FindFirstChildOfClass("Humanoid")
                        if h and hm and hm.Health > 0 then
                            local d = (h.Position - myPos).Magnitude
                            if d < bestD then bestD = d; target = { model = plr.Character, pos = h.Position, dist = d } end
                        end
                    end
                end
            end
            if target then
                local cam = Workspace.CurrentCamera
                if (S.aimbotSkill or S.aimbotGun) and cam and cam.CFrame then
                    pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target.pos + Vector3.new(0, 1, 0)) end)
                end
                if S.aimbotGun and canRun("v11gun", 0.1) then
                    local gun = equipAny({ "gun", "pistol", "rifle", "shotgun", "bow", "cannon" })
                    if gun then pcall(function() gun:Activate() end) end
                    clickAttack()
                elseif S.aimbotSkill and canRun("v11skill", 0.15) then
                    local char = getChar()
                    local held = char and char:FindFirstChildOfClass("Tool")
                    if held then pcall(function() held:Activate() end) end
                    S.comboIndex = ((tonumber(S.comboIndex) or 0) % 4) + 1
                    local keyName = comboKeys[S.comboIndex]
                    if keyName and type(keypress) == "function" then
                        local kc = Enum.KeyCode[keyName]
                        pcall(function()
                            keypress(kc)
                            task.delay(0.05, function() if type(keyrelease) == "function" then pcall(keyrelease, kc) end end)
                        end)
                    end
                    if S.remoteM1 and ensureNet() and target.dist <= 120 then remoteSwing(target.model, true) end
                elseif S.silentAim and canRun("v11silent", 0.08) then
                    if S.remoteM1 and ensureNet() and target.dist <= 180 then
                        remoteSwing(target.model, true)
                    else
                        ensureWeapon()
                        clickAttack()
                    end
                end
            end
        end

        if S.infKenDodge and canRun("v11ken", 0.5) then
            local char = getChar()
            if char and not char:FindFirstChild("Ken") then quietInvoke("Ken") end
            if root then
                local p = root.Position
                pcall(function() root.AssemblyLinearVelocity = Vector3.new(math.sin(clock() * 6) * 90, 20, math.cos(clock() * 6) * 90) end)
                if not validPos(p) then S.status = tr("V11: Ken dodge") end
            end
        end

        if S.enablePvp and canRun("v11pvp", 5) then
            quietInvoke("EnablePvP")
            S.status = tr("V11: PvP enabled")
        end

        -- Race / exploration helpers
        if S.findMirage or S.findBlueGear then
            local pats = S.findBlueGear and { "blue gear", "gear" } or { "mirage" }
            local row = scanObjects(pats, 8, false)[1]
            if row and root and canRun("v11find_" .. tostring(S.findBlueGear), 0.8) then
                tweenTo(row.pos + Vector3.new(0, 4, 0), S.speed, function() return S.running end)
                S.status = tr("V11: found %s", row.name)
            end
        end
        if S.collectAzure and canRun("v11azure", 0.6) then
            local row = scanObjects({ "azure", "ember" }, 8, false)[1]
            if row and root then
                tweenTo(row.pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
                holdAt(row.pos + Vector3.new(0, 3, 0), 0.12)
                S.status = tr("V11: Azure Ember")
            end
        end
        if S.killTrial and canRun("v11trial", 0.4) then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    local hm = plr.Character:FindFirstChildOfClass("Humanoid")
                    if hrp and hm and hm.Health > 0 and root and (hrp.Position - root.Position).Magnitude < 300 then
                        placeRoot(root, hrp.Position + Vector3.new(0, 3, 0))
                        if S.remoteM1 and ensureNet() then remoteSwing(plr.Character, true) else clickAttack() end
                        break
                    end
                end
            end
        end

        -- Fruit & raid helpers
        if S.storeFruit and canRun("v11store", 1.5) then
            local tool = findFruitTool()
            if tool then
                local ok = quietInvoke("StoreFruit", tool.Name)
                S.status = tr("V11: store fruit %s (%s)", tool.Name, tostring(ok))
            end
        elseif S.eatFruit and canRun("v11eat", 1.5) then
            local tool = findFruitTool()
            if tool then
                local char = getChar()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                local ok = quietInvoke("EatFruit", tool.Name)
                pcall(function() tool:Activate() end)
                S.status = tr("V11: eat fruit %s (%s)", tool.Name, tostring(ok))
            end
        elseif S.dropFruit and canRun("v11drop", 1.5) then
            local tool = findFruitTool()
            if tool then
                local ok = quietInvoke("DropFruit", tool.Name)
                S.status = tr("V11: drop fruit %s (%s)", tool.Name, tostring(ok))
            end
        end
        if S.gachaFruit and canRun("v11gacha", 2) then
            interactNpc({ "Blox Fruit Dealer", "Cousin", "Fruit Dealer" }, { "sea1First", "jungle" })
            local ok, res = quietInvoke("BuyRandomFruit")
            if not ok then ok, res = quietInvoke("RandomFruit") end
            S.status = tr("V11: random fruit (%s)", tostring(res))
        end
        if S.fruitSniper and canRun("v11sniper", 2.5) then
            interactNpc({ "Blox Fruit Dealer", "Cousin" }, { "sea1First", "jungle" })
            local ok, res = quietInvoke("GetFruits")
            if ok and type(res) == "table" then
                local rare = { "Dough", "Dragon", "Leopard", "Kitsune", "Venom", "Control", "Spirit", "Shadow", "T-Rex", "Mammoth" }
                for _, name in ipairs(rare) do
                    for _, row in pairs(res) do
                        if type(row) == "table" and row.Name == name then
                            quietInvoke("PurchaseFruit", name)
                            S.status = tr("V11: sniper buying %s", name)
                            break
                        end
                    end
                end
            else
                S.status = tr("V11: fruit sniper scanning")
            end
        end
        if S.startRaid and canRun("v11raid", 3) then
            interactNpc({ "Tortoise", "Advanced Weapon Dealer", "Raid" }, { "turtleCenter", "sea1First" })
            local ok, res = quietInvoke("Raids", "Start")
            S.status = tr("V11: raid start (%s)", tostring(res))
        end
        if S.raidNextIsland and canRun("v11nextisland", 1.2) then
            local row = scanObjects({ "raid island", "island portal", "next island", "portal" }, 6, false)[1]
            if row and root then
                tweenTo(row.pos + Vector3.new(0, 4, 0), S.speed, function() return S.running end)
                S.status = tr("V11: next raid island")
            end
        end
        if S.awakenFruit and canRun("v11awaken", 2) then
            local tool = findFruitTool()
            if tool then
                local char = getChar()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                pcall(function() tool:Activate() end)
            end
            local ok, res = quietInvoke("AwakenFruit")
            S.status = tr("V11: awaken fruit (%s)", tostring(res))
        end
        if S.lawRaid and canRun("v11law", 3) then
            interactNpc({ "Tortoise", "Law" }, { "turtleCenter" })
            local ok, res = quietInvoke("Raids", "Law")
            if not ok then ok, res = quietInvoke("LawRaid") end
            S.status = tr("V11: Law raid (%s)", tostring(res))
        end
        if S.doughRaid and canRun("v11dough", 3) then
            interactNpc({ "Tortoise", "Raid" }, { "turtleCenter" })
            local ok, res = quietInvoke("Raids", "Dough")
            if not ok then ok, res = quietInvoke("PhoenixRaid") end
            S.status = tr("V11: Dough/Phoenix raid (%s)", tostring(res))
        end

        -- Items / chests / utilities
        if S.chestHop and canRun("v11chesthop", 35) and not S.autoFarm and not S.fighting then
            local row = scanObjects({ "chest" }, 4, false)[1]
            if not row then hopByFilter("random") end
        end
        if S.collectBerries and canRun("v11berry", 0.6) then
            local row = scanObjects({ "berry", "bush" }, 8, false)[1]
            if row and root then
                tweenTo(row.pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
                holdAt(row.pos + Vector3.new(0, 3, 0), 0.12)
                S.status = tr("V11: berry collected")
            end
        end
        if S.autoTrade and canRun("v11trade", 0.8) then
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then
                local okD, descendants = pcall(function() return pg:GetDescendants() end)
                if okD and descendants then
                    for _, o in ipairs(descendants) do
                        if o:IsA("TextButton") and matchAny(o.Text, { "accept", "trade" }) then
                            if type(firesignal) == "function" then pcall(firesignal, o.MouseButton1Click) end
                            pcall(function() o.MouseButton1Click:Fire() end)
                            break
                        end
                    end
                end
            end
            quietInvoke("AcceptTrade")
        end
        if S.redeemCodes and canRun("v11code", 0.9) then
            V11.codeIndex = (V11.codeIndex or 0) + 1
            if V11.codeIndex <= #REMOTE_CODES then
                local code = REMOTE_CODES[V11.codeIndex]
                local ok, res = quietInvoke("RedeemCode", code)
                if not ok then ok, res = quietInvoke("Code", code) end
                S.status = tr("V11: code %s -> %s", code, tostring(res))
            else
                S.redeemCodes = false
            end
        end
        if S.hopFullMoon and canRun("v11moon", 60) then
            local okL, Lighting = pcall(function() return game:GetService("Lighting") end)
            local night = false
            if okL and Lighting then
                local ct = tonumber(Lighting.ClockTime) or 12
                night = ct >= 18 or ct < 6
            end
            if night then
                S.status = tr("V11: Full Moon night")
            else
                hopByFilter("random")
            end
        end
        if S.hopLegendary and canRun("v11legend", 90) then
            local owned = hasTool({ "cursed", "hallow", "tushita", "yama", "rengoku", "buddy", "canvander", "spikey", "dark dagger", "soul guitar", "kabucha", "acidum", "serpent" })
            if owned then
                S.status = tr("V11: legendary sword owned")
            else
                hopByFilter("random")
            end
        end
        if S.hopBounty and canRun("v11hopbounty", 60) and not S.killTargetName and not S.fighting then
            local list = collectKillPlayers()
            if #list == 0 then
                S.status = tr("V11: hopping for bounty target")
                hopByFilter("random")
            end
        end
        if S.removeParticles and canRun("v11particles", 0.7) then
            V11.particleOff = V11.particleOff or {}
            local okD, ws = pcall(function() return Workspace:GetDescendants() end)
            if okD and ws then
                local count = 0
                for _, d in ipairs(ws) do
                    if count > 400 then break end
                    local cls = d.ClassName
                    if cls == "ParticleEmitter" or cls == "Beam" or cls == "Trail" or cls == "Smoke" or cls == "Fire" or cls == "Sparkles" then
                        local okE, en = pcall(function() return d.Enabled end)
                        if okE and en then
                            V11.particleOff[d] = true
                            pcall(function() d.Enabled = false end)
                            count = count + 1
                        end
                    end
                end
            end
        elseif not S.removeParticles and V11.particleOff and next(V11.particleOff) ~= nil then
            for obj in pairs(V11.particleOff) do
                pcall(function() if obj and obj.Parent then obj.Enabled = true end end)
            end
            table.clear(V11.particleOff)
        end
        if S.autoSaveConfig and canRun("v11save", 15) then
            if type(S.saveRuntime) == "function" then pcall(S.saveRuntime) end
        end
    end

    -- Fight loop for active group-1/group-4 target toggles.
    V11.loop = function()
        if not S.running or V11.busy then return end
        if S.autoFarm or S.autoQuest or S.autoNewWorld or S.autoThirdSea or S.killTargetName or S.autoBoss or S.autoScanKill then return end
        local activeKey = nil
        for key in pairs(FIGHT) do
            if S[key] then activeKey = key; break end
        end
        if not activeKey then return end
        local info = FIGHT[activeKey]
        local pick = nil
        if info.allBosses then
            local list = scanBosses()
            pick = list[1] and { model = list[1].model, name = list[1].model.Name, pos = list[1].pos } or nil
        else
            local row = scanObjects(info.patterns or {}, 14, true)[1]
            if row then pick = { model = row.obj, name = row.name, pos = row.pos } end
        end
        if pick and pick.model then
            V11.busy = true
            S.status = tr("V11 %s: %s", info.label, pick.name)
            local ok, killed = pcall(fightEnemy, pick.model, function() return S.running and S[activeKey] end)
            V11.busy = false
            if ok and killed then
                notifyWebhook("Killed " .. tostring(pick.name) .. " (" .. tostring(info.label) .. ")")
            end
            return
        end
        if info.spawnRemote and canRun("v11spawn_" .. activeKey, 8) then
            pcall(quietInvoke, info.spawnRemote, "Spawn")
        end
        if info.pos and canRun("v11wait_" .. activeKey, 2.5) then
            local root = getRoot()
            if root and Pos then
                for _, k in ipairs(info.pos) do
                    local p = Pos[k]
                    if p and validPos(p) then
                        if (p - root.Position).Magnitude > 30 then
                            tweenTo(p + Vector3.new(0, 4, 0), S.speed, function() return S.running and S[activeKey] end)
                        end
                        break
                    end
                end
            end
        end
        if canRun("v11waitstatus_" .. activeKey, 3) then
            S.status = tr("V11 %s: searching...", info.label)
        end
    end

    -- Extra ESP categories rendered through the existing ESP entry system.
    S.v11EspOn = function()
        return S.espFlowers or S.espMirage or S.espKitsune or S.espFrozen or S.espSeaBeast or S.espBoss or S.espBerry
    end
    S.v11EspExtra = function(add)
        local function addList(patterns, kind, label, limit)
            local rows = scanObjects(patterns, limit or 30, false)
            for _, row in ipairs(rows) do
                add(row.obj, kind, row.part, label .. " " .. row.name, row.hum, "ESP")
            end
        end
        if S.espFlowers then addList({ "flower" }, "flower", "[FLOWER]", 30) end
        if S.espMirage then addList({ "mirage" }, "boss", "[MIRAGE]", 10) end
        if S.espKitsune then addList({ "kitsune" }, "fruit", "[KITSUNE]", 12) end
        if S.espFrozen then addList({ "frozen", "dimension", "leviathan" }, "boss", "[FROZEN]", 20) end
        if S.espSeaBeast then addList({ "sea beast", "seabeast", "leviathan", "terror shark", "shark" }, "boss", "[SEA]", 20) end
        if S.espBoss then
            local list = scanBosses()
            for i = 1, math.min(#list, 20) do
                local row = list[i]
                local hrp = row.model:FindFirstChild("HumanoidRootPart")
                local hum = row.model:FindFirstChildOfClass("Humanoid")
                add(row.model, "boss", hrp, "[BOSS] " .. row.model.Name, hum, "ESP")
            end
        end
        if S.espBerry then addList({ "berry", "bush" }, "chest", "[BERRY]", 30) end
    end

    -- 150-feature registry: 1..150 across 9 groups, mapped to UI tabs.
    local function D(id, group, tab, key, label, kind, existing, extra)
        local def = { id = id, group = group, tab = tab, key = key, label = label, kind = kind or "toggle", existing = existing == true }
        if extra then for k, v in pairs(extra) do def[k] = v end end
        return def
    end
    S.v11Defs = {
        -- Group 1: AUTO FARM & LEVELING (1-30)
        D(1, 1, "farm", "autoFarm", "Auto Farm Level", "toggle", true),
        D(2, 1, "farm", "autoScanKill", "Auto Farm Nearest Mobs", "toggle", true),
        D(3, 1, "farm", "autoBoss", "Auto Farm Boss", "toggle", true),
        D(4, 1, "farm", "farmAllBosses", "Auto Farm All Bosses"),
        D(5, 1, "farm", "farmElite", "Auto Farm Elite Hunter"),
        D(6, 1, "farm", "farmCakePrince", "Auto Farm Cake Prince / Dough King"),
        D(7, 1, "farm", "farmRipIndra", "Auto Farm Rip_Indra"),
        D(8, 1, "farm", "farmDarkbeard", "Auto Farm Darkbeard"),
        D(9, 1, "farm", "farmSoulReaper", "Auto Farm Soul Reaper"),
        D(10, 1, "farm", "farmTyrant", "Auto Farm Tyrant / Raid Boss"),
        D(11, 1, "farm", "autoMastery", "Auto Farm Mastery (Fruit / Gun / Sword)"),
        D(12, 1, "farm", "farmBone", "Auto Farm Bone (Haunted Castle)"),
        D(13, 1, "farm", "farmEctoplasm", "Auto Farm Ectoplasm"),
        D(14, 1, "farm", "farmCocoa", "Auto Farm Cocoa / Conjured Cocoa"),
        D(15, 1, "farm", "farmCandy", "Auto Farm Candy / Holiday Events"),
        D(16, 1, "farm", "farmSeaBeast", "Auto Farm Sea Beasts"),
        D(17, 1, "farm", "farmLeviathan", "Auto Farm Leviathan"),
        D(18, 1, "farm", "farmTerrorShark", "Auto Farm Terror Shark"),
        D(19, 1, "farm", "farmShark", "Auto Farm Piranha / Shark"),
        D(20, 1, "farm", "farmGhostShip", "Auto Farm Ghost Ship / Pirate Raid"),
        D(21, 1, "quest", "autoQuest", "Auto Quest (Accept / Turn-in)"),
        D(22, 1, "quest", "autoNewWorld", "Auto New World (Quest to Sea 2)"),
        D(23, 1, "quest", "autoThirdSea", "Auto Third Sea (Quest to Sea 3)"),
        D(24, 1, "quest", "autoBartilo", "Auto Bartilo Quest"),
        D(25, 1, "quest", "autoColosseum", "Auto Colosseum Puzzle"),
        D(26, 1, "quest", "autoSaber", "Auto Saber Quest"),
        D(27, 1, "quest", "autoPole", "Auto Pole (1st & 2nd Form)"),
        D(28, 1, "quest", "autoSaw", "Auto Saw / Shark Saw"),
        D(29, 1, "quest", "autoWarden", "Auto Warden Sword"),
        D(30, 1, "quest", "autoSwanGlasses", "Auto Swan Glasses"),
        -- Group 2: WEAPONS, SWORDS & FIGHTING STYLES (31-54)
        D(31, 2, "pvp", "styleSuperhuman", "Auto Superhuman"),
        D(32, 2, "pvp", "styleDeathStep", "Auto Death Step"),
        D(33, 2, "pvp", "styleSharkman", "Auto Sharkman Karate"),
        D(34, 2, "pvp", "styleElectricClaw", "Auto Electric Claw"),
        D(35, 2, "pvp", "styleDragonTalon", "Auto Dragon Talon"),
        D(36, 2, "pvp", "styleGodhuman", "Auto Godhuman"),
        D(37, 2, "pvp", "styleSanguine", "Auto Sanguine Art"),
        D(38, 2, "pvp", "weaponCDK", "Auto Cursed Dual Katana (CDK)"),
        D(39, 2, "pvp", "weaponTTK", "Auto True Triple Katana (TTK)"),
        D(40, 2, "pvp", "weaponHallow", "Auto Hallow Scythe"),
        D(41, 2, "pvp", "weaponTushita", "Auto Tushita"),
        D(42, 2, "pvp", "weaponYama", "Auto Yama"),
        D(43, 2, "pvp", "weaponRengoku", "Auto Rengoku"),
        D(44, 2, "pvp", "weaponBuddy", "Auto Buddy Sword"),
        D(45, 2, "pvp", "weaponCanvander", "Auto Canvander"),
        D(46, 2, "pvp", "weaponSpikey", "Auto Spikey Trident"),
        D(47, 2, "pvp", "weaponDarkDagger", "Auto Dark Dagger"),
        D(48, 2, "pvp", "weaponSoulGuitar", "Auto Soul Guitar"),
        D(49, 2, "pvp", "weaponKabucha", "Auto Kabucha"),
        D(50, 2, "pvp", "weaponAcidum", "Auto Acidum Rifle"),
        D(51, 2, "pvp", "weaponSerpent", "Auto Serpent Bow"),
        D(52, 2, "pvp", "buyLegendarySwords", "Auto Buy Legendary Swords (Dealer)"),
        D(53, 2, "pvp", "upgradeWeapons", "Auto Upgrade Weapons (Blacksmith)"),
        D(54, 2, "pvp", "enchantWeapons", "Auto Enchant Weapons (Sage)"),
        -- Group 3: RACE AWAKENING & TRIALS (55-67)
        D(55, 3, "char", "raceV2", "Auto Race V2"),
        D(56, 3, "char", "raceV3", "Auto Race V3"),
        D(57, 3, "char", "findMirage", "Auto Mirage Island (Find)"),
        D(58, 3, "char", "lookMoon", "Auto Look Moon (Gear)"),
        D(59, 3, "char", "findBlueGear", "Auto Find Blue Gear"),
        D(60, 3, "char", "templeTime", "Auto Temple of Time"),
        D(61, 3, "char", "raceV4Trial", "Auto Race V4 Trial"),
        D(62, 3, "char", "killTrial", "Auto Kill Players in Trial"),
        D(63, 3, "char", "trainRaceV4", "Auto Train Race V4"),
        D(64, 3, "char", "buyGears", "Auto Buy Gears"),
        D(65, 3, "char", "rerollRace", "Auto Reroll Race"),
        D(66, 3, "char", "cyborgPuzzle", "Auto Cyborg Puzzle"),
        D(67, 3, "char", "ghoulRace", "Auto Ghoul Race"),
        -- Group 4: DEVIL FRUITS & RAIDS (68-80)
        D(68, 4, "farm", "gachaFruit", "Auto Random Fruit (Gacha)"),
        D(69, 4, "farm", "storeFruit", "Auto Store Fruit"),
        D(70, 4, "farm", "autoFruit", "Auto Grab / Bring Fruit", "toggle", true),
        D(71, 4, "farm", "fruitSniper", "Fruit Sniper"),
        D(72, 4, "farm", "eatFruit", "Auto Eat Fruit"),
        D(73, 4, "farm", "dropFruit", "Auto Drop Fruit"),
        D(74, 4, "farm", "buyMicrochip", "Auto Buy Microchip"),
        D(75, 4, "farm", "startRaid", "Auto Start Raid"),
        D(76, 4, "farm", "raidNextIsland", "Auto Next Island (Raid)"),
        D(77, 4, "pvp", "killAura", "Kill Aura (Raid / Nearby)", "toggle", true),
        D(78, 4, "farm", "awakenFruit", "Auto Awaken Fruit"),
        D(79, 4, "farm", "lawRaid", "Auto Law Raid (Order)"),
        D(80, 4, "farm", "doughRaid", "Auto Dough Raid / Phoenix Raid"),
        -- Group 5: COMBAT & PVP (81-98)
        D(81, 5, "pvp", "fastAttack", "Fast Attack (No Delay)", "toggle", true),
        D(82, 5, "pvp", "ultraFastAttack", "Super Fast Attack", "toggle", true),
        D(83, 5, "pvp", "gatherMobs", "Bring Mobs (Gather)", "toggle", true),
        D(84, 5, "pvp", "autoHaki", "Auto Haki (Buso)", "toggle", true),
        D(85, 5, "pvp", "autoKen", "Auto Ken Haki (Observation)", "toggle", true),
        D(86, 5, "pvp", "infKenDodge", "Infinite Ken Dodge"),
        D(87, 5, "pvp", "aimbotSkill", "Aimbot Skill"),
        D(88, 5, "pvp", "aimbotGun", "Aimbot Gun / Tap"),
        D(89, 5, "pvp", "silentAim", "Silent Aim"),
        D(90, 5, "pvp", "bountyHunter", "Auto Bounty Hunt", "toggle", true),
        D(91, 5, "pvp", "hopBounty", "Auto Hop Server Bounty"),
        D(92, 5, "pvp", "enablePvp", "Auto Enable PvP"),
        D(93, 5, "pvp", "lowHpEscape", "Auto Safe Mode (Low HP)", "toggle", true),
        D(94, 5, "pvp", "autoSkillPve", "Auto Spam Skills (Combo)", "toggle", true),
        D(95, 5, "pvp", "autoEquipMelee", "Auto Equip Weapon", "toggle", true),
        D(96, 5, "pvp", "hitboxExpand", "Hitbox Expander", "toggle", true),
        D(97, 5, "pvp", "antiStun", "No Stun", "toggle", true),
        D(98, 5, "pvp", "antiKnockback", "Anti-Knockback", "toggle", true),
        -- Group 6: MOVEMENT & TELEPORT (99-113)
        D(99, 6, "tp", "tpIsland", "Teleport to Islands", "action", true),
        D(100, 6, "tp", "tpNpc", "Teleport to NPCs", "action", true),
        D(101, 6, "tp", "tpPlayer", "Teleport to Players", "action", true),
        D(102, 6, "tp", "teleSea", "Teleport to Sea 1 / 2 / 3", "action"),
        D(103, 6, "tp", "speed", "Tween Speed Control", "action", true),
        D(104, 6, "tp", "walkSpeedOn", "Walk Speed Modifier", "toggle", true),
        D(105, 6, "tp", "highJump", "Jump Power Modifier", "toggle", true),
        D(106, 6, "tp", "infGeppo", "Infinite Geppo"),
        D(107, 6, "tp", "noClip", "No Clip", "toggle", true),
        D(108, 6, "tp", "walkWater", "Walk on Water"),
        D(109, 6, "tp", "fly", "Fly Mode", "toggle", true),
        D(110, 6, "tp", "boatSpeed", "Boat Speed / Fly Boat"),
        D(111, 6, "tp", "autoSail", "Auto Sail / Drive Boat"),
        D(112, 6, "tp", "tpKitsune", "Teleport to Kitsune Island", "action"),
        D(113, 6, "tp", "collectAzure", "Auto Collect Azure Ember"),
        -- Group 7: ESP & VISUALS (114-125)
        D(114, 7, "esp", "espPlayer", "ESP Players", "toggle", true),
        D(115, 7, "esp", "espChest", "ESP Chests", "toggle", true),
        D(116, 7, "esp", "espFruit", "ESP Devil Fruits", "toggle", true),
        D(117, 7, "esp", "espFlowers", "ESP Flowers"),
        D(118, 7, "esp", "espMirage", "ESP Mirage Island"),
        D(119, 7, "esp", "espKitsune", "ESP Kitsune Island"),
        D(120, 7, "esp", "espFrozen", "ESP Frozen Dimension"),
        D(121, 7, "esp", "espSeaBeast", "ESP Sea Beasts / Leviathan"),
        D(122, 7, "esp", "espBoss", "ESP Bosses / Elite Hunters"),
        D(123, 7, "esp", "espBerry", "ESP Berry Bushes"),
        D(124, 7, "esp", "fullbright", "Fullbright", "toggle", true),
        D(125, 7, "esp", "noFog", "Remove Fog / Dark Screen", "toggle", true),
        -- Group 8: ITEMS, CHESTS & UTILITIES (126-138)
        D(126, 8, "farm", "autoChest", "Auto Farm Chests", "toggle", true),
        D(127, 8, "world", "chestHop", "Auto Farm Chests Hop"),
        D(128, 8, "world", "collectBerries", "Auto Collect Berries"),
        D(129, 8, "world", "craftAura", "Auto Craft Aura Colors"),
        D(130, 8, "world", "buyHakiColors", "Auto Buy Haki Colors"),
        D(131, 8, "world", "activeHakiButtons", "Auto Active Haki Buttons"),
        D(132, 8, "world", "prayGravestone", "Auto Pray / Try Luck"),
        D(133, 8, "world", "rollBones", "Auto Roll Bones"),
        D(134, 8, "world", "autoTrade", "Auto Trade / Accept Trade"),
        D(135, 8, "world", "autoStats", "Auto Stats", "toggle", true),
        D(136, 8, "world", "redeemCodes", "Auto Redeem Codes"),
        D(137, 8, "world", "openFruitShop", "Auto Open Devil Fruit Shop", "action"),
        D(138, 8, "world", "openInventory", "Auto Open Inventory / Title Specialist", "action"),
        -- Group 9: SERVER, SECURITY & PERFORMANCE (139-150)
        D(139, 9, "system", "serverHop", "Server Hop (Random)", "action", true),
        D(140, 9, "system", "hopLowPlayer", "Hop Low Player Server", "action"),
        D(141, 9, "system", "rejoin", "Rejoin Server", "action", true),
        D(142, 9, "system", "jobJoin", "Job ID Joiner", "action"),
        D(143, 9, "system", "hopFullMoon", "Auto Hop Full Moon"),
        D(144, 9, "system", "hopLegendary", "Auto Hop Legendary Sword / Haki"),
        D(145, 9, "system", "antiAfk", "Anti-AFK", "toggle", true),
        D(146, 9, "system", "whiteScreen", "White Screen Mode"),
        D(147, 9, "system", "lowGraphics", "FPS Booster / Low Graphics", "toggle", true),
        D(148, 9, "system", "removeParticles", "Remove Damage Counter / Particles"),
        D(149, 9, "system", "webhookOn", "Webhook Notification"),
        D(150, 9, "system", "autoSaveConfig", "Auto Execute / Save Config"),
    }

    -- Extra control rows that belong to a numbered feature (not counted in 1..150).
    S.v11ExtraDefs = {
        D(0, 1, "farm", "masteryMode", "Mastery Type", "cycle", false, { values = { "Sword", "Gun", "Fruit" } }),
        D(0, 9, "system", "webhookSet", "Webhook URL", "action"),
    }

    -- Expose profile persistence for every new v11 field.
    if type(S.profileFields) == "table" then
        for _, list in ipairs({ S.v11Defs, S.v11ExtraDefs }) do
            for _, def in ipairs(list) do
                if not def.existing and def.kind ~= "action" and S[def.key] ~= nil then
                    local exists = false
                    for _, f in ipairs(S.profileFields) do if f == def.key then exists = true; break end end
                    if not exists then S.profileFields[#S.profileFields + 1] = def.key end
                end
            end
        end
    end
end)() end

-- ---------------------------------------------------------------------------
-- v12: 50-feature engine (151-200), Fruit Rain, browser page renderer and
-- private 18+ gallery. Wrapped in a closure to keep the chunk's local count
-- low. Everything is client-side best effort; server-side validation applies.
-- ---------------------------------------------------------------------------
do (function()
    local V12 = {}
    S.v12 = V12

    local function matchAny(name, patterns)
        local low = string.lower(tostring(name or ""))
        for _, p in ipairs(patterns or {}) do
            if string.find(low, string.lower(tostring(p)), 1, true) then return true end
        end
        return false
    end

    local function rootPartOf(inst)
        if not inst then return nil end
        local okB, isB = pcall(function() return inst:IsA("BasePart") end)
        if okB and isB then return inst end
        local h = inst.FindFirstChild and inst:FindFirstChild("HumanoidRootPart")
        if h then return h end
        local ok, part = pcall(function() return inst:FindFirstChildWhichIsA("BasePart") end)
        if ok and part then return part end
        return nil
    end

    local function scanObjects(patterns, limit, humanoidOnly)
        local out, seen = {}, {}
        local root = getRoot()
        local myPos = root and root.Position or Vector3.new(0, 0, 0)
        local cap = limit or 40
        local function consider(inst, hitPart)
            if #out >= cap or not inst or not hitPart or not hitPart.Parent then return end
            local key = instKey(inst)
            if seen[key] then return end
            local okP, pos = pcall(function() return hitPart.Position end)
            if not okP or not validPos(pos) then return end
            local hum = nil
            if inst:IsA("Model") then
                local okH, h = pcall(function() return inst:FindFirstChildOfClass("Humanoid") end)
                if okH then hum = h end
            end
            if humanoidOnly and not hum then return end
            if hum and tonumber(hum.Health) and hum.Health <= 0 then return end
            seen[key] = true
            out[#out + 1] = { obj = inst, part = hitPart, hum = hum, pos = pos,
                dist = (pos - myPos).Magnitude, name = tostring(inst.Name) }
        end
        local function inspect(inst)
            if not inst then return end
            if inst:IsA("Model") then
                if matchAny(inst.Name, patterns) then
                    consider(inst, rootPartOf(inst))
                else
                    local okC, kids = pcall(function() return inst:GetChildren() end)
                    if okC and kids then
                        for i, c in ipairs(kids) do
                            if i > 24 then break end
                            if c:IsA("BasePart") and matchAny(c.Name, patterns) then consider(inst, c) end
                        end
                    end
                end
            elseif inst:IsA("BasePart") and matchAny(inst.Name, patterns) then
                consider(inst, inst)
            end
        end
        local okW, wsKids = pcall(function() return Workspace:GetChildren() end)
        if okW and wsKids then for _, inst in ipairs(wsKids) do inspect(inst) end end
        for _, folderName in ipairs({ "Enemies", "Bosses", "SeaBeasts", "Fruits", "ChestModels", "PrehistoricIsland", "DragonEggs" }) do
            local folder = Workspace:FindFirstChild(folderName)
            if folder then
                local okF, kids = pcall(function() return folder:GetChildren() end)
                if okF and kids then for _, inst in ipairs(kids) do inspect(inst) end end
            end
        end
        table.sort(out, function(a, b) return a.dist < b.dist end)
        return out
    end
    V12.scanObjects = scanObjects

    local function hasTool(patterns)
        local char = getChar()
        local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
        local function scan(container)
            if not container then return nil end
            local okK, kids = pcall(function() return container:GetChildren() end)
            if not okK then return nil end
            for _, tool in ipairs(kids) do
                if tool:IsA("Tool") and matchAny(tool.Name, patterns) then return tool end
            end
            return nil
        end
        return scan(char) or scan(bag)
    end

    local function equipAny(patterns)
        local tool = hasTool(patterns)
        if not tool then return nil end
        local char = getChar()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if tool.Parent == char then return tool end
        if hum and tool.Parent then pcall(function() hum:EquipTool(tool) end) end
        return tool
    end

    local FRUIT_LIST = {
        "Rocket", "Spin", "Chop", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Falcon", "Ice",
        "Sand", "Dark", "Diamond", "Light", "Rubber", "Barrier", "Ghost", "Magma", "Quake", "Buddha",
        "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blizzard", "Gravity", "Mammoth",
        "T-Rex", "Dough", "Shadow", "Control", "Spirit", "Dragon", "Leopard", "Kitsune", "Venom", "Gas",
    }
    local FRUIT_RANK = {
        kitsune = 38, dragon = 37, leopard = 36, dough = 35, control = 34, spirit = 33,
        shadow = 32, venom = 31, mammoth = 30, ["t-rex"] = 29, gas = 28, gravity = 27, blizzard = 26,
        pain = 25, portal = 24, rumble = 23, phoenix = 22, sound = 21, spider = 20, buddha = 19,
        quake = 18, magma = 17, love = 16, light = 15, rubber = 14, barrier = 13, ghost = 12,
        diamond = 11, dark = 10, sand = 9, ice = 8, flame = 7, falcon = 6, spike = 5, smoke = 4,
        bomb = 3, spring = 2, chop = 1, spin = 1, rocket = 1,
    }
    local function findFruitTool()
        local char = getChar()
        local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
        local function scan(container)
            if not container then return nil end
            local okK, kids = pcall(function() return container:GetChildren() end)
            if not okK then return nil end
            for _, tool in ipairs(kids) do
                if tool:IsA("Tool") then
                    local low = string.lower(tool.Name)
                    if string.find(low, "fruit", 1, true) ~= nil or matchAny(low, FRUIT_LIST) then
                        if not string.find(low, "saver", 1, true) then return tool end
                    end
                end
            end
            return nil
        end
        return scan(char) or scan(bag)
    end
    V12.findFruitTool = findFruitTool

    local function firePrompt(prompt)
        if not prompt then return false end
        local ok = pcall(function()
            if type(fireproximityprompt) == "function" then fireproximityprompt(prompt); return true end
            return false
        end)
        if ok and ok ~= false then return true end
        pcall(function() prompt:InputHoldBegin() end)
        pcall(function() prompt:InputHoldEnd() end)
        return true
    end

    local function interactNpc(names, posKeys)
        local row = scanObjects(names, 12, false)[1]
        local root = getRoot()
        if row then
            local okD, prompts = pcall(function() return row.obj:GetDescendants() end)
            if okD and prompts then
                for _, d in ipairs(prompts) do
                    if d:IsA("ProximityPrompt") then firePrompt(d) end
                end
            end
            if root and row.part and (row.pos - root.Position).Magnitude > 16 then
                tweenTo(row.pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
            end
            return row
        end
        if Pos and posKeys and root then
            for _, k in ipairs(posKeys) do
                local pos = Pos[k]
                if pos and validPos(pos) then
                    if (pos - root.Position).Magnitude > 18 then
                        tweenTo(pos + Vector3.new(0, 3, 0), S.speed, function() return S.running end)
                    end
                    return { obj = nil, part = nil, pos = pos, name = tostring(k) }
                end
            end
        end
        return nil
    end

    local cooldowns = {}
    local function canRun(key, gap)
        local now = clock()
        if now - (cooldowns[key] or -1e9) < (gap or 1) then return false end
        cooldowns[key] = now
        return true
    end

    local function gotoPos(pos)
        local root = getRoot()
        if not root or not validPos(pos) then return false end
        if S.bypassTeleport and not S.quiet then
            local p = root.Position
            for i = 1, 4 do
                local t = i / 4
                local mid = Vector3.new(
                    p.X + (pos.X - p.X) * t,
                    p.Y + (pos.Y - p.Y) * t + 5 * math.sin(t * math.pi),
                    p.Z + (pos.Z - p.Z) * t
                )
                placeRoot(root, mid)
                task.wait(0.03)
            end
            placeRoot(root, pos)
            return true
        end
        if S.instantTp then
            placeRoot(root, pos)
            return true
        end
        tweenTo(pos, S.speed, function() return S.running end)
        return true
    end

    local function teleportPattern(patterns, posKeys, label)
        local row = scanObjects(patterns, 8, false)[1]
        local root = getRoot()
        if row then
            local ok = gotoPos(row.pos + Vector3.new(0, 4, 0))
            if ok then S.status = tr("V12: teleport %s -> %s", tostring(label), row.name) end
            return row
        end
        if Pos and posKeys and root then
            for _, k in ipairs(posKeys) do
                local p = Pos[k]
                if p and validPos(p) then
                    gotoPos(p + Vector3.new(0, 4, 0))
                    S.status = tr("V12: teleport %s -> %s", tostring(label), tostring(k))
                    return { name = k, pos = p }
                end
            end
        end
        if canRun("v12tpnone_" .. tostring(label), 3) then
            S.status = tr("V12: %s not found", tostring(label))
        end
        return nil
    end

    local function collectPattern(patterns, label, holdTime)
        if not canRun("v12collect_" .. tostring(label), 0.65) then return end
        local row = scanObjects(patterns, 8, false)[1]
        local root = getRoot()
        if row and root then
            local dest = row.pos + Vector3.new(0, 3, 0)
            if (dest - root.Position).Magnitude > 6 then
                gotoPos(dest)
            else
                placeRoot(root, dest)
            end
            if type(holdAt) == "function" then holdAt(dest, holdTime or 0.12) end
            local okD, prompts = pcall(function() return row.obj:GetDescendants() end)
            if okD and prompts then
                for _, d in ipairs(prompts) do
                    if d:IsA("ProximityPrompt") then firePrompt(d) end
                end
            end
            S.status = tr("V12: collect %s", tostring(label))
        elseif canRun("v12collectwait_" .. tostring(label), 4) then
            S.status = tr("V12: searching %s", tostring(label))
        end
    end

    local function invokeAny(remotes, args, label)
        if not canRun("v12inv_" .. tostring(label), 1.4) then return end
        local okAny, res = false, nil
        for _, r in ipairs(remotes or {}) do
            local a = args or {}
            if #a == 0 then a = { r } end
            local ok, out = quietInvoke(r, table.unpack(a, 1, #a))
            if ok then okAny = true; res = out end
            break
        end
        S.status = tr("V12: %s (%s)", tostring(label), okAny and tostring(res) or "searching")
    end

    -- ---------------------------------------------------------------
    -- Browser renderer helpers (HTTP -> readable page / thumbnail)
    -- ---------------------------------------------------------------
    local function decodeEntities(s)
        s = tostring(s or "")
        s = string.gsub(s, "&amp;", "&")
        s = string.gsub(s, "&lt;", "<")
        s = string.gsub(s, "&gt;", ">")
        s = string.gsub(s, "&quot;", '"')
        s = string.gsub(s, "&#39;", "'")
        s = string.gsub(s, "&nbsp;", " ")
        s = string.gsub(s, "&#x(%x+);", function(h) return string.char(tonumber(h, 16) % 256) end)
        s = string.gsub(s, "&#(%d+);", function(d) return string.char(tonumber(d) % 256) end)
        return s
    end

    local function htmlToText(html)
        local s = tostring(html or "")
        s = string.gsub(s, "<script[^>]*>.-</script>", " ")
        s = string.gsub(s, "<style[^>]*>.-</style>", " ")
        s = string.gsub(s, "<noscript[^>]*>.-</noscript>", " ")
        s = string.gsub(s, "<[^>]+>", " ")
        s = decodeEntities(s)
        s = string.gsub(s, "%s+", " ")
        return (string.gsub(s, "^%s*(.-)%s*$", "%1"))
    end

    local function assetFromUrl(url, cacheName)
        if type(getcustomasset) ~= "function" or type(url) ~= "string" or #url == 0 then return "" end
        local okDirect, direct = pcall(getcustomasset, url)
        if okDirect and type(direct) == "string" and #direct > 0 and #direct < 260 then return direct end
        if type(game) ~= "table" and type(game) ~= "userdata" then return "" end
        local okH, body = pcall(function() return game:HttpGet(url) end)
        if not okH or type(body) ~= "string" or #body == 0 then return "" end
        if type(writefile) ~= "function" then return "" end
        local okW = pcall(writefile, cacheName, body)
        if not okW then return "" end
        local okA, asset = pcall(getcustomasset, cacheName)
        if okA and type(asset) == "string" and #asset > 0 then return asset end
        return ""
    end
    V12.assetFromUrl = assetFromUrl

    local function extractTitle(html)
        local s = tostring(html or "")
        local t = string.match(s, '<meta[^>]-property="og:title"[^>]-content="([^"]+)"')
            or string.match(s, '<meta[^>]-content="([^"]+)"[^>]-property="og:title"')
            or string.match(s, "<title[^>]*>(.-)</title>")
            or ""
        return decodeEntities(t)
    end

    local function extractVideoId(url, html)
        local s = tostring(url or "") .. " " .. tostring(html or "")
        local id = string.match(s, "[?&]v=([%w%-_]+)")
            or string.match(s, "youtu%.be/([%w%-_]+)")
            or string.match(s, "/shorts/([%w%-_]+)")
            or string.match(s, "/embed/([%w%-_]+)")
            or string.match(s, '"videoId":"([%w%-_]+)"')
        return id
    end

    local function youtubeResults(html)
        local out, seen = {}, {}
        local s = tostring(html or "")
        local pos = 1
        while #out < 14 do
            local a, b, id = string.find(s, '"videoId":"([%w%-_]+)"', pos)
            if not a then break end
            pos = b + 1
            if not seen[id] then
                seen[id] = true
                local around = string.sub(s, a, math.min(#s, b + 900))
                local title = string.match(around, '"title":{"runs":%[{"text":"([^"]+)"')
                    or string.match(around, '"title":{"simpleText":"([^"]+)"')
                    or string.match(around, '"headline":"([^"]+)"')
                    or string.match(around, 'aria%-label="([^"]+)"')
                    or ("Video " .. id)
                out[#out + 1] = { id = id, title = decodeEntities(title) }
            end
        end
        return out
    end

    local function fetchText(url)
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" and #body > 0 then return body end
        return nil
    end

    S.v12Web = {}
    function S.v12Web.load(url, mode)
        local page = { ok = false, url = tostring(url or ""), title = "PAGE", text = "", thumb = "", kind = "generic" }
        local html = fetchText(page.url)
        if not html then
            page.title = "LOAD FAILED"
            page.text = "Cannot fetch this page from the executor.\n\nURL: " .. page.url
                .. "\n\nTap OPEN EXT to open it in the system browser (or copy the link)."
            return page
        end
        page.ok = true
        local rawTitle = extractTitle(html)
        local isYT = (mode == "youtube") or string.find(string.lower(page.url), "youtube", 1, true) ~= nil
        local vid = isYT and extractVideoId(page.url, html) or nil
        if vid then
            page.kind = "youtube_video"
            page.title = rawTitle ~= "" and rawTitle or ("YouTube Video " .. vid)
            page.thumb = assetFromUrl("https://i.ytimg.com/vi/" .. vid .. "/hqdefault.jpg",
                "ryan_mods_web_yt_" .. vid .. ".jpg")
            local lines = { page.title, "Video ID: " .. vid, "https://www.youtube.com/watch?v=" .. vid, "" }
            local desc = string.match(html, '"shortDescription":"([^"]+)"')
            if desc then lines[#lines + 1] = decodeEntities(desc) end
            local related = youtubeResults(html)
            if #related > 0 then
                lines[#lines + 1] = ""
                lines[#lines + 1] = "SUGGESTED VIDEOS"
                for i, item in ipairs(related) do
                    if i > 12 then break end
                    if item.id ~= vid then
                        lines[#lines + 1] = "> " .. item.title
                        lines[#lines + 1] = "  https://www.youtube.com/watch?v=" .. item.id
                    end
                end
            end
            page.text = table.concat(lines, "\n")
        elseif isYT then
            page.kind = "youtube_list"
            page.title = (rawTitle ~= "" and rawTitle) or "YOUTUBE"
            page.thumb = assetFromUrl("https://i.ytimg.com/vi/" .. ((youtubeResults(html)[1] or {}).id or "dQw4w9WgXcQ") .. "/hqdefault.jpg",
                "ryan_mods_web_yt_home.jpg")
            local list = youtubeResults(html)
            local lines = { page.title, "" }
            for i, item in ipairs(list) do
                lines[#lines + 1] = string.format("%02d. %s", i, item.title)
                lines[#lines + 1] = "    youtube.com/watch?v=" .. item.id
            end
            if #list == 0 then
                local txt = htmlToText(html)
                lines[#lines + 1] = string.sub(txt, 1, 2400)
            end
            page.text = table.concat(lines, "\n")
        else
            page.kind = "generic"
            page.title = (rawTitle ~= "" and rawTitle) or "WEB PAGE"
            local text = htmlToText(html)
            if mode == "google" and string.find(page.url, "google.com/search", 1, true) and #text < 160 then
                local q = string.match(page.url, "[?&]q=([^&]+)") or ""
                local ddg = fetchText("https://html.duckduckgo.com/html/?q=" .. q)
                if ddg then text = htmlToText(ddg) end
            end
            if #text > 3600 then text = string.sub(text, 1, 3600) .. " ..." end
            if text == "" then text = "(empty page)" end
            page.text = text
        end
        return page
    end

    -- ---------------------------------------------------------------
    -- Private gallery (???1): local Download/workspace scan first,
    -- runtime Danbooru API fallback. No NSFW assets live in this repo.
    -- ---------------------------------------------------------------
    local GALLERY_BAD_TAGS = {
        loli = true, lolicon = true, shota = true, shotacon = true, child = true,
        childlike = true, underage = true, young = true, baby = true, toddler = true,
        infant = true, kid = true, elementary_school = true, middle_school = true,
        schoolgirl = true, school_boy = true, teen = true, teenage = true, minor = true,
        aged_down = true,
    }
    local galleryItems = nil
    local GALLERY_DIRS = {
        "RyanModsGallery/",
        "/storage/emulated/0/Download/RyanModsGallery/",
        "/sdcard/Download/RyanModsGallery/",
        "/storage/emulated/0/Arceus X/Workspace/RyanModsGallery/",
        "/storage/emulated/0/Delta/Workspace/RyanModsGallery/",
    }
    local function fileExists(path)
        if type(isfile) ~= "function" then return false end
        local ok, res = pcall(isfile, path)
        return ok and res == true
    end
    local function resolveGalleryItem(item)
        if not item then return "" end
        if item.asset and #item.asset > 0 then return item.asset end
        if type(getcustomasset) ~= "function" then return "" end
        local asset = ""
        if item.path then
            local okD, direct = pcall(getcustomasset, item.path)
            if okD and type(direct) == "string" and #direct > 0 then asset = direct end
            if asset == "" and type(readfile) == "function" and type(writefile) == "function" then
                local okR, data = pcall(readfile, item.path)
                if okR and type(data) == "string" and #data > 0 then
                    local cache = "ryan_mods_gallery/" .. tostring(item.cache or "img.jpg")
                    pcall(writefile, cache, data)
                    local okA, a = pcall(getcustomasset, cache)
                    if okA and type(a) == "string" then asset = a end
                end
            end
        elseif item.url then
            asset = assetFromUrl(item.url, "ryan_mods_gallery/" .. tostring(item.cache or "web.jpg"))
        end
        item.asset = asset
        return asset
    end

    S.v12Gallery = {}
    function S.v12Gallery.collect(force)
        if galleryItems and not force then return galleryItems end
        local items, seenPath = {}, {}
        -- 1) Local images downloaded by the user/companion script.
        for i = 1, 72 do
            local base = string.format("%03d", i)
            local found = false
            for _, dir in ipairs(GALLERY_DIRS) do
                for _, ext in ipairs({ "jpg", "png" }) do
                    local path = dir .. base .. "." .. ext
                    if not seenPath[path] and fileExists(path) then
                        seenPath[path] = true
                        items[#items + 1] = { path = path, cache = base .. "." .. ext, label = base, source = "local" }
                        found = true
                        break
                    end
                end
                if found or #items >= 72 then break end
            end
            if #items >= 72 then break end
        end
        -- 2) Runtime API fallback when local files are missing/unreachable.
        if #items < 45 and type(game.HttpGet) == "function" then
            local api = "https://danbooru.donmai.us/posts.json?tags=rating%3Aexplicit+mature_female&limit=100&page=1"
            local okH, body = pcall(function() return game:HttpGet(api) end)
            if okH and type(body) == "string" and #body > 10 then
                local okD, data = pcall(function()
                    local svc = game:GetService("HttpService")
                    return svc:JSONDecode(body)
                end)
                if not okD and type(jsonDecode) == "function" then okD, data = pcall(jsonDecode, body) end
                if okD and type(data) == "table" then
                    for _, post in ipairs(data) do
                        if #items >= 60 then break end
                        if type(post) == "table" then
                            local tags = {}
                            for tag in string.gmatch(tostring(post.tag_string or ""), "%S+") do tags[tag] = true end
                            local bad = false
                            for tag in pairs(tags) do if GALLERY_BAD_TAGS[tag] then bad = true; break end end
                            local ext = string.lower(tostring(post.file_ext or "jpg"))
                            if not bad and tags.mature_female and (ext == "jpg" or ext == "jpeg" or ext == "png") then
                                local u = post.large_file_url or post.sample_url or post.file_url
                                if type(u) == "string" and string.find(u, "https://", 1, true) == 1 then
                                    items[#items + 1] = {
                                        url = u, cache = string.format("web_%03d.%s", #items + 1, ext == "png" and "png" or "jpg"),
                                        label = tostring(post.id or (#items + 1)), source = "web",
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
        galleryItems = items
        S.galleryTotal = #items
        return items
    end
    function S.v12Gallery.count()
        return #S.v12Gallery.collect(false)
    end
    function S.v12Gallery.get(index)
        local items = S.v12Gallery.collect(false)
        local n = #items
        if n == 0 then return nil, 0, 0 end
        local i = ((tonumber(index) or 1) - 1) % n + 1
        local item = items[i]
        local asset = resolveGalleryItem(item)
        return { asset = asset, label = item.label, source = item.source, url = item.url, path = item.path }, i, n
    end

    -- ---------------------------------------------------------------
    -- Fruit filter / ESP extensions
    -- ---------------------------------------------------------------
    S.fruitFilterPass = function(name)
        if not S.fruitFilter then return true end
        local low = string.lower(tostring(name or ""))
        local function checkList(list)
            if type(list) ~= "table" then return false end
            for k, v in pairs(list) do
                if v then
                    local pat = type(k) == "number" and tostring(v) or tostring(k)
                    pat = string.lower(pat)
                    if pat ~= "" and string.find(low, pat, 1, true) then return true end
                end
            end
            return false
        end
        if checkList(S.fruitBlacklist) then return false end
        local hasWhite = false
        if type(S.fruitWhitelist) == "table" then
            for _, v in pairs(S.fruitWhitelist) do if v then hasWhite = true; break end end
        end
        if hasWhite then return checkList(S.fruitWhitelist) end
        return true
    end

    local origV11EspOn = S.v11EspOn
    S.v11EspOn = function()
        return (origV11EspOn and origV11EspOn()) or S.espPrehistoric or S.espDragonEggs
    end
    local origV11EspExtra = S.v11EspExtra
    S.v11EspExtra = function(add)
        if origV11EspExtra then origV11EspExtra(add) end
        local function addList(patterns, kind, label, limit)
            local rows = scanObjects(patterns, limit or 30, false)
            for _, row in ipairs(rows) do
                add(row.obj, kind, row.part, label .. " " .. row.name, row.hum, "ESP")
            end
        end
        if S.espPrehistoric then addList({ "prehistoric", "volcano", "prehistoric island" }, "boss", "[PREHISTORIC]", 20) end
        if S.espDragonEggs then addList({ "dragon egg", "egg" }, "chest", "[DRAGON EGG]", 30) end
    end

    -- ---------------------------------------------------------------
    -- Fruit Rain
    -- ---------------------------------------------------------------
    V12.rainDrops = {}
    V12.rainEaten = {}
    local RAIN_KEYS = { "Z", "X", "C", "V", "F" }
    V12.rainKeyIndex = 0
    local function spawnRainDrops(pick)
        local root = getRoot()
        local base = root and root.Position or Vector3.new(0, 20, 0)
        for i = 1, 3 do
            local ok, part = pcall(function()
                local p = Instance.new("Part")
                p.Name = "RYAN_FRUIT_RAIN_" .. tostring(pick)
                p.Size = Vector3.new(1.4, 1.4, 1.4)
                p.Anchored = true
                p.CanCollide = false
                p.Material = Enum.Material.Neon
                p.Color = Color3.fromRGB(220, 40, 60)
                p.Position = base + Vector3.new(math.random(-16, 16), 28 + math.random(0, 14), math.random(-16, 16))
                p.Parent = Workspace
                return p
            end)
            if ok and part then
                V12.rainDrops[#V12.rainDrops + 1] = {
                    part = part, pos = part.Position or base,
                    vy = -(30 + math.random(0, 20)), born = clock(),
                }
            end
        end
    end

    local function fruitRainTick()
        local pick = tostring(S.fruitRainPick or "Dragon")
        local char = getChar()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local tool = findFruitTool()
        if tool and canRun("v12rainEat", 4) then
            local low = string.lower(tool.Name)
            local want = string.lower(pick)
            if string.find(low, want, 1, true) or want == "" then
                if not V12.rainEaten[tool.Name] then
                    if hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                    pcall(quietInvoke, "EatFruit", tool.Name)
                    pcall(function() tool:Activate() end)
                    V12.rainEaten[tool.Name] = true
                end
            end
        end
        if canRun("v12rainDrop", 0.55) then
            spawnRainDrops(pick)
            S.status = tr("Fruit Rain: %s", pick)
        end
    end

    -- ---------------------------------------------------------------
    -- Feature registry 151..200
    -- ---------------------------------------------------------------
    local function D(id, group, tab, key, label, kind, extra)
        local def = { id = id, group = group, tab = tab, key = key, label = label, kind = kind or "toggle" }
        if extra then for k, v in pairs(extra) do def[k] = v end end
        return def
    end
    local function fmtOffset(v)
        local n = tonumber(v) or 0
        return (n >= 0 and "+" or "") .. tostring(n) .. "  >"
    end
    S.v12Defs = {
        -- Group 10: Dragon Update & Prehistoric Island (151-162)
        D(151, 10, "world", "autoFindPrehistoric", "Auto Find Prehistoric Island", "action"),
        D(152, 10, "world", "autoTeleportPrehistoric", "Auto Teleport Prehistoric Island", "action"),
        D(153, 10, "world", "autoDojo", "Auto Dojo Quests"),
        D(154, 10, "world", "collectDragonEggs", "Auto Collect Dragon Eggs"),
        D(155, 10, "world", "collectDinoBones", "Auto Collect Dinosaur Bones"),
        D(156, 10, "world", "defendRelic", "Auto Defend Relic / Volcano"),
        D(157, 10, "world", "dracoRaceV2", "Auto Draco Race V2 / V3"),
        D(158, 10, "world", "dracoRaceV4", "Auto Draco Race V4 Trial"),
        D(159, 10, "world", "craftDragonheart", "Auto Craft Dragonheart / Dragonstorm"),
        D(160, 10, "world", "farmBlazeEmber", "Auto Farm Blaze Ember"),
        D(161, 10, "world", "espPrehistoric", "ESP Prehistoric Island"),
        D(162, 10, "world", "espDragonEggs", "ESP Dragon Eggs"),
        -- Group 11: Advanced Sea Events & Leviathan (163-173)
        D(163, 11, "world", "autoFindFrozen", "Auto Find Frozen Dimension", "action"),
        D(164, 11, "world", "bribeSpy", "Auto Bribe Spy NPC"),
        D(165, 11, "world", "freezeHydra", "Auto Freeze Hydra Island"),
        D(166, 11, "world", "pullLeviathanHeart", "Auto Pull Leviathan Heart"),
        D(167, 11, "world", "repairBoat", "Auto Repair Boat"),
        D(168, 11, "world", "dodgeSeaBeastRoar", "Auto Dodge Sea Beast Roar"),
        D(169, 11, "world", "farmShipRaid", "Auto Farm Ship Raid"),
        D(170, 11, "world", "farmShipwreck", "Auto Farm Haunted Shipwreck"),
        D(171, 11, "world", "buyBeastHunterBoat", "Auto Buy Beast Hunter Boat"),
        D(172, 11, "world", "craftSharkAnchor", "Auto Craft Shark Anchor"),
        D(173, 11, "world", "craftMonsterMagnet", "Auto Craft Monster Magnet"),
        -- Group 12: Material Farming & Crafting (174-185)
        D(174, 12, "farm", "farmVampireFang", "Auto Farm Vampire Fang"),
        D(175, 12, "farm", "farmDragonScale", "Auto Farm Dragon Scale"),
        D(176, 12, "farm", "farmMagmaOre", "Auto Farm Magma Ore"),
        D(177, 12, "farm", "farmFishTail", "Auto Farm Fish Tail"),
        D(178, 12, "farm", "farmMiniTusk", "Auto Farm Mini Tusk"),
        D(179, 12, "farm", "farmMysticDroplet", "Auto Farm Mystic Droplet"),
        D(180, 12, "farm", "farmRadioactive", "Auto Farm Radioactive Material"),
        D(181, 12, "farm", "farmScrapMetal", "Auto Farm Scrap Metal"),
        D(182, 12, "farm", "farmDemonicWisp", "Auto Farm Demonic Wisp"),
        D(183, 12, "farm", "craftScrolls", "Auto Craft Scrolls"),
        D(184, 12, "farm", "farmObservationV2", "Auto Farm Observation Haki V2"),
        D(185, 12, "farm", "farmBuso5", "Auto Farm Buso Haki Stage 5"),
        -- Group 13: Kaitun Mode & Multi-Account (186-192)
        D(186, 13, "system", "kaitunMode", "Full Auto Kaitun Mode"),
        D(187, 13, "system", "autoBestFruit", "Auto Choose Best Fruit"),
        D(188, 13, "system", "unlockStyles", "Auto Unlock All Fighting Styles"),
        D(189, 13, "system", "unlockSwords", "Auto Unlock All Swords"),
        D(190, 13, "system", "farmBeliFragments", "Auto Farm Beli / Fragments Target"),
        D(191, 13, "system", "accountLogger", "Auto Account Status Logger"),
        D(192, 13, "system", "kickLowFps", "Auto Kick on Low FPS / Error"),
        -- Group 14: Micro-Settings & Bypass (193-200)
        D(193, 14, "system", "customFarmDistance", "Custom Farm Distance X/Y/Z"),
        D(194, 14, "system", "attackDelay", "Custom Attack Delay", "cycle",
            { values = { 0, 0.02, 0.05, 0.1, 0.2 }, fmt = function(v) return string.format("%.2fs  >", tonumber(v) or 0) end }),
        D(195, 14, "system", "bypassTeleport", "Auto Bypass Anti-Cheat Teleport"),
        D(196, 14, "system", "resetOnStuck", "Auto Reset Character on Stuck"),
        D(197, 14, "system", "dodgeBossSkills", "Auto Dodge Boss Skills"),
        D(198, 14, "system", "fruitFilter", "Fruit Whitelist / Blacklist Filter"),
        D(199, 14, "system", "bountyFilter", "Bounty Target Filter", "cycle",
            { values = { "", "Low HP", "High Bounty", "Nearest" }, fmt = function(v) return ((tostring(v or "") == "") and "DEFAULT" or tostring(v)) .. "  >" end }),
        D(200, 14, "system", "spectatePlayers", "Auto Spectate Players"),
    }
    S.v12ExtraDefs = {
        D(0, 14, "farm", "fruitRain", "Devil Fruit Rain (Eat + All Skills)"),
        D(0, 14, "farm", "fruitRainPick", "Fruit Rain Type", "cycle",
            { values = FRUIT_LIST, fmt = function(v) return tostring(v or "Dragon") .. "  >" end }),
        D(0, 14, "farm", "farmOffsetX", "Farm Stand Offset X", "cycle",
            { values = { -12, -8, -4, 0, 4, 8, 12 }, fmt = fmtOffset }),
        D(0, 14, "farm", "farmOffsetY", "Farm Stand Offset Y", "cycle",
            { values = { -8, -4, 0, 4, 8, 12 }, fmt = fmtOffset }),
        D(0, 14, "farm", "farmOffsetZ", "Farm Stand Offset Z", "cycle",
            { values = { -12, -8, -4, 0, 4, 8, 12 }, fmt = fmtOffset }),
        D(0, 13, "system", "fruitWhitelistSet", "Fruit Whitelist (comma)", "action"),
        D(0, 13, "system", "fruitBlacklistSet", "Fruit Blacklist (comma)", "action"),
        D(0, 13, "system", "fpsThreshold", "Low FPS Threshold", "cycle",
            { values = { 5, 10, 15, 20, 30 }, fmt = function(v) return tostring(v) .. " FPS  >" end }),
        D(0, 14, "system", "gallerySecret", "???1", "action"),
    }

    -- Persist every new v12 setting.
    if type(S.profileFields) == "table" then
        for _, list in ipairs({ S.v12Defs, S.v12ExtraDefs }) do
            for _, def in ipairs(list) do
                if def.kind ~= "action" and S[def.key] ~= nil then
                    local exists = false
                    for _, f in ipairs(S.profileFields) do if f == def.key then exists = true; break end end
                    if not exists then S.profileFields[#S.profileFields + 1] = def.key end
                end
            end
        end
    end

    local function parseFruitList(text)
        local map = {}
        for name in string.gmatch(tostring(text or ""), "[^,;]+") do
            local n = string.match(name, "^%s*(.-)%s*$")
            if n ~= "" then map[string.lower(n)] = true end
        end
        return map
    end
    local function listToText(map)
        local out = {}
        if type(map) == "table" then
            for k, v in pairs(map) do out[#out + 1] = type(k) == "number" and tostring(v) or tostring(k) end
        end
        table.sort(out)
        return table.concat(out, ", ")
    end

    S.runV12 = function(key, ctx)
        local function done()
            if ctx and type(ctx.refresh) == "function" then pcall(ctx.refresh) end
            if type(S.refreshGui) == "function" then pcall(S.refreshGui) end
        end
        if key == "gallerySecret" then
            if S.galleryUnlocked then
                if ctx and type(ctx.openGallery) == "function" then ctx.openGallery() end
                done()
                return
            end
            if ctx and type(ctx.prompt) == "function" then
                ctx.prompt("???1 - PASSWORD (18+)", "", function(text)
                    if tostring(text or "") == "Ryan_Mods_18+" then
                        S.galleryUnlocked = true
                        S.status = tr("V12: gallery unlocked (18+)")
                        if S.saveRuntime then pcall(S.saveRuntime) end
                        if ctx and type(ctx.openGallery) == "function" then ctx.openGallery() end
                    else
                        S.status = tr("V12: wrong password")
                    end
                    done()
                end)
            end
            return
        elseif key == "autoFindPrehistoric" then
            teleportPattern({ "prehistoric", "dragon island", "volcano" }, { "prehistoric", "prehistoricIsland", "PrehistoricIsland", "dragonIsland" }, "Prehistoric")
        elseif key == "autoTeleportPrehistoric" then
            teleportPattern({ "prehistoric", "dragon island", "volcano" }, { "prehistoricIsland", "prehistoric", "PrehistoricIsland", "dragonIsland" }, "Prehistoric Island")
        elseif key == "autoFindFrozen" then
            teleportPattern({ "frozen", "frozen dimension", "leviathan" }, { "frozenDimension", "frozen", "northPole" }, "Frozen Dimension")
        elseif key == "fruitWhitelistSet" then
            if ctx and type(ctx.prompt) == "function" then
                ctx.prompt("Fruit Whitelist (comma)", listToText(S.fruitWhitelist), function(text)
                    S.fruitWhitelist = parseFruitList(text)
                    S.fruitFilter = true
                    S.status = tr("V12: fruit whitelist saved")
                    if S.saveRuntime then pcall(S.saveRuntime) end
                    done()
                end)
            end
        elseif key == "fruitBlacklistSet" then
            if ctx and type(ctx.prompt) == "function" then
                ctx.prompt("Fruit Blacklist (comma)", listToText(S.fruitBlacklist), function(text)
                    S.fruitBlacklist = parseFruitList(text)
                    S.fruitFilter = true
                    S.status = tr("V12: fruit blacklist saved")
                    if S.saveRuntime then pcall(S.saveRuntime) end
                    done()
                end)
            end
        end
    end

    -- Slow tick for the 50 features (runs in the secondary action loop).
    V12.tick = function()
        if not S.running then return end
        local root = getRoot()

        -- Group 10: Dragon / Prehistoric
        if S.autoDojo then interactNpc({ "Dojo", "Dragon", "Martial Arts Master" }, { "prehistoric", "dojo" }) end
        if S.autoDojo then invokeAny({ "Dojo", "DojoQuest" }, nil, "Dojo quest") end
        if S.collectDragonEggs then collectPattern({ "dragon egg", "egg" }, "Dragon Egg") end
        if S.collectDinoBones then collectPattern({ "dinosaur bone", "dino bone", "bone" }, "Dinosaur Bone") end
        if S.farmBlazeEmber then collectPattern({ "blaze ember", "ember" }, "Blaze Ember") end
        if S.defendRelic then
            local enemy = scanObjects({ "relic", "volcano", "dragon", "raider" }, 8, true)[1]
            if enemy then
                if S.remoteM1 and ensureNet() then remoteSwing(enemy.obj, true) else
                    if canRun("v12relicAtk", 0.15) then clickAttack() end
                end
                if canRun("v12relicStatus", 2) then S.status = tr("V12: defend relic -> %s", enemy.name) end
            elseif canRun("v12relicWait", 3) then
                S.status = tr("V12: defending relic / volcano")
            end
        end
        if S.dracoRaceV2 then
            interactNpc({ "Draco", "Race", "Ancient Monk" }, { "prehistoric", "hydra" })
            invokeAny({ "DracoRace", "RaceV2", "RaceV3" }, nil, "Draco Race V2/V3")
        end
        if S.dracoRaceV4 then
            interactNpc({ "Draco", "Ancient Monk", "Trial" }, { "prehistoric", "turtleCenter" })
            invokeAny({ "DracoRaceV4", "RaceV4" }, nil, "Draco Race V4 Trial")
        end
        if S.craftDragonheart then
            interactNpc({ "Blacksmith", "Dragonheart", "Craft" }, { "prehistoric", "hydra" })
            invokeAny({ "CraftDragonheart", "CraftDragonstorm" }, nil, "Dragonheart / Dragonstorm")
        end

        -- Group 11: Sea events / Leviathan
        if S.bribeSpy then
            interactNpc({ "Spy", "Bribe" }, { "hydra", "port" })
            invokeAny({ "BribeSpy", "Spy" }, nil, "Bribe Spy")
        end
        if S.freezeHydra then
            interactNpc({ "Hydra", "Freeze", "Island" }, { "hydra1", "hydra" })
            invokeAny({ "FreezeHydra", "HydraFreeze" }, nil, "Freeze Hydra Island")
        end
        if S.pullLeviathanHeart then
            local row = scanObjects({ "leviathan heart", "heart" }, 6, false)[1]
            if row then collectPattern({ "leviathan heart", "heart" }, "Leviathan Heart") end
            interactNpc({ "Leviathan", "Heart" }, { "frozenDimension", "northPole" })
            invokeAny({ "LeviathanHeart", "PullHeart" }, nil, "Leviathan Heart")
        end
        if S.repairBoat then
            local boat = scanObjects({ "boat", "ship" }, 6, false)[1]
            if boat then collectPattern({ "boat", "ship" }, "Repair Boat") end
            invokeAny({ "RepairBoat", "Repair" }, nil, "Repair Boat")
        end
        if S.dodgeSeaBeastRoar then
            local beast = scanObjects({ "sea beast", "seabeast", "terror shark" }, 4, true)[1]
            if beast and root and canRun("v12roar", 0.7) then
                local dx, dz = root.Position.X - beast.pos.X, root.Position.Z - beast.pos.Z
                if math.abs(dx) + math.abs(dz) < 0.1 then dx, dz = 1, 0 end
                local d = math.sqrt(dx * dx + dz * dz)
                local safe = Vector3.new(beast.pos.X + dx / d * 80, beast.pos.Y + 45, beast.pos.Z + dz / d * 80)
                gotoPos(safe)
                S.status = tr("V12: dodged Sea Beast roar")
            end
        end
        if S.farmShipRaid then collectPattern({ "pirate", "ship raid", "raid" }, "Ship Raid") end
        if S.farmShipwreck then collectPattern({ "shipwreck", "ghost ship", "haunted" }, "Haunted Shipwreck") end
        if S.buyBeastHunterBoat then
            interactNpc({ "Beast Hunter", "Boat", "Shipwright" }, { "port", "sea1First" })
            invokeAny({ "BuyBoat", "BeastHunterBoat", "BuyBeastHunterBoat" }, nil, "Beast Hunter Boat")
        end
        if S.craftSharkAnchor then
            interactNpc({ "Blacksmith", "Shark Anchor", "Craft" }, { "port", "underwater" })
            invokeAny({ "CraftSharkAnchor", "SharkAnchor" }, nil, "Shark Anchor")
        end
        if S.craftMonsterMagnet then
            interactNpc({ "Blacksmith", "Monster Magnet", "Craft" }, { "port", "factory" })
            invokeAny({ "CraftMonsterMagnet", "MonsterMagnet" }, nil, "Monster Magnet")
        end

        -- Group 12: material farming & crafting
        if S.farmVampireFang then collectPattern({ "vampire fang", "vampire", "fang" }, "Vampire Fang") end
        if S.farmDragonScale then collectPattern({ "dragon scale", "dragon" }, "Dragon Scale") end
        if S.farmMagmaOre then collectPattern({ "magma ore", "magma", "ore" }, "Magma Ore") end
        if S.farmFishTail then collectPattern({ "fish tail", "fish", "merman" }, "Fish Tail") end
        if S.farmMiniTusk then collectPattern({ "mini tusk", "tusk", "boar" }, "Mini Tusk") end
        if S.farmMysticDroplet then collectPattern({ "mystic droplet", "droplet", "mystic" }, "Mystic Droplet") end
        if S.farmRadioactive then collectPattern({ "radioactive", "uranium", "nuclear" }, "Radioactive Material") end
        if S.farmScrapMetal then collectPattern({ "scrap metal", "scrap", "metal" }, "Scrap Metal") end
        if S.farmDemonicWisp then collectPattern({ "demonic wisp", "wisp", "demon" }, "Demonic Wisp") end
        if S.craftScrolls then
            interactNpc({ "Scroll", "Sage", "Craft" }, { "hydra", "sea1First" })
            invokeAny({ "CraftScroll", "CraftScrolls", "Scroll" }, nil, "Craft Scrolls")
        end
        if S.farmObservationV2 then
            interactNpc({ "Observation", "Ken", "Ancient Monk" }, { "sky1", "turtleCenter" })
            invokeAny({ "ObservationV2", "KenV2" }, nil, "Observation Haki V2")
        end
        if S.farmBuso5 then
            interactNpc({ "Buso", "Haki", "Ancient Monk" }, { "turtleCenter", "sea1First" })
            invokeAny({ "Buso5", "HakiStage5", "Buso" }, nil, "Buso Haki Stage 5")
        end

        -- Group 13: Kaitun & account
        if S.kaitunMode then
            if not V12.kaitunInit or not S.kaitunMode then
                V12.kaitunInit = true
                S.autoFarm = true
                S.autoQuest = true
                S.autoChest = true
                S.autoFruit = true
                S.autoStats = true
                S.autoHaki = true
                S.autoCombat = true
                S.autoBestFruit = true
                S.autoUnstuck = true
                S.kickLowFps = true
            end
            if canRun("v12kaitun", 2.5) then
                S.status = tr("V12: Full Auto Kaitun running")
                if type(S.saveRuntime) == "function" then pcall(S.saveRuntime) end
            end
        else
            V12.kaitunInit = nil
        end
        if S.autoBestFruit and canRun("v12bestfruit", 2.5) then
            local char = getChar()
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
            local bestName, bestTool, bestRank = nil, nil, -1
            local function consider(container)
                if not container then return end
                local okK, kids = pcall(function() return container:GetChildren() end)
                if not okK then return end
                for _, t in ipairs(kids) do
                    if t:IsA("Tool") then
                        local low = string.lower(t.Name)
                        for key, rank in pairs(FRUIT_RANK) do
                            if string.find(low, key, 1, true) and rank > bestRank then
                                bestRank, bestName, bestTool = rank, t.Name, t
                            end
                        end
                    end
                end
            end
            consider(char); consider(bag)
            if bestTool then
                if hum and bestTool.Parent ~= char then pcall(function() hum:EquipTool(bestTool) end) end
                pcall(quietInvoke, "EatFruit", bestName)
                pcall(function() bestTool:Activate() end)
                S.status = tr("V12: best fruit -> %s", bestName)
            elseif canRun("v12bestfruitnone", 6) then
                S.status = tr("V12: no fruit in inventory")
            end
        end
        if S.unlockStyles then
            local styles = {
                { { "Martial Arts Master", "Black Leg" }, { "BlackLeg" }, "Superhuman" },
                { { "Black Leg", "Death Step" }, { "DeathStep" }, "Death Step" },
                { { "Sharkman", "Martial Arts Master" }, { "SharkmanKarate" }, "Sharkman Karate" },
                { { "Electric Claw", "Martial Arts Master" }, { "ElectricClaw" }, "Electric Claw" },
                { { "Dragon Talon", "Sage" }, { "DragonTalon" }, "Dragon Talon" },
                { { "Godhuman", "Ancient Monk" }, { "Godhuman" }, "Godhuman" },
                { { "Sanguine", "Vampire" }, { "SanguineArt" }, "Sanguine Art" },
            }
            if canRun("v12styles", 1.5) then
                local pick = styles[((V12.styleIdx or 0) % #styles) + 1]
                V12.styleIdx = ((V12.styleIdx or 0) % #styles) + 1
                local owned = hasTool({ pick[3] })
                if owned then
                    S.status = tr("V12: style owned %s", pick[3])
                else
                    interactNpc(pick[1], { "sea1First", "hydra1", "turtleCenter" })
                    invokeAny(pick[2], { pick[3] }, "style " .. pick[3])
                end
            end
        end
        if S.unlockSwords then
            local swords = {
                { { "Cursed Dual Katana", "Katana" }, { "CDK" }, "Cursed Dual Katana" },
                { { "True Triple Katana", "Swordsmith" }, { "TTK" }, "True Triple Katana" },
                { { "Hallow", "Reaper" }, { "Hallow" }, "Hallow Scythe" },
                { { "Tushita", "Sword Dealer" }, { "Tushita" }, "Tushita" },
                { { "Yama", "Sword Dealer" }, { "Yama" }, "Yama" },
                { { "Rengoku", "Sword Dealer" }, { "Rengoku" }, "Rengoku" },
                { { "Buddy", "Sword Dealer" }, { "BuddySword" }, "Buddy Sword" },
                { { "Canvander", "Sword Dealer" }, { "Canvander" }, "Canvander" },
                { { "Spikey", "Sword Dealer" }, { "SpikeyTrident" }, "Spikey Trident" },
                { { "Dark Dagger", "Sword Dealer" }, { "DarkDagger" }, "Dark Dagger" },
                { { "Soul Guitar", "Skeleton" }, { "SoulGuitar" }, "Soul Guitar" },
                { { "Kabucha", "Gun Dealer" }, { "Kabucha" }, "Kabucha" },
                { { "Acidum", "Gun Dealer" }, { "Acidum" }, "Acidum Rifle" },
                { { "Serpent", "Bow" }, { "SerpentBow" }, "Serpent Bow" },
            }
            if canRun("v12swords", 1.5) then
                local pick = swords[((V12.swordIdx or 0) % #swords) + 1]
                V12.swordIdx = ((V12.swordIdx or 0) % #swords) + 1
                if hasTool({ pick[3] }) then
                    S.status = tr("V12: sword owned %s", pick[3])
                else
                    interactNpc(pick[1], { "hydra1", "sea1First", "wano" })
                    invokeAny(pick[2], { pick[3] }, "sword " .. pick[3])
                end
            end
        end
        if S.farmBeliFragments and canRun("v12beli", 3) then
            local beli, frag = nil, nil
            pcall(function() beli = LocalPlayer.Data.Beli.Value end)
            pcall(function() frag = LocalPlayer.Data.Fragments.Value end)
            if beli then
                S.status = tr("V12: Beli %s | Fragments %s", tostring(beli), tostring(frag or "?"))
            else
                S.status = tr("V12: farming Beli / Fragments")
            end
        end
        if S.accountLogger and canRun("v12log", 10) then
            local lvl = readLevel() or S.level or "?"
            local beli, frag, fruit = "?", "?", "?"
            pcall(function() beli = tostring(LocalPlayer.Data.Beli.Value) end)
            pcall(function() frag = tostring(LocalPlayer.Data.Fragments.Value) end)
            pcall(function() local t = findFruitTool(); if t then fruit = t.Name end end)
            local line = string.format("[%s] %s | Lv %s | Sea %s | Beli %s | Frag %s | Fruit %s | Kills %s",
                os.date and os.date("%Y-%m-%d %H:%M:%S") or tostring(math.floor(clock())),
                tostring(LocalPlayer.Name or "Player"), tostring(lvl), tostring(S.sea or "?"),
                tostring(beli), tostring(frag), tostring(fruit), tostring((S.stats or {}).kills or 0))
            S.accountLog = line
            if type(writefile) == "function" then
                local old = ""
                if type(readfile) == "function" then pcall(function() old = readfile("ryan_mods_account_log.txt") or "" end) end
                pcall(writefile, "ryan_mods_account_log.txt", tostring(old) .. line .. "\n")
            end
            S.status = line
        end

        -- Group 14: micro settings
        if S.resetOnStuck and root then
            local p = root.Position
            local last = V12.stuckPos
            if not last or (p - last).Magnitude > 1.5 then
                V12.stuckPos = p
                V12.stuckAt = clock()
            elseif (S.autoFarm or S.autoQuest) and not S.fighting and clock() - (V12.stuckAt or clock()) > 12 then
                V12.stuckAt = clock()
                local char = getChar()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local okR = quietInvoke("ResetCharacter")
                if not okR and hum then pcall(function() hum.Health = 0 end) end
                S.status = tr("V12: reset stuck character")
            end
        else
            V12.stuckPos = nil
        end
        if S.fruitRain then fruitRainTick() end
    end

    -- Per-frame: fps estimate, sea beast/boss dodge, spectate, Fruit Rain visuals/keys.
    V12.fpsFrames = 0
    V12.fpsAt = clock()
    V12.lowFpsStreak = 0
    V12.lastFastAt = clock()
    V12.lastSpectateAt = 0
    V12.spectating = false
    function V12.fast()
        if not S.running then return end
        local now = clock()
        local dt = math.max(0.001, now - (V12.lastFastAt or now))
        V12.lastFastAt = now
        V12.fpsFrames = (V12.fpsFrames or 0) + 1
        if now - (V12.fpsAt or now) >= 1 then
            V12.fps = math.floor(V12.fpsFrames / math.max(0.001, now - V12.fpsAt))
            S.fpsEstimate = V12.fps
            V12.fpsFrames = 0
            V12.fpsAt = now
        end
        local root, hum = getRoot()
        if S.kickLowFps then
            local th = tonumber(S.fpsThreshold) or 15
            if (V12.fps or 30) < th then
                V12.lowFpsStreak = (V12.lowFpsStreak or 0) + 1
                if V12.lowFpsStreak > 8 and canRun("v12kickfps", 20) then
                    V12.lowFpsStreak = 0
                    S.status = tr("V12: low FPS -> leaving")
                    pcall(function() game:Shutdown() end)
                    pcall(function() LocalPlayer:Kick("RYAN MODS: Low FPS") end)
                end
            else
                V12.lowFpsStreak = 0
            end
        else
            V12.lowFpsStreak = 0
        end
        if S.dodgeBossSkills and root and canRun("v12dodgeboss", 0.9) then
            local boss = scanObjects({ "boss", "king", "admiral", "beast", "leviathan", "dragon" }, 4, true)[1]
            if boss and boss.hum and boss.dist < 65 then
                local dx, dz = root.Position.X - boss.pos.X, root.Position.Z - boss.pos.Z
                if math.abs(dx) + math.abs(dz) < 0.1 then dx, dz = 1, 0 end
                local d = math.sqrt(dx * dx + dz * dz)
                gotoPos(Vector3.new(boss.pos.X + dx / d * 42, boss.pos.Y + 10, boss.pos.Z + dz / d * 42))
                S.status = tr("V12: dodged boss skill")
            end
        end
        if S.spectatePlayers then
            local target = nil
            local list = Players:GetPlayers()
            if #list > 0 then
                V12.spectateIdx = ((V12.spectateIdx or 0) % #list) + 1
                for i = 0, #list - 1 do
                    local plr = list[(V12.spectateIdx + i - 1) % #list + 1]
                    if plr ~= LocalPlayer and plr.Character then
                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then target = hrp; break end
                    end
                end
            end
            if target and now - (V12.lastSpectateAt or 0) >= 0.1 then
                V12.lastSpectateAt = now
                local cam = Workspace.CurrentCamera
                if cam then
                    pcall(function()
                        cam.CameraType = Enum.CameraType.Scriptable
                        cam.CFrame = CFrame.lookAt(target.Position + Vector3.new(0, 5, 12), target.Position)
                    end)
                    V12.spectating = true
                end
            end
        elseif V12.spectating then
            V12.spectating = false
            if not S.povAim and type(restorePov) == "function" then pcall(restorePov) end
        end
        -- Fruit Rain drops and all skill keys
        if S.fruitRain then
            local drops = V12.rainDrops
            for i = #drops, 1, -1 do
                local d = drops[i]
                if not d.part or not d.part.Parent or now - d.born > 5 then
                    pcall(function() if d.part then d.part:Destroy() end end)
                    table.remove(drops, i)
                else
                    d.pos = Vector3.new(d.pos.X, d.pos.Y - d.vy * dt, d.pos.Z)
                    pcall(function() d.part.Position = d.pos end)
                    if d.pos.Y <= ((root and root.Position.Y or 0) - 4) then
                        pcall(function() d.part:Destroy() end)
                        table.remove(drops, i)
                    end
                end
            end
            if canRun("v12rainSkill", 0.13) then
                local tool = findFruitTool()
                local char = getChar()
                local hum2 = char and char:FindFirstChildOfClass("Humanoid")
                if tool and hum2 and tool.Parent ~= char then pcall(function() hum2:EquipTool(tool) end) end
                if tool then pcall(function() tool:Activate() end) end
                V12.rainKeyIndex = ((V12.rainKeyIndex or 0) % #RAIN_KEYS) + 1
                local keyName = RAIN_KEYS[V12.rainKeyIndex]
                local kc = Enum.KeyCode[keyName]
                if type(keypress) == "function" then
                    pcall(function()
                        keypress(kc)
                        task.delay(0.05, function() if type(keyrelease) == "function" then pcall(keyrelease, kc) end end)
                    end)
                end
            end
        elseif V12.rainDrops and #V12.rainDrops > 0 then
            for _, d in ipairs(V12.rainDrops) do pcall(function() if d.part then d.part:Destroy() end end) end
            V12.rainDrops = {}
        end
    end

    V12.loop = function()
        if not S.running or V12.busy then return end
        if S.autoFarm or S.autoQuest or S.autoNewWorld or S.autoThirdSea or S.killTargetName or S.autoBoss or S.autoScanKill then return end
        local keys = { "defendRelic", "farmShipRaid", "farmShipwreck", "dodgeSeaBeastRoar" }
        for _, key in ipairs(keys) do
            if S[key] then
                local patterns = key == "defendRelic" and { "relic", "volcano", "dragon", "raider" }
                    or (key == "farmShipRaid" and { "pirate", "raid", "ship" }
                    or (key == "farmShipwreck" and { "shipwreck", "ghost", "haunted" }
                    or { "sea beast", "leviathan", "terror shark" }))
                local row = scanObjects(patterns, 12, true)[1]
                if row and row.obj then
                    V12.busy = true
                    S.status = tr("V12 %s: %s", key, row.name)
                    pcall(fightEnemy, row.obj, function() return S.running and S[key] end)
                    V12.busy = false
                    return
                end
            end
        end
    end
end)() end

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
        local maxH = math.max(200, UI.Y - 8)
        -- v12: wide, tall glass sheet like the reference (about 60% width
        -- and nearly full height) instead of the old 430x640 cap.
        L.PANEL_W = math.min(maxW, math.max(288, math.floor(UI.X * 0.60)))
        L.PANEL_H = math.min(maxH, math.max(240, math.floor(UI.Y * 0.94)))
        L.compact = L.PANEL_H < 470
        L.HEADER_H = L.compact and 42 or 50
        L.statusH = L.compact and 36 or 46
        L.statusY = 4
        L.FOOTER_H = L.statusH + (L.compact and 8 or 10)
        L.NAV_W = L.compact and math.min(92, math.floor(L.PANEL_W * 0.34)) or math.min(104, math.floor(L.PANEL_W * 0.28))
        L.BODY_TOP = L.HEADER_H
        L.BODY_H = L.PANEL_H - L.HEADER_H - L.FOOTER_H
        L.BODY_GUTTER = 22
        L.SCROLL_STEP = math.max(40, math.floor(L.BODY_H * 0.36))
        L.TRACK_TOP, L.TRACK_H = L.BODY_TOP + 4, L.BODY_H - 8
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
    -- v11: keep the gradient on its own background layer. UIGradient tints
    -- all descendants, which turned the preview image / logo into black boxes.
    do
        local panelBg = make("Frame", {
            Name = "PanelBg",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(13, 13, 16),
            BorderSizePixel = 0,
            ZIndex = 1,
        }, panel)
        round(panelBg, 5)
        make("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 22, 27)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(11, 11, 13)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 7, 8)),
            }),
        }, panelBg)
    end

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
        Position = UDim2.fromOffset(L.NAV_W, L.BODY_TOP),
        Size = UDim2.new(1, -(L.NAV_W + L.BODY_GUTTER), 0, L.BODY_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        CanvasPosition = Vector2.new(0, 0),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = false,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 4,
    }, panel)
    pcall(function() body.ElasticBehavior = Enum.ElasticBehavior.Never end)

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
    L.modalOpen = false
    local showListOverlay, closeListOverlay, updateListOverlay, switchTab
    local showPrompt, showSearch, closeSearch
    local showToast
    local scrollTo
    local contentH = 0
    local pages = {}
    local pageH = {}
    local currentPage, currentTab = content, "farm"
    local activeTab = "farm"
    local labelEntries = {}
    local rowCatalog = {}
    local fpsEstimate = 0
    local function rememberLabel(obj, text, prefix, upper)
        labelEntries[#labelEntries + 1] = { obj = obj, text = text, prefix = prefix or "", upper = upper == true }
    end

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

    -- Vertical tab list down the left side: 1.FARM 2.QUEST ...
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
        Position = UDim2.fromOffset(0, L.BODY_TOP),
        Size = UDim2.fromOffset(L.NAV_W, L.BODY_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, panel)
    make("Frame", {
        Name = "NavDivider",
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.line2,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, tabBar)
    local tabButtons = {}
    local tabGap = L.compact and 2 or 4
    local tabStartY = L.compact and 4 or 6
    local tabBtnH = math.max(11, math.floor((L.BODY_H - tabStartY * 2 - tabGap * 7) / 8))
    local tabW = math.max(40, L.NAV_W - 12)
    for i, tab in ipairs(TABS) do
        local btn = make("TextButton", {
            Name = "Tab_" .. tab.id,
            Position = UDim2.fromOffset(6, tabStartY + (i - 1) * (tabBtnH + tabGap)),
            Size = UDim2.fromOffset(tabW, tabBtnH),
            BackgroundColor3 = C.rowOff,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            Text = string.format("%d. %s", i, tr(tab.label)),
            Font = FONT_MONO,
            TextSize = L.compact and 7 or 8,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 5,
        }, tabBar)
        round(btn, 3)
        local st = stroke(btn, C.line2, 0.45, 1)
        tabButtons[tab.id] = { button = btn, stroke = st, label = tab.label, index = i }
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
        local secLbl = make("TextLabel", {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(0, 150, 1, 0),
            BackgroundTransparency = 1,
            Text = ">_  " .. tr(text),
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
        }, row)
        rememberLabel(secLbl, text, ">_  ", false)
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
            Text = trLabel(labelText),
            Font = FONT_DISPLAY,
            TextSize = 11,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)
        rememberLabel(lbl, labelText, "", true)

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
        local function activate()
            S[key] = not S[key]
            if key == "autoSpawn" and not S[key] then S.spawnDone = false end
            if key == "autoFarm" then
                farm.key = nil; farm.kills = 0; farm.accepted = false; farm.lastAcceptAt = -1e9
                if not S.autoFarm then S.fighting = false else
                    if S.autoEnableCombat then S.autoEnableCombat() end
                end
            end
            if key == "fruitAlert" and S.fruitAlert then fruitAlertPrimed = true end
            flash(row)
            refresh()
            if S.saveRuntime then pcall(S.saveRuntime) end
        end
        row.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            activate()
        end)
        rowCatalog[#rowCatalog + 1] = { key = key, label = labelText, row = row, tab = currentTab, isToggle = true, activate = activate }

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
            Text = trLabel(labelText),
            Font = FONT_DISPLAY,
            TextSize = 11,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)
        rememberLabel(lbl, labelText, "", true)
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
        rowCatalog[#rowCatalog + 1] = { key = name, label = labelText, row = row, tab = currentTab, isToggle = false }
        cursor = cursor + ROW_H + ROW_GAP
        return row, value, lbl, bar, rowStroke
    end

    local function cycleAction(name, labelText, field, values, suffix, formatFn)
        local row, value, _, bar = actionRow(name, labelText, "", nil)
        rows[name] = { button = row, value = value, bar = bar, isAction = true }
        row.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            local cur = S[field]
            local idx = 1
            for i, v in ipairs(values) do if v == cur then idx = i end end
            S[field] = values[idx % #values + 1]
            flash(row)
            refresh()
            if S.saveRuntime then pcall(S.saveRuntime) end
        end)
        return row
    end

    local function overlayAction(name, labelText, valueText, onClick)
        local row, value, _, bar = actionRow(name, labelText, valueText or "GO  >", function(r, on)
            if not on and rows[name] then rows[name].bar.BackgroundTransparency = 1 end
        end)
        rows[name] = { button = row, value = value, bar = bar, isAction = true }
        row.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            flash(row)
            onClick(row, value)
        end)
        return row, value
    end

    -- build a group of the utility rows from S.utilDefs
    L.addUtilGroup = function(group)
        for _, def in ipairs(S.utilDefs or {}) do
            if def.group == group then
                if def.kind == "toggle" then
                    toggleRow(def.key, def.label)
                else
                    local r, v, _, b = actionRow(def.key, def.label, def.value or "GO  >")
                    rows[def.key] = { button = r, value = v, bar = b, isAction = true }
                    r.MouseButton1Click:Connect(function()
                        if clock() < suppressClickUntil then return end
                        flash(r)
                        if S.runUtil then pcall(S.runUtil, def.key, L.utilCtx) end
                    end)
                end
            end
        end
    end

    L.addV11Group = function(tabId)
        local any = false
        for _, list in ipairs({ S.v11Defs or {}, S.v11ExtraDefs or {} }) do
            for _, def in ipairs(list) do
                if def.tab == tabId and not def.existing and not rows[def.key] then
                    if not any then
                        sectionTitle("V11  F E A T U R E S")
                        any = true
                    end
                    if def.kind == "toggle" then
                        toggleRow(def.key, def.label)
                    elseif def.kind == "cycle" then
                        cycleAction(def.key, def.label, def.key, def.values or { "A", "B" }, "  >")
                    else
                        local defKey = def.key
                        local r, v, _, b = actionRow(def.key, def.label, "GO  >")
                        rows[def.key] = { button = r, value = v, bar = b, isAction = true }
                        r.MouseButton1Click:Connect(function()
                            if clock() < suppressClickUntil then return end
                            flash(r)
                            if S.runV11 then pcall(S.runV11, defKey, L.utilCtx) end
                        end)
                    end
                end
            end
        end
    end

    L.addV12Group = function(tabId)
        local any = false
        for _, list in ipairs({ S.v12Defs or {}, S.v12ExtraDefs or {} }) do
            for _, def in ipairs(list) do
                if def.tab == tabId and not rows[def.key] then
                    if not any then
                        sectionTitle("V12  F E A T U R E S")
                        any = true
                    end
                    if def.kind == "toggle" then
                        toggleRow(def.key, def.label)
                    elseif def.kind == "cycle" then
                        local defKey, defLabel = def.key, def.label
                        local defValues, defFmt = def.values or { "A", "B" }, def.fmt
                        local r, v, _, b = actionRow(defKey, defLabel, "")
                        local function paint()
                            v.Text = defFmt and defFmt(S[defKey]) or (tostring(S[defKey]) .. "  >")
                        end
                        paint()
                        rows[defKey] = { button = r, value = v, bar = b, isAction = true }
                        r.MouseButton1Click:Connect(function()
                            if clock() < suppressClickUntil then return end
                            local cur = S[defKey]
                            local idx = 1
                            for i, val in ipairs(defValues) do if val == cur then idx = i end end
                            S[defKey] = defValues[idx % #defValues + 1]
                            paint()
                            flash(r)
                            refresh()
                            if S.saveRuntime then pcall(S.saveRuntime) end
                        end)
                    else
                        local defKey, defLabel = def.key, def.label
                        local r, v, _, b = actionRow(defKey, defLabel, "GO  >")
                        rows[defKey] = { button = r, value = v, bar = b, isAction = true }
                        r.MouseButton1Click:Connect(function()
                            if clock() < suppressClickUntil then return end
                            flash(r)
                            if S.runV12 then pcall(S.runV12, defKey, L.utilCtx) end
                        end)
                    end
                end
            end
        end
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
    toggleRow("autoUnstuck", "Auto Unstuck / Anti Void")
    cycleAction("unstuckDelay", "Unstuck Delay", "unstuckDelay", { 1, 2, 3, 5, 8 }, "s")
    toggleRow("multiTarget", "Multi-Target Farm")
    cycleAction("multiTargetRadius", "Multi Radius", "multiTargetRadius", { 40, 60, 80, 120, 160 }, "")
    toggleRow("autoCombat", "Auto Enable Combat (Farm/PVP)")
    toggleRow("gatherMobs", "Gather Quest Mobs (Farm)")
    cycleAction("gatherRadius", "Gather Radius", "gatherRadius", { 80, 120, 150, 220, 320 }, "")
    cycleAction("gatherSpeed", "Gather Speed", "gatherSpeed", { 60, 100, 140, 200, 300 }, "")
    cycleAction("gatherHeight", "Gather Safe Height", "gatherHeight", { 12, 18, 24, 32, 40 }, "")
    toggleRow("bossTimer", "Boss Respawn Timer")
    cycleAction("bossRespawnSec", "Boss Respawn Time", "bossRespawnSec", { 60, 90, 120, 180, 300 }, "s")
    overlayAction("statsOpen", "Farm Statistics", "OPEN  >", function()
        showListOverlay("stats")
    end)
    L.addV11Group("farm")
    L.addV12Group("farm")
    endTab()

    -- QUEST
    beginTab("quest")
    sectionTitle("Q U E S T")
    toggleRow("smartQuest", "Smart Quest")
    toggleRow("remoteQuest", "Remote Quest Accept")
    local abandonRow, abandonValue, _, abandonBar = actionRow("abandonQuest", "Abandon Current Quest", "GO  >", function(r, on)
        if not on and rows.abandonQuest then rows.abandonQuest.bar.BackgroundTransparency = 1 end
    end)
    rows.abandonQuest = { button = abandonRow, value = abandonValue, bar = abandonBar, isAction = true }
    abandonRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(abandonRow)
        local okA, res = quietInvoke("AbandonQuest")
        S.status = okA and tr("Quest abandoned (%s)", tostring(res)) or tr("Abandon failed")
        refresh()
    end)
    L.addV11Group("quest")
    endTab()

    -- PVP
    beginTab("pvp")
    sectionTitle("C O M B A T")
    toggleRow("ultraKillAura", "Ultra Kill Aura (Auto Combat)")
    toggleRow("ultraFastAttack", "Ultra Fast Attack (200/s)")
    toggleRow("killAura", "Kill Aura (Nearby)")
    toggleRow("superAttack", "Super Attack (Ultra Fast)")
    toggleRow("fastAttack", "Fast Attack (No Cooldown)")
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
    toggleRow("autoDodge", "Auto Dodge (Evade)")
    toggleRow("aimPredictOn", "Aim Prediction")
    cycleAction("aimPredict", "Prediction Strength", "aimPredict", { 0.05, 0.1, 0.2, 0.3, 0.5 }, "s")
    toggleRow("aimFovOn", "FOV Circle")
    cycleAction("aimFovSize", "FOV Size", "aimFovSize", { 120, 180, 220, 300, 400 }, "")
    cycleAction("aimSmooth", "Aim Smoothing", "aimSmooth", { 0, 0.2, 0.35, 0.5, 0.7 }, "")
    cycleAction("aimMaxAngle", "Aim Max Angle", "aimMaxAngle", { 30, 60, 90, 120, 180, 359 }, "°")
    cycleAction("comboPreset", "Combo Preset", "comboPreset", { 1, 2, 3, 4 }, "")
    cycleAction("comboDelay", "Combo Delay", "comboDelay", { 0.08, 0.12, 0.15, 0.2, 0.3 }, "s")
    overlayAction("editCombo", "Edit Combo Keys", "EDIT  >", function(row, value)
        if type(showPrompt) ~= "function" then return end
        showPrompt(tr("Edit Combo Keys"), tostring(S.customCombo or "Z,X,C,V"), function(text)
            local parsed = parseComboKeys(text)
            S.customCombo = table.concat(parsed, ",")
            S.comboPreset = 4
            S.status = tr("Combo keys saved: %s", S.customCombo)
            refresh()
        end)
    end)
    toggleRow("targetIgnoreTeam", "Ignore Team")
    toggleRow("targetIgnoreSafe", "Ignore Safe Zone")
    cycleAction("targetPriority", "Target Priority", "targetPriority", { "nearest", "lowhp", "bounty" }, "")
    overlayAction("addWhite", "Whitelist Player (Add)", "ADD  >", function()
        showListOverlay("white")
    end)
    overlayAction("addBlack", "Blacklist Player (Add)", "ADD  >", function()
        showListOverlay("black")
    end)
    overlayAction("clearTargets", "Clear Target Lists", "CLEAR  >", function()
        S.targetWhitelist = {}
        S.targetBlacklist = {}
        S.status = tr("Target lists cleared")
        refresh()
        if S.saveRuntime then pcall(S.saveRuntime) end
    end)
    cursor = cursor + 3

    sectionTitle("H I T B O X")
    toggleRow("hitboxExpand", "Hitbox Expander")
    toggleRow("hitboxSuper", "Hitbox Super (Mega)")
    cycleAction("hitboxSuperSize", "Hitbox Super Size", "hitboxSuperSize", { 60, 90, 120, 160 }, "")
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
        stopKillPlayer(tr("Kill Player stopped"))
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
    L.addV11Group("pvp")
    endTab()

    -- ESP
    beginTab("esp")
    sectionTitle("E S P")
    toggleRow("espFruit", "ESP Fruit")
    toggleRow("espPlayer", "ESP Player")
    toggleRow("espNpc", "ESP NPC / Enemy")
    toggleRow("espChest", "ESP Chest")
    toggleRow("espTracer", "ESP Tracer")
    toggleRow("fruitAlert", "Fruit Alert")
    overlayAction("fruitLog", "Fruit Alert Log", "OPEN  >", function()
        if S.fruitAlert then fruitAlertPrimed = true end
        showListOverlay("fruitlog")
    end)
    L.addV11Group("esp")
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
    toggleRow("clickTp", "Click TP (Tap World)")
    overlayAction("saveWp", "Save Waypoint", "SAVE  >", function()
        if type(showPrompt) ~= "function" then return end
        local root = getRoot()
        if not root then S.status = tr("Teleport: no character"); return end
        local suggested = "WP " .. tostring(#(S.waypoints or {}) + 1)
        showPrompt(tr("Save Waypoint"), suggested, function(text)
            local name = tostring(text or ""):match("^%s*(.-)%s*$")
            if name == "" then name = suggested end
            local pos = root.Position
            local list = S.waypoints or {}
            local found = false
            for _, wp in ipairs(list) do
                if wp.name == name then wp.x, wp.y, wp.z = pos.X, pos.Y, pos.Z; found = true; break end
            end
            if not found then table.insert(list, { name = name, x = pos.X, y = pos.Y, z = pos.Z }) end
            S.waypoints = list
            if persistWaypoints then pcall(persistWaypoints) end
            S.status = tr("Waypoint saved: %s", name)
            refresh()
        end)
    end)
    overlayAction("wpList", "Waypoint List", "OPEN  >", function()
        showListOverlay("waypoints")
    end)
    L.addV11Group("tp")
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
    L.addV11Group("char")
    endTab()

    -- WORLD
    beginTab("world")
    sectionTitle("W O R L D")
    toggleRow("fullbright", "Fullbright")
    toggleRow("noFog", "No Fog")
    toggleRow("lowGraphics", "Low Graphics (FPS)")
    toggleRow("lowFx", "Low FX (Auto FPS)")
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
    cursor = cursor + 3
    sectionTitle("W E B   &   S E A R C H")
    L.addUtilGroup("web")
    cursor = cursor + 3
    sectionTitle("H U D   &   D I S P L A Y")
    L.addUtilGroup("display")
    L.addV11Group("world")
    L.addV12Group("world")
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
        S.status = tr("Rejoining server...")
        pcall(function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
    local hopRow, hopValue, _, hopBar = actionRow("serverHop", "Server Hop (Random)", "GO  >", function(r, on)
        if not on and rows.serverHop then rows.serverHop.bar.BackgroundTransparency = 1 end
    end)
    rows.serverHop = { button = hopRow, value = hopValue, bar = hopBar, isAction = true }
    hopRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(hopRow)
        serverHop()
    end)
    cursor = cursor + 3
    sectionTitle("S Y S T E M")
    do
    local langRow, langValue, _, langBar = actionRow("language", "Language", "VI  >", function(r, on)
        if not on and rows.language then rows.language.bar.BackgroundTransparency = 1 end
    end)
    rows.language = { button = langRow, value = langValue, bar = langBar, isAction = true }
    langRow.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.lang = (S.lang == "vi") and "en" or "vi"
        flash(langRow)
        refresh()
        if S.saveRuntime then pcall(S.saveRuntime) end
    end)
    end
    overlayAction("profileName", "Config Profile", "DEFAULT  >", function()
        if type(showPrompt) ~= "function" then return end
        showPrompt(tr("Config Profile"), tostring(S.profile or "DEFAULT"), function(text)
            local name = tostring(text or ""):match("^%s*(.-)%s*$")
            if name ~= "" then S.profile = name end
            refresh()
            if S.saveRuntime then pcall(S.saveRuntime) end
        end)
    end)
    overlayAction("saveProfile", "Save Profile", "SAVE  >", function()
        pcall(function() if S.saveProfile then S.saveProfile() end end)
        refresh()
    end)
    overlayAction("loadProfile", "Load Profile", "LOAD  >", function()
        pcall(function() if S.loadProfile then S.loadProfile() end end)
        refresh()
    end)
    overlayAction("searchOpen", "Feature Search", "OPEN  >", function()
        if type(showPrompt) ~= "function" then return end
        showPrompt(tr("Search Features"), "", function(text)
            showSearch(text)
        end)
    end)
    overlayAction("diagOpen", "Capability Diagnostics", "OPEN  >", function()
        showListOverlay("diagnostics")
    end)
    overlayAction("hotkeysInfo", "Hotkeys Info", "OPEN  >", function()
        showListOverlay("hotkeys")
    end)
    overlayAction("panicHide", "Panic Hide", "PANIC  >", function()
        pcall(function() if S.panicAction then S.panicAction() end end)
    end)
    cursor = cursor + 3
    sectionTitle("S H A R E   &   C O P Y")
    L.addUtilGroup("share")
    cursor = cursor + 3
    sectionTitle("T O O L S   &   I N F O")
    L.addUtilGroup("tools")
    cursor = cursor + 3
    sectionTitle("C H A R   &   T P")
    L.addUtilGroup("char")
    L.addV11Group("system")
    L.addV12Group("system")
    endTab()

    -- ------------------------------------------------------------------
    -- Shared popup list box (targets / stats / waypoints / diagnostics / search)
    -- ------------------------------------------------------------------
    local listMode = nil
    local ovState = { wpDelete = false, wpSortDist = false, searchResults = {}, pickPlayers = {} }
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
        Position = UDim2.new(1, -92, 0, 7),
        Size = UDim2.fromOffset(48, 22),
        BackgroundColor3 = C.rowOff,
        BorderSizePixel = 0,
        Text = "TYPE",
        Font = FONT_MONO,
        TextSize = 7,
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
        local items = {}
        local clickable = true
        listNextBtn.Visible = false
        listRefreshBtn.Text = tr("REFRESH LIST")
        if listMode == "kill" then
            listTitle.Text = tr("KILL PLAYER LIST")
            listSub.Text = tr("Tap a player to teleport + attack continuously")
            for _, row in ipairs(killList) do
                items[#items + 1] = { text = string.format("%s  HP %d  [%dm]", trimName(row.name, 14), math.floor(row.hp), math.floor(row.dist or 0)) }
            end
        elseif listMode == "tele" then
            listTitle.Text = string.upper(S.teleMode) .. " " .. tr("TELEPORT LIST")
            listSub.Text = tr("Tap a target to teleport")
            listNextBtn.Visible = true
            listNextBtn.Text = tr("TYPE")
            for _, row in ipairs(teleList) do
                items[#items + 1] = { text = string.format("%s  [%dm]", trimName(row.name, 20), math.floor(row.dist or 0)) }
            end
        elseif listMode == "white" or listMode == "black" then
            local isWhite = listMode == "white"
            listTitle.Text = isWhite and tr("Whitelist Player (Add)") or tr("Blacklist Player (Add)")
            listSub.Text = tr("Tap a player to select")
            for _, row in ipairs(ovState.pickPlayers) do
                local mark = ""
                if isWhite and S.targetWhitelist and S.targetWhitelist[string.lower(row.name)] then mark = "  [WL]" end
                if (not isWhite) and S.targetBlacklist and S.targetBlacklist[string.lower(row.name)] then mark = "  [BL]" end
                items[#items + 1] = { text = string.format("%s  HP %d  [%dm]%s", trimName(row.name, 14), math.floor(row.hp), math.floor(row.dist or 0), mark) }
            end
        elseif listMode == "stats" then
            local st = S.stats or {}
            local elapsed = math.max(0, clock() - (tonumber(st.startedAt) or clock()))
            local mins = elapsed / 60
            local rate = mins > 0.05 and ((tonumber(st.kills) or 0) / mins) or 0
            local mm = math.floor(elapsed / 60)
            local ss = math.floor(elapsed % 60)
            listTitle.Text = tr("FARM STATS")
            listSub.Text = tr("Tap a target to select")
            local lines = {
                string.format("%s: %d", tr("stats.kills"), math.floor(tonumber(st.kills) or 0)),
                string.format("%s: %d", tr("stats.quests"), math.floor(tonumber(st.quests) or 0)),
                string.format("%s: %02d:%02d", tr("stats.time"), mm, ss),
                string.format("%s: %.1f", tr("stats.rate"), rate),
                string.format("%s: %s", tr("stats.profile"), tostring(S.profile or "DEFAULT")),
                string.format("%s: %d", tr("stats.fps"), math.floor(tonumber(fpsEstimate) or 0)),
                string.format("Sea: %d   Level: %s", tonumber(S.sea) or 0, tostring(S.level or "?")),
                string.format("Farm: %s   Quest: %s", S.autoFarm and tr("ON") or tr("OFF"), tostring(S.lastQuestResult or "-")),
            }
            for _, line in ipairs(lines) do items[#items + 1] = { text = line, good = true } end
            clickable = false
            listRefreshBtn.Text = tr("Reset Statistics")
        elseif listMode == "fruitlog" then
            listTitle.Text = tr("FRUIT ALERT LOG")
            listSub.Text = tr("Tap a target to select")
            local now = clock()
            for _, row in ipairs(fruitAlertHistory or {}) do
                items[#items + 1] = { text = string.format("%s  (%ds)", trimName(row.name, 24), math.floor(math.max(0, now - (row.at or now)))), good = true }
            end
            if #items == 0 then items[1] = { text = "—", good = false } end
            clickable = false
        elseif listMode == "waypoints" then
            listTitle.Text = tr("WAYPOINT LIST")
            listSub.Text = tr("Tap to teleport / toggle delete")
            listNextBtn.Visible = true
            listNextBtn.Text = ovState.wpDelete and tr("DELETE: ON") or tr("DELETE: OFF")
            listRefreshBtn.Text = ovState.wpSortDist and tr("SORT: DIST") or tr("SORT: NAME")
            local root = getRoot()
            local myPos = root and root.Position or Vector3.new(0, 0, 0)
            local list = {}
            for _, wp in ipairs(S.waypoints or {}) do
                local pos = Vector3.new(tonumber(wp.x) or 0, tonumber(wp.y) or 0, tonumber(wp.z) or 0)
                list[#list + 1] = { name = wp.name, x = wp.x, y = wp.y, z = wp.z, dist = (pos - myPos).Magnitude }
            end
            if ovState.wpSortDist then
                table.sort(list, function(a, b) return a.dist < b.dist end)
            else
                table.sort(list, function(a, b) return string.lower(tostring(a.name)) < string.lower(tostring(b.name)) end)
            end
            for _, row in ipairs(list) do
                items[#items + 1] = { text = string.format("%s  [%dm]", trimName(row.name, 20), math.floor(row.dist or 0)) }
            end
            if #items == 0 then items[1] = { text = "—", good = false } end
        elseif listMode == "diagnostics" then
            listTitle.Text = tr("DIAGNOSTICS")
            listSub.Text = tr("Tap a target to select")
            for _, row in ipairs(S.diagLines()) do
                items[#items + 1] = { text = row.text, good = row.good }
            end
            clickable = false
            listRefreshBtn.Text = tr("REFRESH LIST")
        elseif listMode == "search" then
            listTitle.Text = tr("SEARCH FEATURES")
            listSub.Text = tr("Tap a target to select")
            for _, entry in ipairs(ovState.searchResults) do
                local scope = string.upper(tostring(entry.tab or ""))
                items[#items + 1] = { text = string.format("[%s] %s", scope, tr(entry.label)), good = true }
            end
            if #items == 0 then items[1] = { text = tr("Search: no match"), good = false } end
            clickable = false
        elseif listMode == "hotkeys" then
            listTitle.Text = tr("Hotkeys Info")
            listSub.Text = tr("Tap a target to select")
            local lines = {
                "RightCtrl  : Open / Close panel",
                "RightShift : Panic Hide / Restore",
                "Click TP   : Tap world to move",
                "Panic      : stops actions + hides UI",
                "Scroll     : drag body or use ^ / v",
            }
            for _, line in ipairs(lines) do items[#items + 1] = { text = line, good = true } end
            clickable = false
        elseif listMode == "about" then
            listTitle.Text = tr("ABOUT SCRIPT")
            listSub.Text = tr("Version & information")
            local lines = {
                "RYAN MODS — Blox Fruits Hub",
                "Version: v12",
                "Repo: github.com/hiliuq/ryan-mods-bloxfruits",
                "Loader: blox_fruits_ryan.lua?v=12",
                "200 features + Fruit Rain + Web Renderer",
                "Private gallery ???1 (18+, password gated)",
                "Client-side only; use at your own risk",
            }
            for _, line in ipairs(lines) do items[#items + 1] = { text = line, good = true } end
            clickable = false
        elseif listMode == "server" then
            listTitle.Text = tr("SERVER INFO")
            listSub.Text = tr("Version & information")
            local jobId, placeId, players, uptime, ping = "?", "?", 0, 0, "?"
            pcall(function() jobId = tostring(game.JobId or "?") end)
            pcall(function() placeId = tostring(game.PlaceId or "?") end)
            pcall(function() players = #Players:GetPlayers() end)
            pcall(function() uptime = tonumber(Workspace.DistributedGameTime) or 0 end)
            pcall(function()
                local stats = game:GetService("Stats")
                ping = tostring(math.floor(tonumber(stats.Network.ServerStatsItem["Data Ping"]:GetValue()) or 0)) .. "ms"
            end)
            local lines = {
                "Place ID: " .. placeId,
                "Job ID: " .. string.sub(jobId, 1, 22),
                "Players: " .. tostring(players),
                "Ping: " .. ping,
                string.format("Uptime: %02d:%02d", math.floor(uptime / 60), math.floor(uptime % 60)),
                "Sea: " .. tostring(S.sea or "?"),
                "FPS: " .. tostring(math.floor(tonumber(fpsEstimate) or 0)),
                "Profile: " .. tostring(S.profile or "DEFAULT"),
            }
            for _, line in ipairs(lines) do items[#items + 1] = { text = line, good = true } end
            clickable = false
            listRefreshBtn.Text = tr("REFRESH LIST")
        else
            listTitle.Text = tr("TARGET LIST")
            listSub.Text = tr("Tap a target to select")
        end

        for i = 1, 8 do
            local entry = listEntries[i]
            local item = items[i]
            if item then
                entry.lbl.Text = item.text
                if item.good == true then
                    entry.lbl.TextColor3 = C.text1
                elseif item.good == false and not clickable then
                    entry.lbl.TextColor3 = C.text8
                else
                    entry.lbl.TextColor3 = C.text1
                end
                entry.button.BackgroundTransparency = 0.05
                entry.button.AutoButtonColor = clickable
            else
                entry.lbl.Text = "—"
                entry.lbl.TextColor3 = C.text8
                entry.button.BackgroundTransparency = 0.35
            end
        end
    end

    closeListOverlay = function()
        listMode = nil
        listOverlay.Visible = false
        L.modalOpen = (L.webHub and L.webHub.Visible == true) or false
    end

    showListOverlay = function(mode)
        listMode = mode
        if mode == "kill" then
            killList = collectKillPlayers()
        elseif mode == "tele" then
            teleList = collectTeleTargets(S.teleMode)
        elseif mode == "white" or mode == "black" then
            ovState.pickPlayers = S.collectSelectablePlayers()
        elseif mode == "waypoints" then
            ovState.wpDelete = false
        end
        updateListOverlay()
        listOverlay.Visible = true
        L.modalOpen = true
    end

    showSearch = function(query)
        local q = string.lower(tostring(query or ""):match("^%s*(.-)%s*$") or "")
        ovState.searchResults = {}
        for _, entry in ipairs(rowCatalog) do
            local hay = string.lower(tostring(entry.label or "") .. " " .. tostring(entry.key or "") .. " " .. tostring(entry.tab or ""))
            local vi = I18N_VI[entry.label]
            if vi then hay = hay .. " " .. string.lower(vi) end
            if q == "" or string.find(hay, q, 1, true) then
                ovState.searchResults[#ovState.searchResults + 1] = entry
                if #ovState.searchResults >= 8 then break end
            end
        end
        listMode = "search"
        updateListOverlay()
        listOverlay.Visible = true
        L.modalOpen = true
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
                if not entry then S.status = tr("Kill Player: slot empty"); return end
                if startKillPlayer(entry.player) then closeListOverlay() end
            elseif listMode == "tele" then
                local entry = teleList[i]
                if not entry then S.status = tr("Teleport list: slot empty"); return end
                closeListOverlay()
                teleportToEntry(entry)
            elseif listMode == "white" or listMode == "black" then
                local entry = ovState.pickPlayers[i]
                if not entry then return end
                local key = string.lower(tostring(entry.name))
                if listMode == "white" then
                    S.targetWhitelist = S.targetWhitelist or {}
                    S.targetWhitelist[key] = true
                    if S.targetBlacklist then S.targetBlacklist[key] = nil end
                    S.status = tr("Target added to whitelist: %s", entry.name)
                else
                    S.targetBlacklist = S.targetBlacklist or {}
                    S.targetBlacklist[key] = true
                    if S.targetWhitelist then S.targetWhitelist[key] = nil end
                    S.status = tr("Target added to blacklist: %s", entry.name)
                end
                if S.saveRuntime then pcall(S.saveRuntime) end
                updateListOverlay()
                refresh()
            elseif listMode == "waypoints" then
                local list = {}
                local root = getRoot()
                local myPos = root and root.Position or Vector3.new(0, 0, 0)
                for _, wp in ipairs(S.waypoints or {}) do
                    local pos = Vector3.new(tonumber(wp.x) or 0, tonumber(wp.y) or 0, tonumber(wp.z) or 0)
                    list[#list + 1] = { wp = wp, name = wp.name, dist = (pos - myPos).Magnitude }
                end
                if ovState.wpSortDist then
                    table.sort(list, function(a, b) return a.dist < b.dist end)
                else
                    table.sort(list, function(a, b) return string.lower(tostring(a.name)) < string.lower(tostring(b.name)) end)
                end
                local row = list[i]
                if not row then return end
                if ovState.wpDelete then
                    for idx, wp in ipairs(S.waypoints or {}) do
                        if wp == row.wp then table.remove(S.waypoints, idx); break end
                    end
                    if persistWaypoints then pcall(persistWaypoints) end
                    S.status = tr("Waypoint removed: %s", row.name)
                    updateListOverlay()
                else
                    local root2 = getRoot()
                    if not root2 then S.status = tr("Teleport: no character"); return end
                    local dest = Vector3.new(tonumber(row.wp.x) or 0, tonumber(row.wp.y) or 0, tonumber(row.wp.z) or 0) + Vector3.new(0, 3, 0)
                    placeRoot(root2, dest)
                    S.status = tr("Teleport -> %s", tostring(row.name))
                    closeListOverlay()
                end
            elseif listMode == "search" then
                local entry = ovState.searchResults[i]
                if not entry then return end
                closeListOverlay()
                if entry.tab then pcall(switchTab, entry.tab) end
                if entry.isToggle and type(entry.activate) == "function" then
                    entry.activate()
                elseif entry.row then
                    flash(entry.row)
                end
            end
        end)
    end
    listNextBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        if listMode == "tele" then
            local order = { "player", "npc", "fruit", "island" }
            local idx = 1
            for i, v in ipairs(order) do if v == S.teleMode then idx = i end end
            S.teleMode = order[idx % #order + 1]
            teleList = collectTeleTargets(S.teleMode)
            updateListOverlay()
        elseif listMode == "waypoints" then
            ovState.wpDelete = not ovState.wpDelete
            updateListOverlay()
        end
    end)
    listRefreshBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        if listMode == "kill" then
            killList = collectKillPlayers()
            updateListOverlay()
        elseif listMode == "tele" then
            teleList = collectTeleTargets(S.teleMode)
            updateListOverlay()
        elseif listMode == "white" or listMode == "black" then
            ovState.pickPlayers = S.collectSelectablePlayers()
            updateListOverlay()
        elseif listMode == "stats" then
            S.stats = { kills = 0, quests = 0, startedAt = clock(), lastKillAt = 0 }
            S.status = tr("Statistics reset")
            updateListOverlay()
            refresh()
        elseif listMode == "waypoints" then
            ovState.wpSortDist = not ovState.wpSortDist
            updateListOverlay()
        elseif listMode == "diagnostics" or listMode == "fruitlog" then
            updateListOverlay()
        elseif listMode == "about" or listMode == "server" then
            updateListOverlay()
        elseif listMode == "search" then
            updateListOverlay()
        end
    end)
    listCloseBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        closeListOverlay()
    end)

    -- ------------------------------------------------------------------
    -- Text prompt overlay (search / profile name / combo keys / waypoint)
    -- ------------------------------------------------------------------
    do
    local promptCallback = nil
    local promptOverlay = make("Frame", {
        Name = "PromptOverlay",
        Position = UDim2.fromOffset(24, math.floor(L.listOverlayH * 0.26)),
        Size = UDim2.fromOffset(L.PANEL_W - 48, 128),
        BackgroundColor3 = C.surface1,
        BackgroundTransparency = 0.01,
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 80,
    }, panel)
    round(promptOverlay, 5)
    stroke(promptOverlay, C.accent, 0.4, 1.2)
    local promptTitle = make("TextLabel", {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 18),
        BackgroundTransparency = 1,
        Text = "",
        Font = FONT_MONO,
        TextSize = 11,
        TextColor3 = C.text1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 82,
    }, promptOverlay)
    local promptBox = make("TextBox", {
        Position = UDim2.fromOffset(12, 34),
        Size = UDim2.new(1, -24, 0, 32),
        BackgroundColor3 = C.rowOff,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = tr("Type a feature name..."),
        Font = FONT_MONO,
        TextSize = 12,
        TextColor3 = C.text1,
        PlaceholderColor3 = C.text6,
        ClearTextOnFocus = false,
        ZIndex = 82,
    }, promptOverlay)
    round(promptBox, 3)
    stroke(promptBox, C.line2, 0.2, 1)
    local promptOk = make("TextButton", {
        Position = UDim2.fromOffset(12, 78),
        Size = UDim2.new(0.5, -16, 0, 28),
        BackgroundColor3 = C.rowOn,
        BorderSizePixel = 0,
        Text = "OK",
        Font = FONT_MONO,
        TextSize = 10,
        TextColor3 = C.accent,
        AutoButtonColor = false,
        ZIndex = 82,
    }, promptOverlay)
    round(promptOk, 3)
    stroke(promptOk, C.accent, 0.5, 1)
    local promptCancel = make("TextButton", {
        Position = UDim2.new(0.5, 4, 0, 78),
        Size = UDim2.new(0.5, -16, 0, 28),
        BackgroundColor3 = C.rowOff,
        BorderSizePixel = 0,
        Text = "CANCEL",
        Font = FONT_MONO,
        TextSize = 10,
        TextColor3 = C.text3,
        AutoButtonColor = false,
        ZIndex = 82,
    }, promptOverlay)
    round(promptCancel, 3)
    stroke(promptCancel, C.line2, 0.35, 1)

    local function closePrompt()
        promptOverlay.Visible = false
        promptCallback = nil
        L.modalOpen = (listOverlay and listOverlay.Visible == true) or (L.webHub and L.webHub.Visible == true)
    end

    showPrompt = function(title, defaultText, callback)
        promptTitle.Text = tostring(title or "")
        promptBox.Text = tostring(defaultText or "")
        promptCallback = callback
        promptOverlay.Visible = true
        L.modalOpen = true
        pcall(function() promptBox:CaptureFocus() end)
    end
    promptOk.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        local text = tostring(promptBox.Text or "")
        local cb = promptCallback
        closePrompt()
        if cb then pcall(cb, text) end
    end)
    promptCancel.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        closePrompt()
    end)
    promptBox.FocusLost:Connect(function(enterPressed)
        if enterPressed and promptOverlay.Visible then
            local text = tostring(promptBox.Text or "")
            local cb = promptCallback
            closePrompt()
            if cb then pcall(cb, text) end
        end
    end)
    closeSearch = closePrompt
    end

    -- ------------------------------------------------------------------
    -- v12: Google Hub + YouTube Hub render fetched page text and YouTube
    -- thumbnails inside a browser-style viewport. Roblox has no real webview;
    -- OPEN EXT hands the current URL to GuiService:OpenBrowserWindow (or copies
    -- the link when no browser API exists).
    -- ------------------------------------------------------------------
    do
        local webHub = make("Frame", {
            Name = "WebHub",
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.fromOffset(L.PANEL_W - 12, L.listOverlayH),
            BackgroundColor3 = C.surface1,
            BackgroundTransparency = 0.02,
            BorderSizePixel = 0,
            Active = true,
            Visible = false,
            ZIndex = 70,
        }, panel)
        round(webHub, 5)
        stroke(webHub, C.accent, 0.45, 1.2)
        local webTitle = make("TextLabel", {
            Name = "WebTitle",
            Position = UDim2.fromOffset(12, 8),
            Size = UDim2.new(1, -56, 0, 18),
            BackgroundTransparency = 1,
            Text = "GOOGLE HUB",
            Font = FONT_MONO,
            TextSize = L.compact and 10 or 11,
            TextColor3 = C.text1,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 73,
        }, webHub)
        local webSub = make("TextLabel", {
            Name = "WebUrl",
            Position = UDim2.fromOffset(12, 24),
            Size = UDim2.new(1, -24, 0, 11),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_MONO,
            TextSize = 8,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 73,
        }, webHub)
        local webClose = make("TextButton", {
            Name = "WebClose",
            Position = UDim2.new(1, -36, 0, 7),
            Size = UDim2.fromOffset(26, 22),
            BackgroundColor3 = C.rowOff,
            BorderSizePixel = 0,
            Text = "X",
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.badText,
            AutoButtonColor = false,
            ZIndex = 74,
        }, webHub)
        round(webClose, 3)
        stroke(webClose, C.line2, 0.35, 1)
        local webBox = make("TextBox", {
            Name = "WebAddress",
            Position = UDim2.fromOffset(10, 38),
            Size = UDim2.new(1, -70, 0, 26),
            BackgroundColor3 = C.rowOff,
            BorderSizePixel = 0,
            Text = "",
            PlaceholderText = tr("Search Google or type URL..."),
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.text1,
            PlaceholderColor3 = C.text6,
            ClearTextOnFocus = true,
            ZIndex = 73,
        }, webHub)
        round(webBox, 3)
        stroke(webBox, C.line2, 0.2, 1)
        local webSearch = make("TextButton", {
            Name = "WebGo",
            Position = UDim2.new(1, -56, 0, 38),
            Size = UDim2.fromOffset(46, 26),
            BackgroundColor3 = C.rowOn,
            BorderSizePixel = 0,
            Text = tr("GO"),
            Font = FONT_MONO,
            TextSize = 8,
            TextColor3 = C.accent,
            AutoButtonColor = false,
            ZIndex = 73,
        }, webHub)
        round(webSearch, 3)
        stroke(webSearch, C.accent, 0.5, 1)

        -- Browser navigation row
        local nav = {}
        local navSpecs = {
            { name = "WebBack", label = "BACK" },
            { name = "WebForward", label = "FWD" },
            { name = "WebHome", label = "HOME" },
            { name = "WebRefresh", label = "REFRESH" },
            { name = "WebSwitch", label = "SWITCH" },
            { name = "WebExt", label = "OPEN EXT" },
        }
        local navGap = 3
        local navW = math.max(34, math.floor((L.PANEL_W - 44 - navGap * (#navSpecs - 1)) / #navSpecs))
        for i, spec in ipairs(navSpecs) do
            local b = make("TextButton", {
                Name = spec.name,
                Position = UDim2.fromOffset(10 + (i - 1) * (navW + navGap), 68),
                Size = UDim2.fromOffset(navW, 22),
                BackgroundColor3 = C.rowOff,
                BackgroundTransparency = 0.05,
                BorderSizePixel = 0,
                Text = tr(spec.label),
                Font = FONT_MONO,
                TextSize = 8,
                TextColor3 = C.text3,
                AutoButtonColor = false,
                ZIndex = 73,
            }, webHub)
            round(b, 3)
            stroke(b, C.line2, 0.35, 1)
            nav[i] = b
        end

        local gap = 2
        local entryH = math.clamp(math.floor((L.listOverlayH * 0.28 - gap * 3) / 4), 16, 24)
        local quickTop = L.listOverlayH - 8 - (entryH * 4 + gap * 3)
        local viewH = math.max(70, quickTop - 102)
        L.webUI = {}
        L.webUI.view = make("Frame", {
            Name = "WebView",
            Position = UDim2.fromOffset(10, 96),
            Size = UDim2.new(1, -20, 0, viewH),
            BackgroundColor3 = C.bg,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 72,
        }, webHub)
        round(L.webUI.view, 3)
        stroke(L.webUI.view, C.line2, 0.25, 1)
        L.webUI.thumb = make("ImageLabel", {
            Name = "WebThumb",
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(96, 54),
            BackgroundColor3 = C.rowOff,
            BorderSizePixel = 0,
            Image = "",
            Visible = false,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 73,
        }, L.webUI.view)
        round(L.webUI.thumb, 3)
        L.webUI.title = make("TextLabel", {
            Name = "WebPageTitle",
            Position = UDim2.fromOffset(112, 7),
            Size = UDim2.new(1, -120, 0, 16),
            BackgroundTransparency = 1,
            Text = "READY",
            Font = FONT_MONO,
            TextSize = L.compact and 9 or 10,
            TextColor3 = C.text1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 73,
        }, L.webUI.view)
        L.webUI.meta = make("TextLabel", {
            Name = "WebPageMeta",
            Position = UDim2.fromOffset(112, 25),
            Size = UDim2.new(1, -120, 0, 28),
            BackgroundTransparency = 1,
            Text = "Tap GO to load a page",
            Font = FONT_MONO,
            TextSize = 7,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            ZIndex = 73,
        }, L.webUI.view)
        L.webUI.scroll = make("ScrollingFrame", {
            Name = "WebContentScroll",
            Position = UDim2.fromOffset(8, 66),
            Size = UDim2.new(1, -16, 1, -72),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            CanvasPosition = Vector2.new(0, 0),
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollingEnabled = true,
            ZIndex = 73,
        }, L.webUI.view)
        L.webUI.text = make("TextLabel", {
            Name = "WebContent",
            Position = UDim2.fromOffset(2, 0),
            Size = UDim2.new(1, -8, 0, 80),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_MONO,
            TextSize = L.compact and 8 or 9,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            ZIndex = 74,
        }, L.webUI.scroll)
        local webEntries = {}
        local currentItems = {}
        for i = 1, 8 do
            local col = (i - 1) % 2
            local rowIdx = math.floor((i - 1) / 2)
            local cellW = math.floor((L.PANEL_W - 32 - gap) / 2)
            local btn = make("TextButton", {
                Name = "WebEntry" .. i,
                Position = UDim2.fromOffset(10 + col * (cellW + gap), quickTop + rowIdx * (entryH + gap)),
                Size = UDim2.fromOffset(cellW, entryH),
                BackgroundColor3 = C.rowOff,
                BackgroundTransparency = 0.05,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 72,
            }, webHub)
            round(btn, 3)
            stroke(btn, C.line2, 0.45, 1)
            local lbl = make("TextLabel", {
                Position = UDim2.fromOffset(6, 0),
                Size = UDim2.new(1, -12, 1, 0),
                BackgroundTransparency = 1,
                Text = "—",
                Font = FONT_MONO,
                TextSize = L.compact and 7 or 8,
                TextColor3 = C.text3,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 73,
            }, btn)
            webEntries[i] = { button = btn, lbl = lbl }
        end
        local modal = (S.webHubMode == "google") and "google" or "youtube"
        local trimQ
        local function loadWebPage(url)
            local page
            if S.v12Web and type(S.v12Web.load) == "function" then
                local okP, out = pcall(S.v12Web.load, url, modal)
                if okP and type(out) == "table" then page = out end
            end
            if not page then
                page = { ok = false, title = "UNAVAILABLE", kind = "offline",
                    text = "Page renderer unavailable.\nTap OPEN EXT to open in browser.", thumb = "" }
            end
            L.webUI.title.Text = trimQ(tostring(page.title or "PAGE"), 46)
            L.webUI.meta.Text = (page.ok and "LOADED" or "OFFLINE") .. "  //  " .. tostring(page.kind or "web")
                .. "\n" .. trimQ(url, 56)
            if type(page.thumb) == "string" and #page.thumb > 0 then
                L.webUI.thumb.Image = page.thumb
                L.webUI.thumb.Visible = true
            else
                L.webUI.thumb.Image = ""
                L.webUI.thumb.Visible = false
            end
            local text = tostring(page.text or "")
            L.webUI.text.Text = text
            local _, nl = string.gsub(text, "\n", "\n")
            local contentH = math.max(80, (nl + 1) * (L.compact and 11 or 13) + 8)
            L.webUI.text.Size = UDim2.new(1, -8, 0, contentH)
            L.webUI.scroll.CanvasSize = UDim2.new(0, 0, 0, contentH)
            L.webUI.scroll.CanvasPosition = Vector2.new(0, 0)
            S.status = page.ok and tr("V12: page loaded") or tr("V12: page fetch failed")
            if type(refresh) == "function" then pcall(refresh) end
        end

        local QUICK = {
            youtube = {
                { label = "HOME", url = "https://www.youtube.com/" },
                { label = "TRENDING", url = "https://www.youtube.com/feed/trending" },
                { label = "MUSIC", url = "https://music.youtube.com/" },
                { label = "LIVE", url = "https://www.youtube.com/results?search_query=live" },
                { label = "GAMING", url = "https://www.youtube.com/results?search_query=blox+fruits" },
                { label = "CLEAR HISTORY", action = "clear" },
            },
            google = {
                { label = "GOOGLE HOME", url = "https://www.google.com/" },
                { label = "IMAGES", url = "https://images.google.com/" },
                { label = "MAPS", url = "https://maps.google.com/" },
                { label = "TRANSLATE", url = "https://translate.google.com/" },
                { label = "NEWS", url = "https://news.google.com/" },
                { label = "CLEAR HISTORY", action = "clear" },
            },
        }
        local function homeUrl(m)
            return m == "youtube" and "https://www.youtube.com/" or "https://www.google.com/"
        end
        local function navState(m)
            S.webNav = S.webNav or {}
            local st = S.webNav[m]
            if type(st) ~= "table" then st = { stack = {}, idx = 0 }; S.webNav[m] = st end
            if type(st.stack) ~= "table" then st.stack = {} end
            if #st.stack == 0 then st.stack[1] = homeUrl(m); st.idx = 1 end
            if type(st.idx) ~= "number" or st.idx < 1 or st.idx > #st.stack then st.idx = #st.stack end
            return st
        end
        local function currentUrl(m)
            local st = navState(m)
            return st.stack[st.idx] or homeUrl(m)
        end
        trimQ = function(q, n)
            local str = tostring(q or "")
            if #str > n then return string.sub(str, 1, n - 1) .. "…" end
            return str
        end
        local function renderNav()
            local st = navState(modal)
            local url = currentUrl(modal)
            webTitle.Text = modal == "youtube" and "YOUTUBE HUB" or "GOOGLE HUB"
            webSub.Text = trimQ(url, 46)
            webBox.PlaceholderText = modal == "youtube" and tr("Search YouTube or paste link...") or tr("Search Google or type URL...")
            webBox.Text = url
            nav[1].BackgroundTransparency = (st.idx <= 1) and 0.4 or 0.05
            nav[2].BackgroundTransparency = (st.idx >= #st.stack) and 0.4 or 0.05
        end
        local function refreshWebEntries()
            local out = {}
            for _, row in ipairs(S.webHistory or {}) do
                if row.mode == modal then
                    local enc = (S.urlEncode or tostring)(row.q)
                    local u = modal == "youtube" and ("https://www.youtube.com/results?search_query=" .. enc)
                        or ("https://www.google.com/search?q=" .. enc)
                    out[#out + 1] = { text = "H: " .. trimQ(row.q, 30), url = u }
                end
                if #out >= 2 then break end
            end
            for _, item in ipairs(QUICK[modal] or {}) do
                if #out >= 8 then break end
                out[#out + 1] = { text = item.label, url = item.url, action = item.action }
            end
            currentItems = out
            for i = 1, 8 do
                local item = out[i]
                local entry = webEntries[i]
                if item then
                    entry.lbl.Text = item.text
                    entry.lbl.TextColor3 = C.text1
                    entry.button.BackgroundTransparency = 0.05
                else
                    entry.lbl.Text = "—"
                    entry.lbl.TextColor3 = C.text8
                    entry.button.BackgroundTransparency = 0.35
                end
            end
        end
        local function navigate(url, push)
            if type(url) ~= "string" or url == "" then return end
            if not string.find(url, "://", 1, true) then url = "https://" .. url end
            local st = navState(modal)
            if push ~= false then
                if st.idx < #st.stack then
                    for i = #st.stack, st.idx + 1, -1 do table.remove(st.stack, i) end
                end
                if st.stack[st.idx] ~= url then
                    st.stack[#st.stack + 1] = url
                    st.idx = #st.stack
                    while #st.stack > 30 do
                        table.remove(st.stack, 1)
                        st.idx = math.max(1, st.idx - 1)
                    end
                end
            end
            renderNav()
            refreshWebEntries()
            loadWebPage(url)
        end
        local function submitBox()
            local raw = tostring(webBox.Text or ""):match("^%s*(.-)%s*$")
            if raw == "" then
                S.status = tr("Search query empty")
                return
            end
            local hasScheme = raw:match("^https?://") ~= nil
            local looksUrl = hasScheme or raw:match("^[%w%-]+%.[%w%.%-]+") ~= nil
            local url
            if looksUrl then
                url = hasScheme and raw or ("https://" .. raw)
            else
                local enc = (S.urlEncode or tostring)(raw)
                if modal == "youtube" then
                    url = "https://www.youtube.com/results?search_query=" .. enc
                else
                    url = "https://www.google.com/search?q=" .. enc
                end
                if S.addWebHistory then S.addWebHistory(modal, raw) end
                refreshWebEntries()
            end
            navigate(url)
        end
        local function historyStep(delta)
            local st = navState(modal)
            local nextIdx = st.idx + delta
            if nextIdx < 1 or nextIdx > #st.stack then return end
            st.idx = nextIdx
            local url = st.stack[st.idx]
            renderNav()
            refreshWebEntries()
            loadWebPage(url)
        end
        for i = 1, 8 do
            local idx = i
            webEntries[i].button.MouseButton1Click:Connect(function()
                if clock() < suppressClickUntil then return end
                local item = currentItems[idx]
                if not item then return end
                if item.action == "clear" then
                    local keep = {}
                    for _, row in ipairs(S.webHistory or {}) do
                        if row.mode ~= modal then keep[#keep + 1] = row end
                    end
                    S.webHistory = keep
                    S.webNav = S.webNav or {}
                    S.webNav[modal] = { stack = { homeUrl(modal) }, idx = 1 }
                    if type(S.saveRuntime) == "function" then pcall(S.saveRuntime) end
                    renderNav()
                    refreshWebEntries()
                    loadWebPage(homeUrl(modal))
                    S.status = tr("History cleared")
                    if type(refresh) == "function" then pcall(refresh) end
                    return
                end
                if item.url then navigate(item.url) end
            end)
        end
        webSearch.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            submitBox()
        end)
        nav[1].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            historyStep(-1)
        end)
        nav[2].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            historyStep(1)
        end)
        nav[3].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            navigate(homeUrl(modal))
        end)
        nav[4].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            loadWebPage(currentUrl(modal))
        end)
        nav[5].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            modal = modal == "youtube" and "google" or "youtube"
            S.webHubMode = modal
            navigate(homeUrl(modal))
        end)
        nav[6].MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            local url = currentUrl(modal)
            if S.openExternalUrl then S.openExternalUrl(url) end
        end)
        local function syncModal()
            L.modalOpen = (listOverlay and listOverlay.Visible == true)
                or (promptOverlay and promptOverlay.Visible == true)
                or (webHub and webHub.Visible == true)
        end
        webClose.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            webHub.Visible = false
            syncModal()
        end)
        webBox.FocusLost:Connect(function(enterPressed)
            if enterPressed and webHub.Visible then submitBox() end
        end)
        L.closeWebHub = function()
            webHub.Visible = false
            syncModal()
        end
        L.showWebHub = function(mode)
            modal = (mode == "google") and "google" or "youtube"
            S.webHubMode = modal
            S.webNav = S.webNav or {}
            S.webNav[modal] = { stack = { homeUrl(modal) }, idx = 1 }
            renderNav()
            refreshWebEntries()
            webHub.Visible = true
            L.modalOpen = true
            loadWebPage(homeUrl(modal))
        end
        L.webHub = webHub
    end

    -- ------------------------------------------------------------------
    -- v12: private gallery overlay (???1, password: Ryan_Mods_18+)
    -- ------------------------------------------------------------------
    do
        local galleryOverlay = make("Frame", {
            Name = "GalleryOverlay",
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.fromOffset(L.PANEL_W - 12, L.listOverlayH),
            BackgroundColor3 = C.bg,
            BackgroundTransparency = 0.01,
            BorderSizePixel = 0,
            Active = true,
            Visible = false,
            ZIndex = 90,
        }, panel)
        round(galleryOverlay, 5)
        stroke(galleryOverlay, C.accent, 0.45, 1.2)
        local gUI = {}
        L.galleryUI = gUI
        gUI.title = make("TextLabel", {
            Name = "GalleryTitle",
            Position = UDim2.fromOffset(12, 8),
            Size = UDim2.new(1, -52, 0, 18),
            BackgroundTransparency = 1,
            Text = "???1 // PRIVATE GALLERY 18+",
            Font = FONT_MONO,
            TextSize = L.compact and 10 or 11,
            TextColor3 = C.text1,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 93,
        }, galleryOverlay)
        local gClose = make("TextButton", {
            Name = "GalleryClose",
            Position = UDim2.new(1, -36, 0, 7),
            Size = UDim2.fromOffset(26, 22),
            BackgroundColor3 = C.rowOff,
            BorderSizePixel = 0,
            Text = "X",
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.badText,
            AutoButtonColor = false,
            ZIndex = 94,
        }, galleryOverlay)
        round(gClose, 3)
        stroke(gClose, C.line2, 0.35, 1)
        gUI.image = make("ImageLabel", {
            Name = "GalleryImage",
            Position = UDim2.fromOffset(12, 32),
            Size = UDim2.new(1, -24, 1, -82),
            BackgroundColor3 = C.surface1,
            BorderSizePixel = 0,
            Image = "",
            Visible = false,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 92,
        }, galleryOverlay)
        round(gUI.image, 3)
        gUI.fallback = make("TextLabel", {
            Name = "GalleryFallback",
            Position = UDim2.fromOffset(16, 36),
            Size = UDim2.new(1, -32, 1, -90),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_MONO,
            TextSize = L.compact and 8 or 9,
            TextColor3 = C.text3,
            TextWrapped = true,
            ZIndex = 93,
        }, galleryOverlay)
        local gPrev = make("TextButton", {
            Name = "GalleryPrev",
            Position = UDim2.fromOffset(12, L.listOverlayH - 40),
            Size = UDim2.new(0.5, -16, 0, 26),
            BackgroundColor3 = C.rowOff,
            BorderSizePixel = 0,
            Text = "< PREV",
            Font = FONT_MONO,
            TextSize = 9,
            TextColor3 = C.text1,
            AutoButtonColor = false,
            ZIndex = 94,
        }, galleryOverlay)
        round(gPrev, 3)
        stroke(gPrev, C.line2, 0.35, 1)
        local gNext = make("TextButton", {
            Name = "GalleryNext",
            Position = UDim2.new(0.5, 4, 0, L.listOverlayH - 40),
            Size = UDim2.new(0.5, -16, 0, 26),
            BackgroundColor3 = C.rowOn,
            BorderSizePixel = 0,
            Text = "NEXT >",
            Font = FONT_MONO,
            TextSize = 9,
            TextColor3 = C.accent,
            AutoButtonColor = false,
            ZIndex = 94,
        }, galleryOverlay)
        round(gNext, 3)
        stroke(gNext, C.accent, 0.45, 1)
        gUI.counter = make("TextLabel", {
            Name = "GalleryCounter",
            Position = UDim2.new(0, 12, 1, -66),
            Size = UDim2.new(1, -24, 0, 12),
            BackgroundTransparency = 1,
            Text = "0 / 0",
            Font = FONT_MONO,
            TextSize = 8,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 93,
        }, galleryOverlay)
        gUI.info = make("TextLabel", {
            Name = "GalleryInfo",
            Position = UDim2.new(0, 12, 1, -54),
            Size = UDim2.new(1, -24, 0, 12),
            BackgroundTransparency = 1,
            Text = "",
            Font = FONT_MONO,
            TextSize = 8,
            TextColor3 = C.text6,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 93,
        }, galleryOverlay)

        local function loadGallery(index)
            local items = (S.v12Gallery and S.v12Gallery.collect) and S.v12Gallery.collect(false) or {}
            local n = #items
            if n == 0 then
                gUI.counter.Text = "0 / 0"
                gUI.info.Text = "NO SOURCE"
                gUI.image.Visible = false
                gUI.fallback.Visible = true
                gUI.fallback.Text = "No gallery images found.\n\nDownload 45+ adult anime images to:\n/storage/emulated/0/Download/RyanModsGallery/001.jpg ...\n(or Arceus X/Delta Workspace/RyanModsGallery).\n\nThe gallery also tries the Danbooru adult API at runtime when the executor allows HTTP + getcustomasset."
                return
            end
            local idx = ((tonumber(index) or 1) - 1) % n + 1
            local item, realIdx = S.v12Gallery.get(idx)
            S.galleryIndex = realIdx
            gUI.counter.Text = string.format("%d / %d", realIdx, n)
            if item then
                gUI.info.Text = (item.source == "local" and "LOCAL" or "WEB") .. "  //  " .. tostring(item.label or realIdx)
                if type(item.asset) == "string" and #item.asset > 0 then
                    gUI.image.Image = item.asset
                    gUI.image.Visible = true
                    gUI.fallback.Visible = false
                else
                    gUI.image.Visible = false
                    gUI.fallback.Visible = true
                    gUI.fallback.Text = "Image #" .. tostring(realIdx) .. " could not be loaded.\nCheck executor file access / getcustomasset, or tap NEXT for another image."
                end
            else
                gUI.image.Visible = false
                gUI.fallback.Visible = true
                gUI.fallback.Text = "No image data."
            end
        end
        L.openGallery = function()
            local items = (S.v12Gallery and S.v12Gallery.collect) and S.v12Gallery.collect(false) or {}
            if #items > 0 then
                local idx = ((tonumber(S.galleryIndex) or 1) - 1) % #items + 1
                loadGallery(idx)
            else
                loadGallery(1)
            end
            galleryOverlay.Visible = true
            L.modalOpen = true
        end
        L.closeGallery = function()
            galleryOverlay.Visible = false
            L.modalOpen = ((L.webHub and L.webHub.Visible == true) or (listOverlay and listOverlay.Visible == true)
                or (L.galleryUI and galleryOverlay.Visible == true))
        end
        L.galleryOverlay = galleryOverlay
        gClose.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            L.closeGallery()
        end)
        gPrev.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            loadGallery((tonumber(S.galleryIndex) or 1) - 1)
        end)
        gNext.MouseButton1Click:Connect(function()
            if clock() < suppressClickUntil then return end
            loadGallery((tonumber(S.galleryIndex) or 1) + 1)
        end)
    end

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
        Position = UDim2.new(1, -4, 0, L.TRACK_TOP),
        Size = UDim2.fromOffset(2, 48),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
    }, panel)
    round(scrollThumb, 999)

    -- Scroll arrow buttons (nudge content up/down without fling)
    local function scrollArrow(text, yPos, name)
        local b = make("TextButton", {
            Name = name,
            Position = UDim2.new(1, -20, 0, yPos),
            Size = UDim2.fromOffset(14, 22),
            BackgroundColor3 = C.surface4,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            Text = text,
            Font = FONT_MONO,
            TextSize = 10,
            TextColor3 = C.text3,
            AutoButtonColor = false,
            ZIndex = 12,
        }, panel)
        round(b, 3)
        stroke(b, C.line2, 0.35, 1)
        return b
    end
    local scrollUpBtn = scrollArrow("^", L.BODY_TOP + 4, "ScrollUp")
    local scrollDownBtn = scrollArrow("v", L.BODY_TOP + L.BODY_H - 26, "ScrollDown")
    local aStep = L.SCROLL_STEP
    scrollUpBtn.MouseButton1Click:Connect(function()
        if L.modalOpen or clock() < suppressClickUntil then return end
        local cur = (body.CanvasPosition and body.CanvasPosition.Y) or 0
        if scrollTo then scrollTo(cur - aStep) end
    end)
    scrollDownBtn.MouseButton1Click:Connect(function()
        if L.modalOpen or clock() < suppressClickUntil then return end
        local cur = (body.CanvasPosition and body.CanvasPosition.Y) or 0
        if scrollTo then scrollTo(cur + aStep) end
    end)
    L.scrollUpBtn = scrollUpBtn
    L.scrollDownBtn = scrollDownBtn

    -- ------------------------------------------------------------------
    -- Footer: live status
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
    do
        local statusBg = make("Frame", {
            Name = "StatusBg",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(13, 13, 16),
            BorderSizePixel = 0,
            ZIndex = 5,
        }, statusBox)
        round(statusBg, 3)
        make("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 18, 22)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 9, 11)),
            }),
        }, statusBg)
    end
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

    -- Info HUD (FPS / ping / coords / session)
    do
        local hud = make("Frame", {
            Name = "InfoHud",
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(186, 84),
            BackgroundColor3 = C.surface1,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            Active = false,
            Visible = false,
            ZIndex = 45,
        }, gui)
        round(hud, 4)
        stroke(hud, C.accent, 0.65, 1)
        local hudLabel = make("TextLabel", {
            Position = UDim2.fromOffset(8, 4),
            Size = UDim2.new(1, -16, 1, -8),
            BackgroundTransparency = 1,
            Text = ">_ HUD",
            Font = FONT_MONO,
            TextSize = 9,
            TextColor3 = C.text3,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            ZIndex = 46,
        }, hud)
        L.hudFrame = hud
        L.hudLabel = hudLabel
    end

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
                info.lbl.Text = trLabel(info.label)
                info.lbl.TextColor3 = on and C.text1 or C.text3
                info.button.BackgroundColor3 = on and C.rowOn or C.rowOff
                info.button.BackgroundTransparency = 0.05
                if info.stroke then
                    info.stroke.Color = on and C.accent or C.line2
                    info.stroke.Transparency = on and 0.45 or 0.35
                end
                info.bar.BackgroundTransparency = on and 0 or 1
                info.state.Text = on and tr("ON") or tr("OFF")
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
            rows.stat.lbl.Text = trLabel("Stat Allocation")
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
        if rows.unstuckDelay then rows.unstuckDelay.value.Text = tostring(S.unstuckDelay or 2) .. "s  >" end
        if rows.multiTargetRadius then rows.multiTargetRadius.value.Text = tostring(S.multiTargetRadius or 60) .. "  >" end
        if rows.bossRespawnSec then rows.bossRespawnSec.value.Text = tostring(S.bossRespawnSec or 120) .. "s  >" end
        if rows.gatherRadius then rows.gatherRadius.value.Text = tostring(S.gatherRadius or 150) .. "  >" end
        if rows.gatherSpeed then rows.gatherSpeed.value.Text = tostring(S.gatherSpeed or 120) .. "  >" end
        if rows.gatherHeight then rows.gatherHeight.value.Text = tostring(S.gatherHeight or 24) .. "  >" end
        if rows.masteryMode then rows.masteryMode.value.Text = tostring(S.masteryMode or "Sword") .. "  >" end
        if rows.hitboxSuperSize then rows.hitboxSuperSize.value.Text = tostring(S.hitboxSuperSize or 90) .. "  >" end
        if rows.cameraFov then rows.cameraFov.value.Text = tostring(S.cameraFov or 70) .. "  >" end
        if rows.aimPredict then rows.aimPredict.value.Text = tostring(S.aimPredict or 0.2) .. "s  >" end
        if rows.aimFovSize then rows.aimFovSize.value.Text = tostring(S.aimFovSize or 220) .. "  >" end
        if rows.aimSmooth then rows.aimSmooth.value.Text = string.format("%.2f  >", tonumber(S.aimSmooth) or 0.35) end
        if rows.aimMaxAngle then rows.aimMaxAngle.value.Text = tostring(S.aimMaxAngle or 120) .. "°  >" end
        if rows.comboPreset then
            local preset = COMBO_PRESETS[((tonumber(S.comboPreset) or 1) - 1) % #COMBO_PRESETS + 1]
            rows.comboPreset.value.Text = tostring(preset.name) .. "  >"
        end
        if rows.comboDelay then rows.comboDelay.value.Text = tostring(S.comboDelay or 0.15) .. "s  >" end
        if rows.targetPriority then rows.targetPriority.value.Text = string.upper(tostring(S.targetPriority or "nearest")) .. "  >" end
        if rows.language then rows.language.value.Text = (S.lang == "vi" and "VI" or "EN") .. "  >" end
        if rows.profileName then rows.profileName.value.Text = string.upper(tostring(S.profile or "DEFAULT")) .. "  >" end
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
        for _, name in ipairs({ "tpPlayer", "tpNpc", "tpFruit", "tpList", "tpIsland", "speed", "abandonQuest", "killStop", "killOpen", "rewind", "rejoin", "flyUp", "flyDown", "factionMode", "hitboxSize", "jumpPower", "serverHop", "unstuckDelay", "multiTargetRadius", "bossRespawnSec", "statsOpen", "aimPredict", "aimFovSize", "aimSmooth", "aimMaxAngle", "comboPreset", "comboDelay", "editCombo", "targetPriority", "addWhite", "addBlack", "clearTargets", "fruitLog", "saveWp", "wpList", "language", "profileName", "saveProfile", "loadProfile", "searchOpen", "diagOpen", "hotkeysInfo", "panicHide" }) do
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
        for _, entry in ipairs(labelEntries) do
            if entry.obj and entry.obj.Parent then
                local text = tr(entry.text)
                if entry.upper and S.lang == "en" then text = string.upper(text) end
                entry.obj.Text = entry.prefix .. text
            end
        end
        for pid, info in pairs(tabButtons) do
            if info.label and info.button then
                info.button.Text = string.format("%d. %s", info.index or 0, tr(info.label))
            end
        end
        if listMode then updateListOverlay() end
    end
    refresh()
    S.refreshGui = function() refresh() end
    L.utilCtx = {
        prompt = function(title, def, cb)
            if type(showPrompt) == "function" then showPrompt(title, def, cb) end
        end,
        list = function(mode)
            if type(showListOverlay) == "function" then showListOverlay(mode) end
        end,
        refresh = function() refresh() end,
        openHub = function(mode)
            if type(L.showWebHub) == "function" then L.showWebHub(mode) end
        end,
        openGallery = function()
            if type(L.openGallery) == "function" then L.openGallery() end
        end,
    }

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
    -- v11: icon background is a separate layer; no UIGradient on iconBtn so
    -- preview.png is rendered with its true colors instead of tinted black.
    do
        local iconBg = make("Frame", {
            Name = "IconBg",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = C.surface4,
            BorderSizePixel = 0,
            ZIndex = 30,
        }, iconBtn)
        round(iconBg, 14)
        make("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 52)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 19)),
            }),
        }, iconBg)
    end
    iconBtn.BackgroundTransparency = 1
    local iconGhost = make("Frame", {
        Name = "IconPreview",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(42, 42),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 31,
    }, iconBtn)
    if previewAsset ~= "" then
        local img = make("ImageLabel", {
            Name = "IconImage",
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(42, 42),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = previewAsset,
            ImageTransparency = 0,
            Visible = true,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 32,
        }, iconGhost)
        L.iconImage = img
    else
        local vec = makeGhostArt(iconGhost, 42, 0, 31)
        L.iconVec = vec
    end

    local panelOpen = false
    L._panelTweenUntil = 0
    L._iconLastBegin = -1e9
    L._iconLastType = nil

    -- v12: one shared animation gate + debounce stops touch+mouse duplicate
    -- events and spam taps from toggling the menu on/off repeatedly.
    local function showPanel()
        if panelOpen then return end
        local now = clock()
        if now < (L._panelTweenUntil or 0) then return end
        panelOpen = true
        L._panelTweenUntil = now + 0.30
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
        local now = clock()
        L._panelTweenUntil = now + 0.24
        if closeListOverlay then closeListOverlay() end
        if L.closeWebHub then pcall(L.closeWebHub) end
        if L.closeGallery then pcall(L.closeGallery) end
        iconBtn.Visible = false
        local tween = TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = panelPos(28),
        })
        tween:Play()
        local function finishHide()
            if not panelOpen then
                if panel then panel.Visible = false end
                if not S.panic then iconBtn.Visible = true end
            end
        end
        pcall(function()
            tween.Completed:Connect(finishHide)
        end)
        task.delay(0.25, function()
            if not panelOpen then
                if panel then panel.Visible = false end
                if not S.panic then iconBtn.Visible = true end
            end
        end)
    end

    local function togglePanel()
        local now = clock()
        if now < (L._panelTweenUntil or 0) then return end
        if panelOpen then hidePanel() else showPanel() end
    end

    -- v8 persistence: runtime state and config profiles
    do
    S.saveRuntime = function()
        local data = {
            lang = S.lang, profile = S.profile,
            whitelist = S.targetWhitelist or {}, blacklist = S.targetBlacklist or {},
            webHistory = S.webHistory or {},
            galleryUnlocked = S.galleryUnlocked == true,
            autoSaveConfig = S.autoSaveConfig == true,
            config = {},
        }
        for _, field in ipairs(S.profileFields or {}) do
            local v = S[field]
            if type(v) == "table" then
                local copy = {}
                for k, val in pairs(v) do copy[k] = val end
                data.config[field] = copy
            elseif type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                data.config[field] = v
            end
        end
        pcall(saveJsonFile, RUNTIME_PATH, data)
    end

    local function profileSnapshot()
        local snap = {}
        for _, field in ipairs(S.profileFields) do
            local v = S[field]
            if type(v) == "table" then
                local copy = {}
                for k, val in pairs(v) do copy[k] = val end
                snap[field] = copy
            elseif type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                snap[field] = v
            end
        end
        return snap
    end

    S.saveProfile = function()
        local name = tostring(S.profile or "DEFAULT")
        local store = loadJsonFile(PROFILE_PATH, {})
        if type(store) ~= "table" then store = {} end
        store[name] = profileSnapshot()
        if saveJsonFile(PROFILE_PATH, store) then
            S.status = tr("Profile saved: %s", name)
        else
            S.status = tr("Profile not found: %s", name)
        end
        S.saveRuntime()
    end

    S.loadProfile = function()
        local name = tostring(S.profile or "DEFAULT")
        local store = loadJsonFile(PROFILE_PATH, nil)
        if type(store) ~= "table" or type(store[name]) ~= "table" then
            S.status = tr("Profile not found: %s", name)
            return
        end
        local snap = store[name]
        for _, field in ipairs(S.profileFields) do
            if snap[field] ~= nil then
                if type(snap[field]) == "table" then
                    local copy = {}
                    for k, val in pairs(snap[field]) do copy[k] = val end
                    S[field] = copy
                else
                    S[field] = snap[field]
                end
            end
        end
        S.status = tr("Profile loaded: %s", name)
        S.saveRuntime()
    end

    -- Panic restore button (only shown after Panic hides the UI)
    local qb = {}
    L.qb = qb
    qb.restore = make("TextButton", {
        Name = "PanicRestore",
        Position = UDim2.new(0, 8, 0.5, -14),
        Size = UDim2.fromOffset(44, 26),
        BackgroundColor3 = C.surface1,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Text = ">_",
        Font = FONT_MONO,
        TextSize = 10,
        TextColor3 = C.accent,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 40,
    }, gui)
    round(qb.restore, 4)
    stroke(qb.restore, C.accent, 0.5, 1)

    local PANIC_OFF = {
        "autoFarm", "autoBoss", "autoScanKill", "autoChest", "autoFruit", "autoCollect", "remoteM1",
        "aimbotNpc", "aimbotPlayer", "killAura", "autoCombo", "autoSkillPve", "autoKen", "superAttack",
        "fastAttack", "noCooldown", "hitboxExpand", "autoDash", "lowHpEscape", "bountyHunter",
        "autoDodge", "aimFovOn", "espFruit", "espPlayer", "espNpc", "espChest", "espTracer",
        "fly", "invisible", "timeStop", "noClip", "infJump", "autoUnstuck", "clickTp",
        "ultraKillAura", "ultraFastAttack", "hitboxSuper", "gatherMobs", "autoClicker", "freezeChar", "hudInfo",
        "muteGame", "hideAccessories",
        "autoDojo", "collectDragonEggs", "collectDinoBones", "defendRelic", "dracoRaceV2", "dracoRaceV4",
        "craftDragonheart", "farmBlazeEmber", "espPrehistoric", "espDragonEggs", "bribeSpy", "freezeHydra",
        "pullLeviathanHeart", "repairBoat", "dodgeSeaBeastRoar", "farmShipRaid", "farmShipwreck",
        "buyBeastHunterBoat", "craftSharkAnchor", "craftMonsterMagnet", "farmVampireFang", "farmDragonScale",
        "farmMagmaOre", "farmFishTail", "farmMiniTusk", "farmMysticDroplet", "farmRadioactive", "farmScrapMetal",
        "farmDemonicWisp", "craftScrolls", "farmObservationV2", "farmBuso5", "kaitunMode", "autoBestFruit",
        "unlockStyles", "unlockSwords", "farmBeliFragments", "accountLogger", "kickLowFps", "fruitRain",
        "resetOnStuck", "dodgeBossSkills", "spectatePlayers",
        "customFarmDistance", "bypassTeleport", "fruitFilter",
    }
    S.panicAction = function()
        S.panic = true
        for _, key in ipairs(PANIC_OFF) do S[key] = false end
        pcall(stopKillPlayer)
        pcall(cleanupEsp)
        pcall(restorePov)
        pcall(restoreTimeStop)
        pcall(cleanupFly)
        pcall(function() if S.cleanupGather then S.cleanupGather() end end)
        pcall(function() if closeListOverlay then closeListOverlay() end end)
        pcall(function() if closeSearch then closeSearch() end end)
        pcall(function() if L.closeWebHub then L.closeWebHub() end end)
        pcall(applyExtras)
        if L.hudFrame then L.hudFrame.Visible = false end
        hidePanel()
        iconBtn.Visible = false
        qb.restore.Visible = true
        S.status = tr("Panic stopped all actions")
        refresh()
    end
    qb.restore.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        S.panic = false
        qb.restore.Visible = false
        iconBtn.Visible = true
        refresh()
    end)

    local keysConn = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.RightControl then
            if not S.panic then togglePanel() end
        elseif input.KeyCode == Enum.KeyCode.RightShift then
            if S.panic then
                S.panic = false
                qb.restore.Visible = false
                iconBtn.Visible = true
            else
                S.panicAction()
            end
        end
    end)
    S.keysConn = keysConn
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
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            local now = clock()
            -- Reject duplicate Touch + synthesized MouseButton1 and rapid taps.
            if panelOpen or S.panic or not S.running then return end
            if now < (L._panelTweenUntil or 0) or now - (L._iconLastBegin or -1e9) < 0.35 then return end
            if L._iconLastType and L._iconLastType ~= ut and now - (L._iconLastBegin or -1e9) < 0.12 then return end
            L._iconLastBegin = now
            L._iconLastType = ut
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
                    if not wasMoved and S.running and not S.panic and not panelOpen and clock() >= (L._panelTweenUntil or 0) then
                        showPanel()
                    end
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
        local cur = (body.CanvasPosition and body.CanvasPosition.Y) or 0
        scrollTo(cur + delta)
    end

    -- Controlled touch/mouse drag scrolling: no inertia, no over-scroll.
    L.swipe = { input = nil, startPos = nil, startCanvas = 0, moved = false }
    local function pointInBody(p)
        local okB, ap, as = pcall(function() return body.AbsolutePosition, body.AbsoluteSize end)
        if okB and ap and as and type(ap.X) == "number" and type(as.X) == "number" and as.X > 0 and as.Y > 0 then
            return p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
        end
        local UI = uiSize()
        local px = panel.Position.X.Scale * UI.X + panel.Position.X.Offset
        local py = panel.Position.Y.Scale * UI.Y + panel.Position.Y.Offset
        local bx, by = px + L.NAV_W, py + L.BODY_TOP
        return p.X >= bx and p.X <= bx + (L.PANEL_W - L.NAV_W - L.BODY_GUTTER) and p.Y >= by and p.Y <= by + L.BODY_H
    end
    L.swipeBegan = UserInputService.InputBegan:Connect(function(input)
        if not S.running or not panelOpen or L.modalOpen then return end
        local ut = input.UserInputType
        if ut ~= Enum.UserInputType.Touch and ut ~= Enum.UserInputType.MouseButton1 then return end
        local p = input.Position
        if not p or not pointInBody(p) then return end
        local sw = L.swipe
        sw.input = input
        sw.startPos = p
        sw.startCanvas = (body.CanvasPosition and body.CanvasPosition.Y) or 0
        sw.moved = false
    end)
    L.swipeEnded = UserInputService.InputEnded:Connect(function(input)
        local sw = L.swipe
        if not sw or not sw.input then return end
        local ut = input.UserInputType
        if input == sw.input or ut == Enum.UserInputType.Touch or ut == Enum.UserInputType.MouseButton1 then
            if sw.moved then suppressClickUntil = math.max(suppressClickUntil, clock() + 0.1) end
            sw.input = nil; sw.startPos = nil; sw.moved = false
        end
    end)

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
        -- controlled body drag scroll
        local sw = L.swipe
        if sw and sw.input then
            local ut = input.UserInputType
            local moving = (sw.input.UserInputType == Enum.UserInputType.Touch and ut == Enum.UserInputType.Touch)
                or (sw.input.UserInputType == Enum.UserInputType.MouseButton1 and ut == Enum.UserInputType.MouseMovement)
            if moving then
                if input.UserInputState == Enum.UserInputState.End then
                    if sw.moved then suppressClickUntil = math.max(suppressClickUntil, clock() + 0.1) end
                    sw.input = nil; sw.startPos = nil; sw.moved = false
                else
                    local dy = input.Position.Y - sw.startPos.Y
                    if math.abs(dy) > 6 then
                        sw.moved = true
                        suppressClickUntil = math.max(suppressClickUntil, clock() + 0.12)
                    end
                    if sw.moved then scrollTo(sw.startCanvas - dy) end
                end
            end
        end
        -- mouse wheel scroll
        if input.UserInputType == Enum.UserInputType.MouseWheel and panelOpen and not L.modalOpen then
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
    local lastFrame = clock()
    local dt = 0.016
    local lastTele = -10
    local statusConn
    statusConn = RunService.Heartbeat:Connect(function()
        if not gui.Parent then
            if statusConn then statusConn:Disconnect() end
            return
        end
        local realNow = clock()
        dt = math.max(0.001, realNow - lastFrame)
        lastFrame = realNow
        local now = realNow - t0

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
        heroGhost.Position = UDim2.new(1, -(42 + heroSize), 0, math.floor((L.HEADER_H - heroSize) / 2))
        heroGhost.Rotation = 0

        -- preview launcher (clean upright preview.png, only border pulse)
        iconGhost.Position = UDim2.fromOffset(6, 6)
        iconGhost.Rotation = 0
        iconStroke.Transparency = 0.42 + math.sin(now * 2.6) * 0.2
        iconBtn.BackgroundTransparency = 0.04 + math.sin(now * 1.5) * 0.03

        fpsEstimate = math.floor(1 / math.max(0.001, dt or 0.016))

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
                scrollThumb.Position = UDim2.new(1, -4, 0, L.TRACK_TOP + frac * (L.TRACK_H - thumbH))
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

        -- v9: minimal UI hides decorative ghosts/shimmer
        do
            local deco = not S.minimalUi
            if ghostA.Visible ~= deco then ghostA.Visible = deco end
            if ghostB.Visible ~= deco then ghostB.Visible = deco end
            if ghostC.Visible ~= deco then ghostC.Visible = deco end
            if heroGhost.Visible ~= deco then heroGhost.Visible = deco end
            if shimmer.Visible ~= deco then shimmer.Visible = deco end
        end

        -- v9: floating info HUD
        if L.hudFrame then
            local showHud = S.hudInfo and not S.panic
            if L.hudFrame.Visible ~= showHud then L.hudFrame.Visible = showHud end
            if showHud and now - (L.hudAt or -1e9) >= 0.2 then
                L.hudAt = now
                local pingTxt = "?"
                pcall(function()
                    local stats = game:GetService("Stats")
                    local item = stats.Network.ServerStatsItem["Data Ping"]
                    pingTxt = tostring(math.floor(tonumber(item:GetValue()) or 0)) .. "ms"
                end)
                local posTxt = "?, ?, ?"
                local rootH = getRoot()
                if rootH and rootH.Position then
                    local p = rootH.Position
                    posTxt = string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z)
                end
                local sessTxt = string.format("%02d:%02d", math.floor(now / 60), math.floor(now % 60))
                L.hudLabel.Text = string.format(
                    ">_ RYAN MODS HUD\nFPS %d  PING %s\nPOS %s\nSESS %s",
                    math.floor(tonumber(fpsEstimate) or 0), pingTxt, posTxt, sessTxt
                )
            end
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
        S.espTracer = false
        S.aimPredictOn = false
        S.aimFovOn = false
        S.autoDodge = false
        S.autoUnstuck = false
        S.clickTp = false
        S.lowFx = false
        S.ultraKillAura = false
        S.ultraFastAttack = false
        S.hitboxSuper = false
        S.gatherMobs = false
        S.autoClicker = false
        S.freezeChar = false
        S.hideAccessories = false
        S.muteGame = false
        S.hudInfo = false
        S.minimalUi = false
        pcall(function() if S.cleanupGather then S.cleanupGather() end end)
        pcall(function() if S.keysConn then S.keysConn:Disconnect() end end)
        pcall(function() if statusConn then statusConn:Disconnect() end end)
        pcall(function() if inputConn then inputConn:Disconnect() end end)
        pcall(function() if L.swipeBegan then L.swipeBegan:Disconnect() end end)
        pcall(function() if L.swipeEnded then L.swipeEnded:Disconnect() end end)
        pcall(function() if S.idledConn then S.idledConn:Disconnect() end end)
        pcall(function() if S.aimConn then S.aimConn:Disconnect() end end)
        pcall(function() if S.jumpConn then S.jumpConn:Disconnect() end end)
        pcall(function() stopKillPlayer() end)
        pcall(function() cleanupFly() end)
        pcall(function() restoreTimeStop() end)
        pcall(function() cleanupEsp() end)
        pcall(function() S.cleanupAimFov() end)
        pcall(function() if S.clickTpConn then S.clickTpConn:Disconnect() end end)
        pcall(function() restorePov() end)
        pcall(function() restoreHitboxes() end)
        pcall(function() applyExtras() end)
        pcall(function() noclip(false) end)
        pcall(function() if S.stealthHook then S.stealthHook = nil end end)
        pcall(function() if L.closeWebHub then L.closeWebHub() end end)
        pcall(function() if L.closeGallery then L.closeGallery() end end)
        if S.v12 then
            S.kaitunMode = false; S.fruitRain = false; S.spectatePlayers = false; S.accountLogger = false
            if S.v12.rainDrops then
                for _, d in ipairs(S.v12.rainDrops) do pcall(function() if d.part then d.part:Destroy() end end) end
                S.v12.rainDrops = {}
            end
        end
        pcall(function() gui:Destroy() end)
        if env.RyanBF then env.RyanBF = nil end
        if not stealthWasOn then print("[RYAN MODS] stopped") end
    end
    closeBtn.MouseButton1Click:Connect(function()
        if clock() < suppressClickUntil then return end
        flash(closeBtn)
        hidePanel()
    end)
    return stop, togglePanel, iconBtn
end

-- ---------------------------------------------------------------------------
-- Boot
-- ---------------------------------------------------------------------------

S.sea = detectSea()
S.level = readLevel() or 0
S.waypoints = loadWaypoints()
local savedRuntime = loadJsonFile(RUNTIME_PATH, nil)
if type(savedRuntime) == "table" then
    local rt = savedRuntime
    if rt.lang == "vi" or rt.lang == "en" then S.lang = rt.lang end
    if type(rt.whitelist) == "table" then S.targetWhitelist = rt.whitelist end
    if type(rt.blacklist) == "table" then S.targetBlacklist = rt.blacklist end
    if type(rt.profile) == "string" then S.profile = rt.profile end
    if type(rt.webHistory) == "table" then S.webHistory = rt.webHistory end
    if rt.galleryUnlocked == true then S.galleryUnlocked = true end
    if rt.autoSaveConfig == true and type(rt.config) == "table" then
        for _, field in ipairs(S.profileFields or {}) do
            local v = rt.config[field]
            if v ~= nil then
                if type(v) == "table" then
                    local copy = {}
                    for k, val in pairs(v) do copy[k] = val end
                    S[field] = copy
                else
                    S[field] = v
                end
            end
        end
    end
end
S.stats = S.stats or { kills = 0, quests = 0, startedAt = 0, lastKillAt = 0 }
S.stats.kills = tonumber(S.stats.kills) or 0
S.stats.quests = tonumber(S.stats.quests) or 0
S.stats.startedAt = clock()
S.status = tr("Ready — turn on Auto Farm Level")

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
