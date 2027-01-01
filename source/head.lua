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
    quickBar = true,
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
    -- v9: ultra combat, mob gathering, web hubs, 50 utilities
    ultraKillAura = false,
    ultraFastAttack = false,
    hitboxSuper = false,
    hitboxSuperSize = 90,
    gatherMobs = false,
    gatherRadius = 150,
    gatherSpeed = 120,
    gatherCount = 0,
    autoCombat = true,
    currentFarmKey = nil,
    currentFarmMob = nil,
    webHistory = {},
    webHubMode = "youtube",
    hudInfo = false,
    hideAccessories = false,
    muteGame = false,
    freezeChar = false,
    autoClicker = false,
    minimalUi = false,
    cameraFov = 70,
    stopwatchAt = nil,
    stopwatchRunning = false,
    stopwatchElapsed = 0,
    timerEnd = nil,
    timerTotal = 0,
    timerAlerted = true,
    lastResult = "",
    lastCopied = "",
    lastOpenedUrl = "",
}
