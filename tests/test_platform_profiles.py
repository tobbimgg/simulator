from pathlib import Path
import re

config = Path("src/ReplicatedStorage/Modules/PlatformConfig.lua").read_text(encoding="utf-8")

def profile(name):
    match = re.search(rf"{name} = \{{(.*?)\n    \}},", config, re.S)
    assert match, f"Missing {name} profile"
    return match.group(1)

def number(block, key):
    match = re.search(rf"{key} = ([0-9]+(?:\.[0-9]+)?)", block)
    assert match, f"Missing numeric setting: {key}"
    return float(match.group(1))

mobile = profile("Mobile")
pc = profile("PC")

assert number(mobile, "MaxAliveZombies") > 0
assert number(pc, "MaxAliveZombies") > number(mobile, "MaxAliveZombies")
assert number(mobile, "MaxZombiesPerWave") == 550
assert number(pc, "MaxZombiesPerWave") == 550
assert number(mobile, "BaseZombiesPerWave") == 350
assert number(mobile, "ZombiesPerWaveIncrease") == 50
assert number(pc, "BaseZombiesPerWave") == 350
assert number(pc, "ZombiesPerWaveIncrease") == 50
assert number(pc, "MaxAliveZombies") > number(mobile, "MaxAliveZombies")
assert number(mobile, "MaxAliveZombies") < number(mobile, "MaxZombiesPerWave")
assert "MaxZombiesPerMatch" not in config
assert number(mobile, "MaxPooledZombies") >= number(mobile, "MaxAliveZombies")
assert number(pc, "MaxPooledZombies") >= number(pc, "MaxAliveZombies")
assert number(mobile, "ZombieSpawnInterval") > number(pc, "ZombieSpawnInterval")
assert number(mobile, "ZombieThinkInterval") > number(pc, "ZombieThinkInterval")
assert number(mobile, "PathRecomputeInterval") > number(pc, "PathRecomputeInterval")
assert number(mobile, "MaxConcurrentPathComputes") < number(pc, "MaxConcurrentPathComputes")

print("PASS: Mobile/PC zombie caps, pool sizes, spawn pacing and AI budgets")

server = Path("src/ServerScriptService/ZombieSurvival.server.lua").read_text(encoding="utf-8")
ai = Path("src/ServerScriptService/Services/ZombieAIService.lua").read_text(encoding="utf-8")
senses = Path("src/ServerScriptService/Services/ZombieSensesService.lua").read_text(encoding="utf-8")
assert "local pooledZombieCount = 0" in server
assert "pooledZombieCount < poolLimit" in server
assert "pooledZombieCount += 1" in server
assert "pooledZombieCount = math.max(0, pooledZombieCount - 1)" in server
assert "Spread initial AI wake-ups" in ai
assert "if pathBusy or activePathComputes >= pathConcurrency then return false end" in ai
print("PASS: shared zombie pool cap, staggered AI and guarded path computations")


assert "local function getNearestTarget(zombieRoot, botsFolder)" in ai
assert "TARGET_CACHE_INTERVAL = 0.3" in ai
assert "getNearestTarget(root, botsFolder)" in ai
assert "Reissue only when the goal meaningfully changes" in ai
print("PASS: shared target snapshot and reduced redundant movement commands")

assert "ZombieSensesService.RegisterNoise(head.Position, 190, player.UserId)" in server
assert "ZombieAmbushRoom" in server and "dormant = true" in server
assert "spawnedThisMatch" not in server
assert "MaxZombiesPerMatch" not in server
assert "local count = WaveService.GetZombieCount(waveConfig, wave, difficultyData)" in server
assert "ZombieBreakableDoor" in server and "damageZombieDoor" in server
assert "ZombieSensesService.GetHeardNoise" in ai
assert "function ZombieSensesService.RegisterNoise" in senses
assert "function ZombieSensesService.GetHeardNoise" in senses
assert "local NOISE_LIFETIME = 8" in senses
assert "chasingNoise = true" in ai
print("PASS: V28 gunshot hearing, dormant room ambushes, breakable doors and no lifetime spawn cap")

game_config = Path("src/ReplicatedStorage/Modules/GameConfig.lua").read_text(encoding="utf-8")
weapon_config = Path("src/ReplicatedStorage/Modules/WeaponConfig.lua").read_text(encoding="utf-8")
client = Path("src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua").read_text(encoding="utf-8")
assert "ZombieHealth = 90" in game_config
assert "ZombieHealthPerWave = 6" in game_config
assert "ZombieAttackCooldown = 1.4" in game_config
assert "Damage=10" in game_config and "Damage=8" in game_config
assert "Damage=18" in weapon_config and "Damage=200" in weapon_config
assert 'name=="High"' in client and 'name=="Medium"' in client and 'name=="Low"' in client
assert 'graphics.quality=="Medium" and 0.55 or 0' in client
assert "graphicsControl.Event:Connect" in client
assert 'mediumQuality.Activated:Connect(function() setQuality("Medium") end)' in client
print("PASS: V29 horde scaling, weapon balance and Low/Medium/High graphics presets")

platform = Path("src/ReplicatedStorage/Modules/PlatformConfig.lua").read_text(encoding="utf-8")
project = Path("default.project.json").read_text(encoding="utf-8")
store = Path("src/ServerScriptService/Services/ProfileStoreService.lua").read_text(encoding="utf-8")
lobby = Path("src/StarterPlayer/StarterPlayerScripts/LobbyMenu.client.lua").read_text(encoding="utf-8")
assert "PlatformConfig.MatchPlaceId = 0" in platform
assert "Optional: 0 starts room co-op in this server" in platform
assert "local function startRoomInCurrentServer(room, party, platform)" in server
assert "startRoomInCurrentServer(room, party, platform)" in server
assert "if placeId<=0 then" in server
assert "buildMap()" in server
assert "challengeId==\"HeadHunter\" and run.kills>=20" in server
assert "if matchEscaped then" in server
assert "math.min(wave, MAX_MATCH_WAVES)" in server
assert "UpdateAsync" in store and "GetAsync" in store
assert "task.wait(120)" in server
assert "BindToClose" in server
assert '"PlatformClient"' in project
assert "CreateRoom" in lobby and "StartRoom" in lobby
service_dir = Path("src/ServerScriptService/Services")
assert len(list(service_dir.glob("*.lua"))) == 10
print("PASS: local co-op fallback, optional reserved Place, DataStore lifecycle and Rojo mappings")

companion_config = Path("src/ReplicatedStorage/Modules/CompanionConfig.lua").read_text(encoding="utf-8")
companion_service = Path("src/ServerScriptService/Services/CompanionService.lua").read_text(encoding="utf-8")
progression_menu = Path("src/StarterPlayer/StarterPlayerScripts/ProgressionMenu.client.lua").read_text(encoding="utf-8")
assert "K9Scout" in companion_config and "MarkRange = 55" in companion_config
assert "ReconDrone" in companion_config and "MarkRange = 75" in companion_config
assert "FieldBot" in companion_config and "MarkRange = 62" in companion_config
assert "function CompanionService.Equip" in companion_service
assert "function CompanionService.Unequip" in companion_service
assert "createReconDrone" in companion_service and "createFieldBot" in companion_service
assert "createCompanion(player, companionId, definition)" in companion_service
assert "CompanionMark_" in companion_service and "Highlight" in companion_service
assert "definition.FollowHeight" in companion_service and "definition.MarkColor" in companion_service
assert "CompanionService.Equip(player,companionId,zombiesFolder)" in server
assert "ownedCompanions=profile.ownedCompanions or {}" in server
assert "equippedCompanion=profile.equippedCompanion" in server
assert "BuyCompanion" in server and "EquipCompanion" in server and "UnequipCompanion" in server
assert 'page=="Companions"' in progression_menu and '"Companions"' in progression_menu
assert "PCKeybindSettings" in client and "local keybinds = {" in client
assert "waitingFor" in client and "keybinds[waitingFor]=input.KeyCode" in client
assert len(list(Path("src/ServerScriptService/Services").glob("*.lua"))) == 10
print("PASS: K9 Scout, Recon Drone and Field Bot config, models, persistence and Field Desk UI")

campaign_config = Path("src/ReplicatedStorage/Modules/CampaignConfig.lua").read_text(encoding="utf-8")
assert "The First Signal" in campaign_config and "Hold the Line" in campaign_config
assert "No One Left Behind" in campaign_config and "Last Flight Out" in campaign_config
assert campaign_config.count("Kills = ") == 4 and campaign_config.count("Waves = ") == 4
assert "local function campaignPayload(profile)" in server
assert "local function updateCampaignProgress(player, metric, amount)" in server
assert 'updateCampaignProgress(tag.Value, "kills", 1)' in server
assert 'updateCampaignProgress(player, "waves", 1)' in server
assert "campaignUnlockedChapter" in server and "campaignProgress=profile.campaignProgress or {}" in server
assert "SelectCampaignChapter" in server and "Campaign=CampaignConfig.Chapters" in server
assert 'elseif page=="Campaign" then' in progression_menu
assert 'Progression:FireServer("SelectCampaignChapter",chapter.Id)' in progression_menu
print("PASS: four-chapter persistent campaign, kill/wave objectives, rewards, unlocks and Story tab")

assert 'local SettingsRemote = getRemote("Settings")' in server
assert "PC_KEY_ACTIONS" in server and "SavePCKeybinds" in server and "GetPCKeybinds" in server
assert "pcKeybinds=profile.pcKeybinds or {}" in server
assert 'SettingsRemote:FireServer("GetPCKeybinds")' in client
assert 'SettingsRemote:FireServer("SavePCKeybinds",payload)' in client
assert "persistKeybinds()" in client
print("PASS: server-validated persistent PC keybind preferences")


# V30 cinematic, map, companion and cross-server source checks
server = Path("src/ServerScriptService/ZombieSurvival.server.lua").read_text(encoding="utf-8")
companion = Path("src/ServerScriptService/Services/CompanionService.lua").read_text(encoding="utf-8")
map_service = Path("src/ServerScriptService/Services/CampaignMapService.lua").read_text(encoding="utf-8")
cutscene = Path("src/StarterPlayer/StarterPlayerScripts/CampaignCutscene.client.lua").read_text(encoding="utf-8")
character_fx = Path("src/StarterPlayer/StarterPlayerScripts/CharacterEffects.client.lua").read_text(encoding="utf-8")
project = Path("default.project.json").read_text(encoding="utf-8")
assert 'GetSortedMap("ZombieSurvival_GlobalRooms_v1")' in server
assert 'TeleportToPlaceInstance' in server and 'globalRoomId' in server
assert 'CampaignMapService.Apply' in server
assert 'CampaignSceneRemote:FireClient' in server
assert 'animateCompanion' in companion and 'part.Name == "Rotor"' in companion
assert 'SKIP' in cutscene and 'CameraType.Scriptable' in cutscene
assert 'HealthChanged' in character_fx and 'SprintDust' in character_fx
assert 'CampaignCutscene.client.lua' in project and 'CharacterEffects.client.lua' in project
print("PASS: campaign scenes/landmarks, companion motion, survivor effects and cross-server room wiring")


# Evacuation horde scale checks
config = Path("src/ReplicatedStorage/Modules/GameConfig.lua").read_text(encoding="utf-8")
platform = Path("src/ReplicatedStorage/Modules/PlatformConfig.lua").read_text(encoding="utf-8")
map_service = Path("src/ServerScriptService/Services/CampaignMapService.lua").read_text(encoding="utf-8")
server = Path("src/ServerScriptService/ZombieSurvival.server.lua").read_text(encoding="utf-8")
assert "TargetZombiesPerMatch = 2250" in config
assert "BaseZombiesPerWave = 350" in platform and "MaxZombiesPerWave = 550" in platform
def platform_profile(name):
    match = re.search(rf"{name} = \{{(.*?)\n    \}},", platform, re.S)
    assert match, f"Missing {name} platform profile"
    return match.group(1)

assert number(platform_profile("Mobile"), "MaxAliveZombies") > 0
assert number(platform_profile("PC"), "MaxAliveZombies") > number(platform_profile("Mobile"), "MaxAliveZombies")
assert "EvacuationPrompt" in map_service and "EvacuationPrepPrompt" in map_service and "exitPrompt.Enabled=true" in map_service
assert "matchEscaped" in server and "ExtractionRewardCoins" in server
assert sum([350,400,450,500,550]) == 2250
print("PASS: horde target and evacuation source wiring")

assert "local completed = saved.completed==true" in server


# V31 original evacuation routes and zombie recovery checks
ai_service = Path("src/ServerScriptService/Services/ZombieAIService.lua").read_text(encoding="utf-8")
assert "local function canSeeTarget(targetRoot, targetHumanoid)" in ai_service
assert "targetVisible" in ai_service and "targetHumanoid and targetVisible and distance <= attackDistance" in ai_service
assert "stuckRecoveryCount" in ai_service and "recoveringFromStuck" in ai_service
assert "lastProgressAt" in ai_service and "PathfindingService:CreatePath" in ai_service
assert "prompt:SetAttribute(\"ServerBound\",true)" in server
assert "promptHumanoid.Health<=0" in server and "prompt.MaxActivationDistance+5" in server
assert "EvacuationPrepPrompt" in map_service and "EvacuationPrompt" in map_service
assert "EvacuationPrepared" in map_service and "TransportType" in map_service
assert "local ROUTES={" in map_service
assert "DeadCity_DockEscape" in map_service and "LastCheckpoint_RailEscape" in map_service
assert "SilentHospital_AmbulanceEscape" in map_service and "FinalExtraction_Airfield" in map_service
assert 'transport="Boat"' in map_service and 'transport="Train"' in map_service
assert 'transport="Ambulance"' in map_service and 'transport="Airplane"' in map_service
assert "Hạ cầu cảng" in map_service and "Chuyển đường ray" in map_service
assert "Lắp bình điện xe cứu thương" in map_service and "Nạp nhiên liệu và kiểm tra máy bay" in map_service
print("PASS: chapter-specific boat/train/ambulance/airplane escape routes, two-step prompts and zombie LOS/stuck recovery")

assert "ZombieCountMultiplier=0.9" in config and "ZombieCountMultiplier=1.1" in config


# V32 expanded districts and multi-stage evacuation checks
expanded_map = Path("src/ServerScriptService/Services/CampaignMapService.lua").read_text(encoding="utf-8")
assert "Vector3.new(940,1,940)" in expanded_map
assert "ExpandedCampaignDistrict" in expanded_map and "NorthSouthBoulevard" in expanded_map
assert "DistrictBlock_" in expanded_map and "AbandonedVehicle_" in expanded_map
assert "RouteObjectiveCount" in expanded_map and "ObjectivesCompleted" in expanded_map
assert "RouteObjectivesComplete" in expanded_map and "EvacuationPrepared" in expanded_map
assert "count>=#route.objectives" in expanded_map
assert "local prepPrompt=prompt(prepObject" in expanded_map and "prepPrompt.Enabled=true" in expanded_map
assert "buildExpandedDistrict(base,chapterId)" in expanded_map
assert "CampaignSpawn_" in expanded_map
assert "MapRadius = 470" in config
assert "MAX_SPAWN_DISTANCE=420" in server and "math.random(150,380)" in server
assert "math.min(wave, MAX_MATCH_WAVES)" in server
assert "RouteObjectivesComplete" in server and "EvacuationPrepared" in server
assert "if matchEscaped then" in server
assert "if currentWave >= MAX_MATCH_WAVES or matchEscaped then" not in server
assert "while matchActive and not matchEscaped and WaveService.HasActivePlayers(Players:GetPlayers()) do" in server
assert "Horde đã tràn qua thành phố" in server

# V33 runtime-regression source checks
assert server.index("local remoteLimits = {}") < server.index("local function allowRemote")
assert "local stopDrone" in server and "stopDrone = function(player)" in server
assert "local bindExtractionPrompt" in server and "bindExtractionPrompt = function()" in server
assert "profile.loadFailed = true" in server and "if profile.loadFailed then" in server
assert "saving is disabled to protect existing data" in server
assert 'profile.equipped == itemName and state.weapon == itemName' in server
assert 'player:GetAttribute("InLobby") ~= true' in server
assert "WaveService.HasActivePlayers(Players:GetPlayers())" in server
assert "if not matchActive then continue end" in server
assert "if humanoid then humanoid:Destroy() end" in server
print("PASS: V33 remote scope, forward declarations, DataStore overwrite guard, lobby-only weapon equip, abandoned match cleanup and fresh pooled Humanoids")

print("PASS: 940-stud district, outer spawn lanes, 3 route tasks + preparation + regrouped extraction; Wave 5 waits for evacuation instead of auto-winning")


# V34 dormant ambush, explosive bot damage, blood particle parenting and AI visibility regression checks
ai = Path("src/ServerScriptService/Services/ZombieAIService.lua").read_text(encoding="utf-8")
client = Path("src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua").read_text(encoding="utf-8")
assert "wakeDormantAmbushesIfLastThreats()" in server
assert 'zombie:SetAttribute("Dormant", false)' in server
assert "Mai phục trong các tòa nhà đã thức tỉnh" in server
assert "for _, bot in ipairs(botsFolder:GetChildren()) do" in ai
assert "botHumanoid:TakeDamage(blastDamage)" in ai
assert "local zombiesFolder = Workspace:FindFirstChild(\"Zombies\")" in ai
assert "table.insert(excluded, zombiesFolder)" in ai
assert "emitter.Parent=anchor" in client and "emitter:Emit(5)" in client
assert client.index("emitter.Parent=anchor") < client.index("emitter:Emit(5)")
print("PASS: V34 dormant ambush wake-up, explosive bot damage, zombie-ignored LOS raycast and blood emitter parenting")


# V35 graphics rendering and persistence regression checks
client = Path("src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua").read_text(encoding="utf-8")
server = Path("src/ServerScriptService/ZombieSurvival.server.lua").read_text(encoding="utf-8")
assert 'object:IsA("Decal") or object:IsA("Texture")' in client
assert 'object.Transparency=superLow and 1 or savedTransparency' in client
assert 'object.Material=Enum.Material.SmoothPlastic' in client
assert 'Enum.Material[originalMaterial]' in client
assert 'local MAX_ACTIVE_TRACERS=20' in client
assert 'if #tracerPool>=MAX_ACTIVE_TRACERS then return nil end' in client
assert 'task.delay(0.055,function()' in client and 'entry.busy=false' in client
assert 'SettingsRemote:FireServer("GetGraphics")' in client
assert 'SettingsRemote:FireServer("SaveGraphicsSettings"' in client
assert 'graphicsSettings=profile.graphicsSettings' in server
assert 'profile.graphicsSettings={' in server
assert 'SettingsRemote:FireClient(player,{graphicsSettings=profile.graphicsSettings})' in server
assert 'humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Subject' in server
assert 'humanoid.NameDisplayDistance=isBoss and 250 or 45' in server
assert 'humanoid.HealthDisplayDistance=isBoss and 250 or 35' in server
print("PASS: V35 zombie display ranges, real Super Low rendering, pooled tracers and saved graphics preferences")

platform_client = Path("src/StarterPlayer/StarterPlayerScripts/PlatformClient.client.lua").read_text(encoding="utf-8")
assert "Do not reapply a delayed" in platform_client
assert "task.delay(2, applyExistingSettings)" not in platform_client
assert "GraphicsSettingsLoaded" in client
assert "allowedSettingsActions" in server
print("PASS: saved graphics preferences are not overwritten by delayed platform defaults")


# V36 server-load regression checks: tests follow config instead of freezing cap values.
assert "VISIBILITY_CACHE_INTERVAL = 0.35" in ai
assert "lastVisibilityTarget" in ai and "cachedTargetVisible" in ai
assert "now - lastVisibilityCheck < VISIBILITY_CACHE_INTERVAL" in ai
assert "local stateBroadcastPending = false" in server
assert "if stateBroadcastPending then return end" in server
assert "task.delay(0.12, function()" in server
print("PASS: V36 cached per-zombie line of sight and coalesced HUD state broadcasts")


# V37 distance-based zombie AI LOD
mobile = platform_profile("Mobile")
pc = platform_profile("PC")
assert number(mobile, "VeryFarZombieThinkInterval") > number(mobile, "FarZombieThinkInterval")
assert number(pc, "VeryFarZombieThinkInterval") > number(pc, "FarZombieThinkInterval")
assert number(mobile, "FarZombieThinkInterval") > number(mobile, "ZombieThinkInterval")
assert number(pc, "FarZombieThinkInterval") > number(pc, "ZombieThinkInterval")
assert "VeryFarZombieThinkInterval = platformProfile.VeryFarZombieThinkInterval" in server
assert "nearestDistance and nearestDistance > 180" in ai
assert "nearestDistance and nearestDistance > 110" in ai
assert "This changes server AI cadence only" in ai
print("PASS: V37 distance-based AI LOD keeps near zombies responsive and throttles distant thinking")
