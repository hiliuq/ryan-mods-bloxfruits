import re, json, sys

D = "/data/user/0/ai.antigem/files/home/.local/share/opencode/tool-output"
core = open(D + "/tool_2c6e10c1b001NVwbXiIasb7Nk2").read()
afq = open(D + "/tool_2c6e0e813001sElum3HR94IB6A").read()

# ---- pos table ----
pos = {}
pstart = core.index("    pos = {")
pend = core.index("\n    },\n}", pstart)
for m in re.finditer(r'(\w+)\s*=\s*Vector3\.new\(([^)]+)\)', core[pstart:pend]):
    nums = [x.strip() for x in m.group(2).split(',')]
    if len(nums) != 3:
        continue
    pos[m.group(1)] = tuple(float(x) for x in nums)

def parse_spot(table_name):
    start = core.index(table_name + " = {")
    end = core.index("\n}", start)
    block = core[start:end]
    out = {}
    for m in re.finditer(r'(\w+)=(AFL\.pos\.\w+|afl_pick\(AFL\.pos\.\w+,\s*AFL\.pos\.\w+\))', block):
        key, rhs = m.group(1), m.group(2)
        out[key] = re.findall(r'AFL\.pos\.(\w+)', rhs)
    return out

island = parse_spot("AFL.islandPositions")
wait = parse_spot("AFL.waitPositions")

# ---- level ranges ----
start = core.index("AFL.levelFarmTable = {")
end = core.index("\n}\n", start)
block = core[start:end]
ranges = {}
for line in block.splitlines():
    sm = re.match(r'\s*\[(\d+)\]=\{(.*)\},?\s*$', line)
    if not sm:
        continue
    sea = int(sm.group(1))
    rows = [(int(rm.group(1)), int(rm.group(2)), rm.group(3))
            for rm in re.finditer(r'\{(\d+),(\d+),"(\w+)"\}', sm.group(2))]
    if rows:
        ranges[sea] = rows

# ---- questRemote ----
qremote = {}
start = afq.index("AFL.questRemote={")
end = afq.index("\n}", start)
for m in re.finditer(r'(\w+)=\{giver="(\w+)",index=(\d+)\}', afq[start:end]):
    qremote[m.group(1)] = (m.group(2), int(m.group(3)))

# ---- questData (copied from 50_farms.lua) ----
qdata_text = r'''
AFL.questData.Sea1First={enemy="Trainee",questButton=1,ammountToKill=5}
AFL.questData.Jungle1={enemy="Monkey",questButton=1,ammountToKill=6}
AFL.questData.Jungle2={enemy="Gorilla",questButton=2,ammountToKill=8}
AFL.questData.PirateVillage1={enemy="Pirate",questButton=1,ammountToKill=8}
AFL.questData.PirateVillage2={enemy="Brute",questButton=2,ammountToKill=8}
AFL.questData.DesertIsland1={enemy="Desert Bandit",questButton=1,ammountToKill=8}
AFL.questData.DesertIsland2={enemy="Desert Officer",questButton=2,ammountToKill=6}
AFL.questData.WinterIsland1={enemy="Snow Bandit",questButton=1,ammountToKill=7}
AFL.questData.WinterIsland2={enemy="Snowman",questButton=2,ammountToKill=8}
AFL.questData.MarineFortress={enemy="Chief Petty Officer",questButton=1,ammountToKill=8}
AFL.questData.SkyIsland1={enemy="Sky Bandit",questButton=1,ammountToKill=7}
AFL.questData.SkyIsland2={enemy="Dark Master",questButton=2,ammountToKill=8}
AFL.questData.PrisonIsland1={enemy="Prisoner",questButton=1,ammountToKill=8}
AFL.questData.PrisonIsland2={enemy="Dangerous Prisoner",questButton=2,ammountToKill=8}
AFL.questData.ColosseumIsland1={enemy="Toga Warrior",questButton=1,ammountToKill=7}
AFL.questData.ColosseumIsland2={enemy="Gladiator",questButton=2,ammountToKill=8}
AFL.questData.MagmaIsland1={enemy="Military Soldier",questButton=1,ammountToKill=7}
AFL.questData.MagmaIsland2={enemy="Military Spy",questButton=2,ammountToKill=8}
AFL.questData.UnderWaterIsland1={enemy="Fishman Warrior",questButton=1,ammountToKill=8}
AFL.questData.UnderWaterIsland2={enemy="Fishman Commando",questButton=2,ammountToKill=7}
AFL.questData.SkyIsland3={enemy="God's Guard",questButton=1,ammountToKill=7}
AFL.questData.SkyIsland4={enemy="Shanda",questButton=2,ammountToKill=9}
AFL.questData.SkyIsland5={enemy="Royal Squad",questButton=1,ammountToKill=8}
AFL.questData.SkyIsland6={enemy="Royal Soldier",questButton=2,ammountToKill=8}
AFL.questData.FountainIsland1={enemy="Galley Pirate",questButton=1,ammountToKill=8}
AFL.questData.FountainIsland2={enemy="Galley Captain",questButton=2,ammountToKill=9}
AFL.questData.RoseKingdom1={enemy="Raider",questButton=1,ammountToKill=8}
AFL.questData.RoseKingdom2={enemy="Mercenary",questButton=2,ammountToKill=8}
AFL.questData.Factory1={enemy="Swan Pirate",questButton=1,ammountToKill=8}
AFL.questData.Factory2={enemy="Factory Staff",questButton=2,ammountToKill=8}
AFL.questData.GreenZone1={enemy="Marine Lieutenant",questButton=1,ammountToKill=8}
AFL.questData.GreenZone2={enemy="Marine Captain",questButton=2,ammountToKill=9}
AFL.questData.Graveyard1={enemy="Zombie",questButton=1,ammountToKill=8}
AFL.questData.Graveyard2={enemy="Vampire",questButton=2,ammountToKill=8}
AFL.questData.Snow1={enemy="Snow Trooper",questButton=1,ammountToKill=8}
AFL.questData.Snow2={enemy="Winter Warrior",questButton=2,ammountToKill=9}
AFL.questData.ColdSide1={enemy="Lab Subordinate",questButton=1,ammountToKill=8}
AFL.questData.ColdSide2={enemy="Horned Warrior",questButton=2,ammountToKill=9}
AFL.questData.HotSide1={enemy="Magma Ninja",questButton=1,ammountToKill=8}
AFL.questData.HotSide2={enemy="Lava Pirate",questButton=2,ammountToKill=8}
AFL.questData.HauntedShip1={enemy="Ship Deckhand",questButton=1,ammountToKill=8}
AFL.questData.HauntedShip2={enemy="Ship Engineer",questButton=2,ammountToKill=8}
AFL.questData.HauntedShip3={enemy="Ship Steward",questButton=1,ammountToKill=8}
AFL.questData.HauntedShip4={enemy="Ship Officer",questButton=2,ammountToKill=8}
AFL.questData.WinterCastle1={enemy="Arctic Warrior",questButton=1,ammountToKill=8}
AFL.questData.WinterCastle2={enemy="Snow Lurker",questButton=2,ammountToKill=9}
AFL.questData.Wano1={enemy="Sea Soldier",questButton=1,ammountToKill=8}
AFL.questData.Wano2={enemy="Water Fighter",questButton=2,ammountToKill=8}
AFL.questData.Port1={enemy="Pirate Millionaire",questButton=1,ammountToKill=8}
AFL.questData.Port2={enemy="Pistol Billionaire",questButton=2,ammountToKill=8}
AFL.questData.Hydra1={enemy="Dragon Crew Warrior",questButton=1,ammountToKill=8}
AFL.questData.Hydra2={enemy="Dragon Crew Archer",questButton=2,ammountToKill=8}
AFL.questData.Hydra3={enemy="Hydra Enforcer",questButton=1,ammountToKill=8}
AFL.questData.Hydra4={enemy="Venomous Assailant",questButton=2,ammountToKill=8}
AFL.questData.GreatTree1={enemy="Marine Commodore",questButton=1,ammountToKill=8}
AFL.questData.GreatTree2={enemy="Marine Rear Admiral",questButton=2,ammountToKill=8}
AFL.questData.TurtleEntrance1={enemy="Fishman Raider",questButton=1,ammountToKill=8}
AFL.questData.TurtleEntrance2={enemy="Fishman Captain",questButton=2,ammountToKill=8}
AFL.questData.Mansion1={enemy="Forest Pirate",questButton=1,ammountToKill=8}
AFL.questData.Mansion2={enemy="Mythological Pirate",questButton=2,ammountToKill=8}
AFL.questData.TurtleCenter1={enemy="Jungle Pirate",questButton=1,ammountToKill=8}
AFL.questData.TurtleCenter2={enemy="Musketeer Pirate",questButton=2,ammountToKill=8}
AFL.questData.HauntedCastle1={enemy="Reborn Skeleton",questButton=1,ammountToKill=8}
AFL.questData.HauntedCastle2={enemy="Living Zombie",questButton=2,ammountToKill=8}
AFL.questData.HauntedCastle3={enemy="Demonic Soul",questButton=1,ammountToKill=8}
AFL.questData.HauntedCastle4={enemy="Posessed Mummy",questButton=2,ammountToKill=8}
AFL.questData.Peanut1={enemy="Peanut Scout",questButton=1,ammountToKill=8}
AFL.questData.Peanut2={enemy="Peanut President",questButton=2,ammountToKill=8}
AFL.questData.IceCream1={enemy="Ice Cream Chef",questButton=1,ammountToKill=8}
AFL.questData.IceCream2={enemy="Ice Cream Commander",questButton=2,ammountToKill=8}
AFL.questData.CakeLand1={enemy="Cookie Crafter",questButton=1,ammountToKill=8}
AFL.questData.CakeLand2={enemy="Cake Guard",questButton=2,ammountToKill=8}
AFL.questData.CakeLand3={enemy="Baking Staff",questButton=1,ammountToKill=8}
AFL.questData.CakeLand4={enemy="Head Baker",questButton=2,ammountToKill=8}
AFL.questData.Chocolate1={enemy="Cocoa Warrior",questButton=1,ammountToKill=8}
AFL.questData.Chocolate2={enemy="Chocolate Bar Battler",questButton=2,ammountToKill=8}
AFL.questData.Chocolate3={enemy="Sweet Thief",questButton=1,ammountToKill=8}
AFL.questData.Chocolate4={enemy="Candy Rebel",questButton=2,ammountToKill=8}
AFL.questData.NorthPole1={enemy="Candy Pirate",questButton=1,ammountToKill=8}
AFL.questData.NorthPole2={enemy="Snow Demon",questButton=2,ammountToKill=8}
AFL.questData.Tiki1Quest1={enemy="Isle Outlaw",questButton=1,ammountToKill=8}
AFL.questData.Tiki1Quest2={enemy="Island Boy",questButton=2,ammountToKill=8}
AFL.questData.Tiki2Quest1={enemy="Sun-kissed Warrior",questButton=1,ammountToKill=8}
AFL.questData.Tiki2Quest2={enemy="Isle Champion",questButton=2,ammountToKill=8}
AFL.questData.Tiki3Quest1={enemy="Serpent Hunter",questButton=1,ammountToKill=8}
AFL.questData.Tiki3Quest2={enemy="Skull Slayer",questButton=2,ammountToKill=8}
'''
qdata = {}
for m in re.finditer(r'AFL\.questData\.(\w+)=\{enemy="([^"]+)",questButton=(\d+),ammountToKill=(\d+)\}', qdata_text):
    qdata[m.group(1)] = (m.group(2), int(m.group(4)))

# ---- new Submerged quests (>=2600, from Axonic Dec-2026 table) ----
submerged = [
    (2600, 2625, "Reef Bandit", "SubmergedQuest1", 1, 8, (11106, -2058, 9154)),
    (2625, 2650, "Coral Pirate", "SubmergedQuest1", 2, 8, (10655, -2018, 9254)),
    (2650, 2675, "Sea Chanter", "SubmergedQuest2", 1, 8, (10699, -1988, 9995)),
    (2675, 2700, "Ocean Prophet", "SubmergedQuest2", 2, 8, (11110, -1950, 10128)),
    (2700, 99999, "Grand Devotee", "SubmergedQuest3", 2, 8, (9577, -1928, 9936)),
]
# cut the stale Tiki3Quest2 range at 2600 and append submerged
ranges[3] = [r for r in ranges[3] if not (r[0] == 2575 and r[2] == "Tiki3Quest2")]
ranges[3].append((2575, 2600, "Tiki3Quest2"))
for i, (mn, mx, mob, giver, idx, cnt, p) in enumerate(submerged):
    key = f"Submerged{i+1}"
    ranges[3].append((mn, mx, key))
    qdata[key] = (mob, cnt)
    qremote[key] = (giver, idx)
    pos[key + "Spot"] = p
    wait[key] = [key + "Spot"]

# Pirate Starter (Bandit Quest Giver) - team-specific level 1-9 quest
pos["pirateStarter"] = (1059.37195, 15.4495068, 1550.4231)
pos["pirateStarterWait"] = (1045.962646484375, 27.00250816345215, 1550.4231)
island["PirateStarter1"] = ["pirateStarter"]
wait["PirateStarter1"] = ["pirateStarterWait"]
qremote["PirateStarter1"] = ("BanditQuest1", 1)
qdata["PirateStarter1"] = ("Bandit", 5)

# ---- emit Lua ----
def vec(p):
    return "Vector3.new(%s)" % ", ".join(("%.4f" % x).rstrip("0").rstrip(".") for x in p)

out = []
out.append("-- Quest data reconciled against the live game (Matcha live decompile, Oct 2026;")
out.append("-- Submerged area from the Dec 2026 client). Do not edit by hand: gen_data.py builds it.")
out.append("local Pos = {")
for k in sorted(pos):
    out.append(f"    {k} = {vec(pos[k])},")
out.append("}")
out.append("")
out.append("local GiverSpots = {")
for k in sorted(island):
    out.append("    %s = { %s }," % (k, ", ".join('"%s"' % n for n in island[k])))
out.append("}")
out.append("")
out.append("local FarmSpots = {")
for k in sorted(wait):
    out.append("    %s = { %s }," % (k, ", ".join('"%s"' % n for n in wait[k])))
out.append("}")
out.append("")
out.append("local QuestGiver = { -- key = { giverKey, questIndex }")
for k in sorted(qremote):
    g, idx = qremote[k]
    out.append(f'    {k} = {{ "{g}", {idx} }},')
out.append("}")
out.append("")
out.append("local QuestMob = { -- key = { enemy name, kills needed }")
for k in sorted(qdata):
    mob, cnt = qdata[k]
    out.append(f'    {k} = {{ "{mob}", {cnt} }},')
out.append("}")
out.append("")
out.append("local LevelRanges = {")
for sea in (1, 2, 3):
    out.append(f"    [{sea}] = {{")
    for mn, mx, key in ranges[sea]:
        out.append(f'        {{ {mn}, {mx}, "{key}" }},')
    out.append("    },")
out.append("}")
out.append("")

open("/data/data/ai.antigem/files/home/projects/bloxfruits-ryan/data.lua", "w").write("\n".join(out) + "\n")
print("pos", len(pos), "island", len(island), "wait", len(wait), "qremote", len(qremote), "qdata", len(qdata))
print("ranges", {k: len(v) for k, v in ranges.items()})
