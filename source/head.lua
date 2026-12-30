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
    aimbotNpc = false,
    aimbotPlayer = false,
    espFruit = false,
    espPlayer = false,
    espNpc = false,
    espChest = false,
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
    speed = 320,
    attackRate = 10,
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
