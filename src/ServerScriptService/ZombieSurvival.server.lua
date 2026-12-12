-- ZombieSurvival.server.lua
-- Place in ServerScriptService. Server owns waves, zombie damage, ammo and rewards.

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))
local WeaponConfig = require(Modules:WaitForChild("WeaponConfig"))
local ProgressionConfig = require(Modules:WaitForChild("ProgressionConfig"))
local CompanionConfig = require(Modules:WaitForChild("CompanionConfig"))
local CampaignConfig = require(Modules:WaitForChild("CampaignConfig"))
local PlatformConfig = require(Modules:WaitForChild("PlatformConfig"))
local Services = script.Parent:WaitForChild("Services")
local ZombieService = require(Services:WaitForChild("ZombieService"))
local ZombieAIService = require(Services:WaitForChild("ZombieAIService"))
local ZombieSensesService = require(Services:WaitForChild("ZombieSensesService"))
local WeaponService = require(Services:WaitForChild("WeaponService"))
local ClassService = require(Services:WaitForChild("ClassService"))
local BotService = require(Services:WaitForChild("BotService"))
local WaveService = require(Services:WaitForChild("WaveService"))
local ProfileStoreService = require(Services:WaitForChild("ProfileStoreService"))
local CompanionService = require(Services:WaitForChild("CompanionService"))
local CampaignMapService = require(Services:WaitForChild("CampaignMapService"))
local PlayerStore = ProfileStoreService.new(DataStoreService, "ZombieSurvival_PlayerData_v2")
local DEFAULT_WEAPON = "Rifle"
local MAX_DAMAGE_LEVEL = 5
local PC_KEY_ACTIONS = {Aim=true, Reload=true, Melee=true, Skill=true, Grenade=true, Flashlight=true, Slot1=true, Slot2=true, Slot3=true}

local remotes = ReplicatedStorage:FindFirstChild("ZombieRemotes") or Instance.new("Folder")
remotes.Name = "ZombieRemotes"
remotes.Parent = ReplicatedStorage

local function getRemote(name)
    local remote = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = remotes
    return remote
end

local FireRemote = getRemote("Fire")
local ReloadRemote = getRemote("Reload")
local StateRemote = getRemote("State")
local ShopRemote = getRemote("Shop")
local ClassRemote = getRemote("Class")
local DifficultyRemote = getRemote("Difficulty")
local BotRemote = getRemote("Bots")
local EffectsRemote = getRemote("Effects")
local DroneRemote = getRemote("Drone")
local LobbyRemote = getRemote("Lobby")
local ProgressionRemote = getRemote("Progression")
local MatchmakingRemote = getRemote("Matchmaking")
local UtilityRemote = getRemote("Utility")
local SettingsRemote = getRemote("Settings")
local CampaignSceneRemote = getRemote("CampaignScene")

local zombiesFolder = Workspace:FindFirstChild("Zombies") or Instance.new("Folder")
zombiesFolder.Name = "Zombies"
zombiesFolder.Parent = Workspace
local zombiePoolFolder = ServerStorage:FindFirstChild("ZombiePool") or Instance.new("Folder")
zombiePoolFolder.Name = "ZombiePool"; zombiePoolFolder.Parent = ServerStorage
local zombiePool, zombieDiedConnections = {}, {}
local pooledZombieCount = 0
local MAX_POOLED_ZOMBIES = GameConfig.MaxPooledZombies or 40 -- global pool fallback; platform profile overrides this per match
local ZOMBIE_COLLISION_GROUP = "ZombieGroup"
pcall(function() PhysicsService:RegisterCollisionGroup(ZOMBIE_COLLISION_GROUP) end)
pcall(function() PhysicsService:CollisionGroupSetCollidable(ZOMBIE_COLLISION_GROUP,ZOMBIE_COLLISION_GROUP,false) end)
local remoteLimits = {}
local function allowRemote(player,key,interval)
    if not player or not player:IsA("Player") then return false end
    local now=os.clock(); local bucket=remoteLimits[player]
    if not bucket then bucket={}; remoteLimits[player]=bucket end
    if now-(bucket[key] or 0)<interval then return false end
    bucket[key]=now; return true
end

local combatState, profiles = {}, {}
local stopDrone
local bindExtractionPrompt
local currentWave, aliveZombies = 0, 0
local doorDamageTimes = {}
local MAX_MATCH_WAVES = 5
local matchActive = false
local matchEscaped = false
local activeMatchChapter = 1
local activeMapId = "CityRuins"
local globalRoomMap
pcall(function() globalRoomMap = MemoryStoreService:GetSortedMap("ZombieSurvival_GlobalRooms_v1") end)
local publishRooms
local lobbyRooms = {}
local playerRoom = {}
local roomSequence = 0
local removeFromRoom
local matchStats = {}
local sessionLoadouts = {}
local missions = {}
local classCooldowns = {}
local difficultyVotes = {}
local botCountByOwner = {}
local botsFolder = Workspace:FindFirstChild("SurvivorBots") or Instance.new("Folder")
botsFolder.Name = "SurvivorBots"
botsFolder.Parent = Workspace
local currentDifficulty = "Normal"

local function weaponData(player)
    local state = combatState[player]
    return WeaponService.GetDefinition(WeaponConfig, state and state.weapon, DEFAULT_WEAPON)
end

local function damageZombieDoor(door, zombieType)
    if not door or not door.Parent or door:GetAttribute("ZombieBreakableDoor") ~= true then return end
    local now = os.clock()
    if now - (doorDamageTimes[door] or 0) < 0.65 then return end
    doorDamageTimes[door] = now
    local damage = (zombieType == "Tank" or zombieType == "Boss") and 45 or 24
    local health = (door:GetAttribute("DoorHealth") or 120) - damage
    door:SetAttribute("DoorHealth", health)
    if health <= 0 then
        door:SetAttribute("ZombieBreakableDoor", false)
        doorDamageTimes[door] = nil
        door:Destroy()
    end
end

-- Simple visible weapon model and class badge on each survivor.
local CLASS_COLORS = {
    Assault=Color3.fromRGB(75,95,58), Gunslinger=Color3.fromRGB(116,91,57),
    Hellraiser=Color3.fromRGB(120,63,48), Slasher=Color3.fromRGB(91,75,62),
    Medic=Color3.fromRGB(65,105,91), Fixer=Color3.fromRGB(93,102,67),
    Exterminator=Color3.fromRGB(130,83,43), Dronemaster=Color3.fromRGB(64,91,112),
    Vanguard=Color3.fromRGB(72,78,88), Scout=Color3.fromRGB(104,111,73),
    Engineer=Color3.fromRGB(91,86,65), Commando=Color3.fromRGB(80,88,70),
}
local function makeVisualWeld(a, b)
    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = a, b
    weld.Parent = a
end

local function updateCharacterAppearance(player)
    local character = player.Character
    local profile = profiles[player]
    if not character or not profile then return end

    local oldWeapon = character:FindFirstChild("EquippedWeaponVisual")
    if oldWeapon then oldWeapon:Destroy() end
    local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
    if hand and hand:IsA("BasePart") then
        local model = Instance.new("Model")
        model.Name = "EquippedWeaponVisual"
        model.Parent = character
        local heavy = profile.equipped == "RocketLauncher" or profile.equipped == "HeavyMG" or profile.equipped == "Flamethrower"
        local wide = profile.equipped == "Shotgun" or profile.equipped == "AutoShotgun"
        local size = heavy and 1.3 or (wide and 1.12 or 1)
        local base = hand.CFrame * CFrame.new(0,-0.12,-0.72) * CFrame.Angles(0,math.rad(90),0)
        local function addPart(name, dimensions, offset, color)
            local part = Instance.new("Part")
            part.Name = name
            part.Size = dimensions
            part.Color = color
            part.Material = Enum.Material.Metal
            part.Anchored = false
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.Massless = true
            part.CFrame = base * CFrame.new(offset)
            part.Parent = model
            if not model.PrimaryPart then
                model.PrimaryPart = part
            else
                makeVisualWeld(model.PrimaryPart, part)
            end
            return part
        end
        local skinName=profile.equippedSkin or "FieldOlive"
        local skinColors={FieldOlive=Color3.fromRGB(43,47,43),DesertTan=Color3.fromRGB(125,105,75),UrbanGrey=Color3.fromRGB(75,80,82),RustRed=Color3.fromRGB(100,48,42),VeteranBlack=Color3.fromRGB(24,26,27)}
        local metal = skinColors[skinName] or Color3.fromRGB(43,47,43)
        local wood = Color3.fromRGB(91,75,52)
        addPart("Receiver",Vector3.new(0.22,0.24,0.72*size),Vector3.new(0,0,0),metal)
        addPart("Barrel",Vector3.new(0.09,0.09,0.78*size),Vector3.new(0,0,-0.47*size),metal)
        addPart("Stock",Vector3.new(0.16,0.17,0.42*size),Vector3.new(0,0,0.53*size),wood)
        addPart("Grip",Vector3.new(0.13,0.28,0.16),Vector3.new(0,-0.20,0.12),wood)
        makeVisualWeld(hand, model.PrimaryPart)
    end

    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    if torso and torso:IsA("BasePart") then
        local oldBadge = character:FindFirstChild("ClassInsignia")
        if oldBadge then oldBadge:Destroy() end
        local badge = Instance.new("Part")
        badge.Name = "ClassInsignia"
        badge.Size = Vector3.new(0.72,0.48,0.08)
        badge.Color = CLASS_COLORS[profile.class] or CLASS_COLORS.Assault
        badge.Material = Enum.Material.SmoothPlastic
        badge.Anchored = false
        badge.CanCollide = false
        badge.CanTouch = false
        badge.CanQuery = false
        badge.Massless = true
        badge.CFrame = torso.CFrame * CFrame.new(0.42,0.12,-torso.Size.Z/2-0.045)
        badge.Parent = character
        makeVisualWeld(torso,badge)
        local stripe = Instance.new("Part")
        stripe.Name = "ClassStripe"
        stripe.Size = Vector3.new(0.10,0.34,0.025)
        stripe.Color = Color3.fromRGB(210,194,145)
        stripe.Material = Enum.Material.SmoothPlastic
        stripe.Anchored = false
        stripe.CanCollide = false
        stripe.CanTouch = false
        stripe.CanQuery = false
        stripe.Massless = true
        stripe.CFrame = badge.CFrame * CFrame.new(-0.22,0,-0.052)
        stripe.Parent = character
        makeVisualWeld(badge,stripe)
    end
end

local function getClassLevel(xp)
    return math.floor(math.sqrt(math.max(0, xp or 0) / 100)) + 1
end

local function getWeaponLevel(xp)
    return math.floor(math.sqrt(math.max(0, xp or 0) / 150)) + 1
end

local function profilePayload(player, message)
    local profile = profiles[player]
    local stats = player:FindFirstChild("leaderstats")
    if not profile or not stats then return end
    local owned = {}
    for name, value in pairs(profile.unlocked) do
        if value then table.insert(owned, name) end
    end
    table.sort(owned)
    ShopRemote:FireClient(player, {profile=true, coins=stats.Coins.Value, kills=stats.Kills.Value,
        unlocked=owned, equipped=profile.equipped, damageLevel=profile.damageLevel,
        maxDamageLevel=MAX_DAMAGE_LEVEL, class=profile.class or "Assault",
        droneRechargePerk=profile.droneRechargePerk==true, droneCharges=player:GetAttribute("DroneCharges") or 0,
        supplies=player:GetAttribute("Supplies") or 0, blueCoins=profile.blueCoins or 0,
        classXP=profile.classXP or {}, weaponXP=profile.weaponXP or {},
        classPerks=profile.classPerks or {}, attachments=profile.attachments or {}, weaponUpgrades=profile.weaponUpgrades or {},
        ownedSkins=profile.ownedSkins or {FieldOlive=true}, equippedSkin=profile.equippedSkin or "FieldOlive",
        equippedAttachments=profile.equippedAttachments or {}, challengeStats=profile.challengeStats or {},
        classLevel=getClassLevel((profile.classXP or {})[profile.class or "Assault"] or 0),
        weaponLevel=getWeaponLevel((profile.weaponXP or {})[profile.equipped] or 0),
        bandages=player:GetAttribute("Bandages") or 0,
        breachingCharges=player:GetAttribute("BreachingCharges") or 0, message=message or ""})
end

local function saveProfile(player)
    local profile = profiles[player]
    local stats = player:FindFirstChild("leaderstats")
    if not profile or not stats then return end
    if profile.loadFailed then
        warn("Zombie Survival save skipped: profile load failed for UserId "..tostring(player.UserId))
        return false
    end
    local data = {coins=stats.Coins.Value, blueCoins=profile.blueCoins or 0, kills=stats.Kills.Value,
        unlocked=profile.unlocked, equipped=sessionLoadouts[player] or profile.equipped, damageLevel=profile.damageLevel,
        class=profile.class or "Assault", droneRechargePerk=profile.droneRechargePerk==true,
        classXP=profile.classXP or {}, weaponXP=profile.weaponXP or {},
        classPerks=profile.classPerks or {}, attachments=profile.attachments or {}, weaponUpgrades=profile.weaponUpgrades or {},
        ownedSkins=profile.ownedSkins or {FieldOlive=true}, equippedSkin=profile.equippedSkin or "FieldOlive",
        equippedAttachments=profile.equippedAttachments or {}, challengeStats=profile.challengeStats or {},
        ownedCompanions=profile.ownedCompanions or {}, equippedCompanion=profile.equippedCompanion,
        pcKeybinds=profile.pcKeybinds or {}, graphicsSettings=profile.graphicsSettings,
        campaignUnlockedChapter=profile.campaignUnlockedChapter or 1,
        activeCampaignChapter=profile.activeCampaignChapter or 1,
        campaignProgress=profile.campaignProgress or {}}
    local ok, saved, err = pcall(function()
        return PlayerStore:Save(player.UserId, data)
    end)
    if not ok or saved ~= true then
        warn("Zombie Survival save failed: " .. tostring(ok and err or saved))
        return false
    end
    return true
end

local function campaignPayload(profile)
    local chapters = {}
    local unlocked = math.clamp(math.floor(tonumber(profile.campaignUnlockedChapter) or 1), 1, 5)
    local active = math.clamp(math.floor(tonumber(profile.activeCampaignChapter) or 1), 1, 4)
    for id, definition in pairs(CampaignConfig.Chapters) do
        local progress = profile.campaignProgress[id] or {kills=0, waves=0, completed=false}
        table.insert(chapters, {
            Id=id, Name=definition.Name, Subtitle=definition.Subtitle,
            Description=definition.Description, RecommendedMap=definition.RecommendedMap,
            Kills=definition.Kills, Waves=definition.Waves, Reward=definition.Reward,
            ProgressKills=progress.kills or 0, ProgressWaves=progress.waves or 0,
            Completed=progress.completed==true, Unlocked=id<=unlocked,
        })
    end
    table.sort(chapters, function(a,b) return a.Id < b.Id end)
    return {activeChapter=active, unlockedChapter=unlocked, chapters=chapters}
end

local function updateCampaignProgress(player, metric, amount)
    if not player or player:GetAttribute("InLobby")==true then return end
    local profile = profiles[player]
    if not profile then return end
    local chapterId = math.clamp(math.floor(tonumber(profile.activeCampaignChapter) or 1), 1, 4)
    local definition = CampaignConfig.Chapters[chapterId]
    if not definition then return end
    profile.campaignProgress = profile.campaignProgress or {}
    local progress = profile.campaignProgress[chapterId] or {kills=0, waves=0, completed=false}
    profile.campaignProgress[chapterId] = progress
    if progress.completed then return end
    if metric=="kills" then
        progress.kills = math.min(definition.Kills, (progress.kills or 0) + (amount or 1))
    elseif metric=="waves" then
        progress.waves = math.min(definition.Waves, (progress.waves or 0) + (amount or 1))
    else
        return
    end

    local completedNow = progress.kills >= definition.Kills and progress.waves >= definition.Waves
    local message = "Campaign: "..definition.Name.." • "..progress.kills.."/"..definition.Kills.." kills • "..progress.waves.."/"..definition.Waves.." waves"
    if completedNow then
        progress.completed = true
        profile.campaignUnlockedChapter = math.max(profile.campaignUnlockedChapter or 1, math.min(5, chapterId + 1))
        local stats = player:FindFirstChild("leaderstats")
        if stats and stats:FindFirstChild("Coins") then stats.Coins.Value += definition.Reward end
        if chapterId < 4 then profile.activeCampaignChapter = chapterId + 1 end
        message = "CHAPTER COMPLETE: "..definition.Name.." • +"..definition.Reward.." Yellow Coins"
        saveProfile(player)
    end
    ProgressionRemote:FireClient(player, {campaign=campaignPayload(profile), message=message})
end

local function part(parent, name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Color = color
    p.Material = material or Enum.Material.Concrete
    p.Parent = parent
    -- Low clutter should not force a navigation detour when a path is computed.
    -- Keep collision unchanged; PassThrough is a pathfinding hint, not noclip.
    local passThroughNames = {
        StreetBarricade=true, ConcreteBarrier=true, RoadMarking=true, CrossMarking=true,
        BarracksSign=true, HospitalSign=true, MilitarySign=true, ArmorySign=true,
        MedicalMark=true, MedicalCross=true, TowerPlatform=true,
    }
    if passThroughNames[name] or (size.Y <= 3 and size.X <= 16 and size.Z <= 16
        and (string.find(name,"Barrier") or string.find(name,"Marking"))) then
        local modifier = Instance.new("PathfindingModifier")
        modifier.Name = "ZombiePassThrough"
        modifier.Label = "ZombiePassThrough"
        modifier.PassThrough = true
        modifier.Parent = p
    end
    return p
end

local supplyCooldowns = {}
local LootRemote = getRemote("Loot")

local function createSupply(parent, name, position, color, actionText)
    local crate = part(parent, name, Vector3.new(5, 3, 4), position, color, Enum.Material.Metal)
    if name == "Ammo Crate" then crate:SetAttribute("UsesRemaining",GameConfig.AmmoCrateUses or 5) end
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = actionText
    prompt.ObjectText = name
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = crate

    prompt.Triggered:Connect(function(player)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if player:GetAttribute("InLobby") == true or not root or not humanoid or humanoid.Health <= 0 or (root.Position-crate.Position).Magnitude > 13 then return end
        supplyCooldowns[player] = supplyCooldowns[player] or {}
        local now = os.clock()
        if now - (supplyCooldowns[player][crate] or 0) < 20 then return end

        if name == "Ammo Crate" then
            local remaining=crate:GetAttribute("UsesRemaining") or 0
            if remaining<=0 then StateRemote:FireClient(player,{notice="Ammo crate is empty"}); prompt.Enabled=false; return end
            local state = combatState[player]
            if not state then return end
            local weapon = weaponData(player)
            local cap = weapon.StartingReserve * 2
            if state.reserve >= cap then
                StateRemote:FireClient(player, {notice="Ammo is already full"})
                return
            end
            state.reserve = math.min(cap, state.reserve + weapon.MagazineSize * 2)
            remaining-=1; crate:SetAttribute("UsesRemaining",remaining); prompt.ActionText=remaining>0 and ("Restock ammo ("..remaining.." left)") or "EMPTY"; if remaining<=0 then prompt.Enabled=false end
            StateRemote:FireClient(player, {ammo=state.ammo, reserve=state.reserve, notice="Ammo collected - "..remaining.." uses left"})
        else
            if humanoid.Health >= humanoid.MaxHealth then
                StateRemote:FireClient(player, {notice="Health is already full"})
                return
            end
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 50)
            StateRemote:FireClient(player, {notice="First aid used"})
        end
        supplyCooldowns[player][crate] = now
    end)
    return crate
end

local function createEquipmentBag(parent, position)
    local bag=part(parent,"EquipmentBag",Vector3.new(2.5,2,2.5),position,Color3.fromRGB(70,190,115),Enum.Material.Neon)
    bag:SetAttribute("Collected",false)
    local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Refill Drone charge"; prompt.ObjectText="Equipment Bag"
    prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=0.6; prompt.MaxActivationDistance=9; prompt.RequiresLineOfSight=false; prompt.Parent=bag
    prompt.Triggered:Connect(function(player)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if player:GetAttribute("InLobby") == true or not root or (root.Position-bag.Position).Magnitude>12 or bag:GetAttribute("Collected") then return end
        local charges=player:GetAttribute("DroneCharges") or 0
        if charges>=(GameConfig.DroneMaxCharges or 2) then StateRemote:FireClient(player,{notice="Drone battery is already full"}); return end
        bag:SetAttribute("Collected",true); player:SetAttribute("DroneCharges",charges+1)
        StateRemote:FireClient(player,{droneCharges=charges+1,notice="Equipment Bag: +1 Drone charge"}); bag:Destroy()
    end)
    return bag
end
local function createWeaponPickup(parent, weaponName, position, color)
    local pickup = part(parent, "WeaponPickup_"..weaponName, Vector3.new(3,1.5,2), position, color, Enum.Material.Metal)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Take "..(WeaponConfig[weaponName].DisplayName or weaponName)
    prompt.ObjectText = "Weapon Supply"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0.6
    prompt.MaxActivationDistance = 9
    prompt.RequiresLineOfSight = false
    prompt.Parent = pickup
    prompt.Triggered:Connect(function(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local state = combatState[player]
        local profile = profiles[player]
        if player:GetAttribute("InLobby") == true or not root or not state or not profile or (root.Position-pickup.Position).Magnitude > 12 then return end
        local item = WeaponConfig[weaponName]
        if not item then return end
        -- Field weapons are temporary: never add them to persistent unlocks.
        sessionLoadouts[player] = sessionLoadouts[player] or profile.equipped
        profile.equipped, state.weapon = weaponName, weaponName
        updateCharacterAppearance(player)
        state.ammo, state.reserve, state.reloading = item.MagazineSize, item.StartingReserve, false
        StateRemote:FireClient(player, {ammo=state.ammo, reserve=state.reserve, notice="Collected "..item.DisplayName})
        profilePayload(player, "Temporary weapon collected: "..item.DisplayName)
        pickup:Destroy()
    end)
    return pickup
end

local function createTierWeaponCrate(parent,tier,position)
 local palette={Tier1=Color3.fromRGB(70,95,75),Tier2=Color3.fromRGB(70,90,130),Tier3=Color3.fromRGB(135,105,45),Heavy=Color3.fromRGB(125,55,45)}
 local crate=part(parent,"WeaponCache_"..tier,Vector3.new(4,2.5,4),position,palette[tier],Enum.Material.Metal)
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Search "..tier.." cache"; prompt.ObjectText=tier.." Weapon Cache"; prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=0.7; prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false; prompt.Parent=crate
 prompt.Triggered:Connect(function(player)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); local state,profile=combatState[player],profiles[player]
  if player:GetAttribute("InLobby") == true or not root or not state or not profile or (root.Position-crate.Position).Magnitude>12 or crate:GetAttribute("Claimed") then return end
  local pool=GameConfig.LootTiers[tier]; if not pool or #pool==0 then return end
  local weaponName=pool[math.random(1,#pool)]; local item=WeaponConfig[weaponName]; if not item then return end
  crate:SetAttribute("Claimed",true); prompt.Enabled=false
   sessionLoadouts[player] = sessionLoadouts[player] or profile.equipped
   profile.equipped,state.weapon=weaponName,weaponName
  updateCharacterAppearance(player)
  state.ammo,state.reserve,state.reloading=item.MagazineSize,item.StartingReserve,false
  StateRemote:FireClient(player,{ammo=state.ammo,reserve=state.reserve,notice="Found "..item.DisplayName.." ["..tier.."]"})
  profilePayload(player,"Temporary field weapon: "..item.DisplayName); crate.Color=Color3.fromRGB(40,40,40)
 end)
 return crate
end

local function createSpecialistRemains(parent,position)
 local remains=part(parent,"SpecialistRemains",Vector3.new(2,0.8,3),position,Color3.fromRGB(65,65,58),Enum.Material.Metal)
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Search for Breaching Charge"; prompt.ObjectText="Specialist Remains"; prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=1; prompt.MaxActivationDistance=9; prompt.RequiresLineOfSight=false; prompt.Parent=remains
 prompt.Triggered:Connect(function(player)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if player:GetAttribute("InLobby") == true or not root or (root.Position-remains.Position).Magnitude>11 then return end
  local count=player:GetAttribute("BreachingCharges") or 0
  if count>=(GameConfig.BreachingChargeMax or 3) then StateRemote:FireClient(player,{notice="Breaching Charge capacity reached"}); return end
  player:SetAttribute("BreachingCharges",count+1); StateRemote:FireClient(player,{breachingCharges=count+1,notice="Found a Breaching Charge"}); remains:Destroy()
 end)
end

local function createBreachDoor(parent,position)
 local door=part(parent,"ReinforcedSecretDoor",Vector3.new(12,12,2),position,Color3.fromRGB(55,58,65),Enum.Material.Metal)
 door:SetAttribute("ZombieBreakableDoor", true)
 door:SetAttribute("DoorHealth", 180)
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Use 1 Breaching Charge"; prompt.ObjectText="Locked Secret Armory"; prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=2; prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false; prompt.Parent=door
 prompt.Triggered:Connect(function(player)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if not root or (root.Position-door.Position).Magnitude>12 then return end
  local count=player:GetAttribute("BreachingCharges") or 0
  if count<1 then StateRemote:FireClient(player,{notice="Need a Breaching Charge. Search specialist remains."}); return end
  player:SetAttribute("BreachingCharges",count-1); StateRemote:FireClient(player,{breachingCharges=count-1,notice="Secret armory opened! Heavy weapons inside."}); door:Destroy()
 end)
end

local function buildRoom(parent, name, center, width, depth, height, wallColor)
    local room = Instance.new("Folder")
    room.Name = name
    room:SetAttribute("ZombieAmbushRoom", true)
    room:SetAttribute("AmbushPosition", center + Vector3.new(0, 2, 0))
    room.Parent = parent
    local wall = 1.5
    part(room, "Floor", Vector3.new(width, 1, depth), center + Vector3.new(0, 0, 0), Color3.fromRGB(88,88,82), Enum.Material.Concrete)
    part(room, "BackWall", Vector3.new(width, height, wall), center + Vector3.new(0,height/2,-depth/2), wallColor, Enum.Material.Concrete)
    part(room, "LeftWall", Vector3.new(wall,height,depth), center + Vector3.new(-width/2,height/2,0), wallColor, Enum.Material.Concrete)
    part(room, "RightWall", Vector3.new(wall,height,depth), center + Vector3.new(width/2,height/2,0), wallColor, Enum.Material.Concrete)
    -- Front wall is split to leave a walkable doorway.
    part(room, "FrontLeft", Vector3.new(width*0.36,height,wall), center + Vector3.new(-width*0.32,height/2,depth/2), wallColor, Enum.Material.Concrete)
    part(room, "FrontRight", Vector3.new(width*0.36,height,wall), center + Vector3.new(width*0.32,height/2,depth/2), wallColor, Enum.Material.Concrete)
    part(room, "Lintel", Vector3.new(width*0.28,height*0.35,wall), center + Vector3.new(0,height*0.825,depth/2), wallColor, Enum.Material.Concrete)
    part(room, "Roof", Vector3.new(width+2,1,depth+2), center + Vector3.new(0,height+0.5,0), Color3.fromRGB(45,48,50), Enum.Material.Metal)
    if name ~= "AircraftHangar" and name ~= "ClassifiedArmory" then
    local roomDoor = part(room, "ZombieBreakableDoor", Vector3.new(width*0.26,height*0.72,wall),
        center + Vector3.new(0,height*0.36,depth/2), Color3.fromRGB(76,68,55), Enum.Material.WoodPlanks)
    roomDoor:SetAttribute("ZombieBreakableDoor", true)
    roomDoor:SetAttribute("DoorHealth", 120)
    local doorPrompt = Instance.new("ProximityPrompt")
    doorPrompt.ActionText = "Open"
    doorPrompt.ObjectText = "Barricaded Door"
    doorPrompt.KeyboardKeyCode = Enum.KeyCode.E
    doorPrompt.HoldDuration = 0.4
    doorPrompt.MaxActivationDistance = 9
    doorPrompt.RequiresLineOfSight = false
    doorPrompt.Parent = roomDoor
    doorPrompt.Triggered:Connect(function(player)
        local playerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not playerRoot or (playerRoot.Position - roomDoor.Position).Magnitude > 11 then return end
        roomDoor:SetAttribute("ZombieBreakableDoor", false)
        roomDoor.CanCollide = false
        roomDoor.Transparency = 0.65
        doorPrompt.Enabled = false
    end)
    end
    -- Invisible corner fillers flatten tiny V-shaped pockets behind interior walls.
    -- They are deliberately tucked into the wall corners, outside the doorway.
    local trapFolder = Instance.new("Folder")
    trapFolder.Name = "AntiTrapGeometry"
    trapFolder.Parent = room
    for _,sx in ipairs({-1,1}) do
        for _,sz in ipairs({-1,1}) do
            local blocker = Instance.new("Part")
            blocker.Name = "InvisibleCornerBlock"
            blocker.Size = Vector3.new(2.2, math.max(4,height-2), 2.2)
            blocker.Position = center + Vector3.new(sx*(width/2-1.4), math.max(2,(height-2)/2), sz*(depth/2-1.4))
            blocker.Anchored = true
            blocker.Transparency = 1
            blocker.CanCollide = true
            blocker.CanTouch = false
            blocker.CanQuery = true
            blocker.Parent = trapFolder
        end
    end
    return room
end

local function createZombieSpawnPoints(map, positions)
    local folder=Instance.new("Folder")
    folder.Name="ZombieSpawnPoints"
    folder.Parent=map
    for index,position in ipairs(positions) do
        local marker=Instance.new("Part")
        marker.Name=string.format("Spawn_%02d",index)
        marker.Size=Vector3.new(2,1,2)
        marker.Position=position
        marker.Anchored=true
        marker.Transparency=1
        marker.CanCollide=false
        marker.CanTouch=false
        marker.CanQuery=false
        marker.Parent=folder
    end
end

local function applyWorldAtmosphere()
    local Lighting = game:GetService("Lighting")
    Lighting.ClockTime = 17.35
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(78, 86, 104)
    Lighting.OutdoorAmbient = Color3.fromRGB(112, 119, 135)
    Lighting.EnvironmentDiffuseScale = 0.35
    Lighting.EnvironmentSpecularScale = 0.45
    pcall(function() Lighting.Technology = Enum.Technology.Future end)

    local atmosphere = Lighting:FindFirstChild("ZombieWorldAtmosphere") or Instance.new("Atmosphere")
    atmosphere.Name = "ZombieWorldAtmosphere"
    atmosphere.Density = 0.28
    atmosphere.Offset = 0.12
    atmosphere.Color = Color3.fromRGB(184, 197, 218)
    atmosphere.Decay = Color3.fromRGB(92, 105, 128)
    atmosphere.Glare = 0.18
    atmosphere.Haze = 1.25
    atmosphere.Parent = Lighting

    local color = Lighting:FindFirstChild("ZombieWorldColor") or Instance.new("ColorCorrectionEffect")
    color.Name = "ZombieWorldColor"
    color.Brightness = -0.025
    color.Contrast = 0.12
    color.Saturation = -0.12
    color.TintColor = Color3.fromRGB(211, 220, 239)
    color.Parent = Lighting

    local bloom = Lighting:FindFirstChild("ZombieWorldBloom") or Instance.new("BloomEffect")
    bloom.Name = "ZombieWorldBloom"
    bloom.Intensity = 0.22
    bloom.Size = 20
    bloom.Threshold = 1.35
    bloom.Parent = Lighting

    local rays = Lighting:FindFirstChild("ZombieWorldSunRays") or Instance.new("SunRaysEffect")
    rays.Name = "ZombieWorldSunRays"
    rays.Intensity = 0.045
    rays.Spread = 0.72
    rays.Parent = Lighting
end

local function addMapAtmosphereDetails(map, military)
    local function detail(name, size, position, color, material)
        local item = part(map, name, size, position, color, material)
        item.CanCollide = false
        item.CanTouch = false
        item.CanQuery = false
        return item
    end

    if military then
        -- Low-profile runway lights and cold floodlights make the base feel active.
        for _, z in ipairs({-165, -85, 85, 165}) do
            for _, x in ipairs({-25, 25}) do
                local lamp = detail("RunwayEdgeLight", Vector3.new(0.7, 0.45, 0.7),
                    Vector3.new(x, 0.55, z), Color3.fromRGB(100, 205, 255), Enum.Material.Neon)
                local glow = Instance.new("PointLight")
                glow.Color = lamp.Color
                glow.Brightness = 0.45
                glow.Range = 10
                glow.Shadows = false
                glow.Parent = lamp
            end
        end
        for _, pos in ipairs({Vector3.new(-205, 13, -205), Vector3.new(205, 13, -205),
            Vector3.new(-205, 13, 205), Vector3.new(205, 13, 205)}) do
            local head = detail("WatchTowerBeacon", Vector3.new(1.5, 0.8, 1.5),
                pos + Vector3.new(0, 11, 0), Color3.fromRGB(255, 174, 92), Enum.Material.Neon)
            local glow = Instance.new("PointLight")
            glow.Color = head.Color
            glow.Brightness = 0.8
            glow.Range = 18
            glow.Shadows = false
            glow.Parent = head
        end
        for i = 1, 8 do
            local x = (i % 2 == 0 and 1 or -1) * (70 + math.floor((i - 1) / 2) * 38)
            local z = -210 + (i - 1) * 58
            detail("BaseDebris", Vector3.new(5, 0.5, 2), Vector3.new(x, 0.35, z),
                Color3.fromRGB(82, 79, 67), Enum.Material.Concrete).Orientation = Vector3.new(0, i * 19, 0)
        end
        return
    end

    -- Stylized Roblox streetlights: chunky silhouettes, soft pools of light.
    for _, z in ipairs({-150, -75, 75, 150}) do
        for _, x in ipairs({-24, 24}) do
            detail("StreetLampPole", Vector3.new(0.8, 11, 0.8),
                Vector3.new(x, 5.5, z), Color3.fromRGB(55, 61, 67), Enum.Material.Metal)
            local head = detail("StreetLampGlow", Vector3.new(2.2, 0.6, 1.4),
                Vector3.new(x, 11.1, z), Color3.fromRGB(255, 202, 132), Enum.Material.Neon)
            local glow = Instance.new("PointLight")
            glow.Color = head.Color
            glow.Brightness = 0.75
            glow.Range = 22
            glow.Shadows = false
            glow.Parent = head
        end
    end

    -- Glowing broken shop signs and scattered chunky road rubble.
    for i = 1, 10 do
        local side = i % 2 == 0 and 1 or -1
        local z = -190 + i * 38
        local rubble = detail("RoadsideRubble", Vector3.new(3 + (i % 3), 0.6, 2.5),
            Vector3.new(side * (22 + (i % 2) * 5), 0.35, z),
            Color3.fromRGB(91, 91, 87), Enum.Material.Concrete)
        rubble.Orientation = Vector3.new(0, i * 27, i % 3 - 1)
    end
    for _, spec in ipairs({
        {Vector3.new(-105, 10, -124), Color3.fromRGB(255, 72, 65)},
        {Vector3.new(110, 10, -125), Color3.fromRGB(110, 190, 255)},
        {Vector3.new(0, 9, -195), Color3.fromRGB(255, 185, 95)},
    }) do
        local sign = detail("FlickerSign", Vector3.new(7, 1.2, 0.35), spec[1], spec[2], Enum.Material.Neon)
        sign.Transparency = 0.18
    end
end

local function buildMap()
    applyWorldAtmosphere()
    if Workspace:FindFirstChild("ZombieCityMap") or Workspace:FindFirstChild("ZombieMilitaryMap") then return end
    local map = Instance.new("Folder")
    map.Name = activeMapId == "MilitaryBase" and "ZombieMilitaryMap" or "ZombieCityMap"
    map.Parent = Workspace
    if activeMapId == "MilitaryBase" then
        part(map,"BaseGround",Vector3.new(520,2,520),Vector3.new(0,-1,0),Color3.fromRGB(76,82,70),Enum.Material.Grass)
        part(map,"Runway",Vector3.new(42,0.25,390),Vector3.new(0,0.15,0),Color3.fromRGB(45,48,48),Enum.Material.Asphalt)
        part(map,"Taxiway",Vector3.new(390,0.25,28),Vector3.new(0,0.17,0),Color3.fromRGB(45,48,48),Enum.Material.Asphalt)
        -- Zombie entry lanes are deliberately OUTSIDE the base perimeter.
        -- Four primary approach gates. The perimeter itself blocks sight from defenders.
        createZombieSpawnPoints(map,{
            Vector3.new(-249,2,0),Vector3.new(249,2,0),
            Vector3.new(0,2,-249),Vector3.new(0,2,249),
        })
        -- Continuous perimeter with a wide vehicle gate on the south side.
        for _,spec in ipairs({
            {Vector3.new(3,12,490),Vector3.new(-245,6,0)},
            {Vector3.new(3,12,490),Vector3.new(245,6,0)},
            {Vector3.new(490,12,3),Vector3.new(0,6,-245)},
            {Vector3.new(190,12,3),Vector3.new(-150,6,245)},
            {Vector3.new(190,12,3),Vector3.new(150,6,245)},
        }) do
            local wall=part(map,"PerimeterWall",spec[1],spec[2],Color3.fromRGB(83,91,79),Enum.Material.Concrete)
            wall.Transparency=0.08
        end
        local barracks=buildRoom(map,"Barracks",Vector3.new(-105,0,-105),66,48,18,Color3.fromRGB(91,105,87))
        part(barracks,"BarracksSign",Vector3.new(22,4,1),Vector3.new(-105,13,-129),Color3.fromRGB(53,70,53),Enum.Material.Metal)
        createSupply(barracks,"Ammo Crate",Vector3.new(-105,2,-92),Color3.fromRGB(70,95,65),"Restock ammo")
        createWeaponPickup(barracks,"SMG",Vector3.new(-88,2,-92),Color3.fromRGB(80,95,75))
        local medical=buildRoom(map,"FieldHospital",Vector3.new(105,0,-105),58,46,18,Color3.fromRGB(166,170,155))
        part(medical,"MedicalMark",Vector3.new(14,5,1),Vector3.new(105,12,-128),Color3.fromRGB(145,48,42),Enum.Material.Metal)
        createSupply(medical,"First Aid Kit",Vector3.new(105,2,-92),Color3.fromRGB(170,55,55),"Heal +50")
        local hangar=buildRoom(map,"AircraftHangar",Vector3.new(0,0,150),104,76,28,Color3.fromRGB(88,94,96))
        local hangarDoor = part(hangar,"HangarDoor",Vector3.new(42,18,2),Vector3.new(0,9,188),Color3.fromRGB(60,68,72),Enum.Material.Metal)
        hangarDoor:SetAttribute("ZombieBreakableDoor", true)
        hangarDoor:SetAttribute("DoorHealth", 240)
        for i=-2,2 do
            part(map,"CargoContainer",Vector3.new(22,9,10),Vector3.new(i*34,4.5,65),i%2==0 and Color3.fromRGB(70,91,76) or Color3.fromRGB(92,78,60),Enum.Material.Metal)
        end
        for i=1,4 do
            local tower=part(map,"WatchTower",Vector3.new(5,24,5),Vector3.new((i%2==0 and -1 or 1)*205,12,(i<=2 and -1 or 1)*205),Color3.fromRGB(62,69,60),Enum.Material.Metal)
            part(map,"TowerPlatform",Vector3.new(13,1,13),tower.Position+Vector3.new(0,10,0),Color3.fromRGB(87,83,69),Enum.Material.Metal)
            part(map,"TowerRoof",Vector3.new(15,1,15),tower.Position+Vector3.new(0,23,0),Color3.fromRGB(49,55,49),Enum.Material.Metal)
        end
        for i=1,12 do
            local x=((i%4)-1.5)*28
            local z=-185+math.floor((i-1)/4)*34
            part(map,"ConcreteBarrier",Vector3.new(14,3,3),Vector3.new(x,1.5,z),Color3.fromRGB(105,101,87),Enum.Material.Concrete)
        end
        createEquipmentBag(map,Vector3.new(-55,2,45))
        createEquipmentBag(map,Vector3.new(65,2,95))
        local station=part(map,"HordeSupplyStation",Vector3.new(6,4,4),Vector3.new(0,2,-18),Color3.fromRGB(45,115,85),Enum.Material.Metal)
        local prompt=Instance.new("ProximityPrompt")
        prompt.ActionText="Open Supply Store"; prompt.ObjectText="Horde Supply Station"
        prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=0.4; prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false; prompt.Parent=station
        prompt.Triggered:Connect(function(player)
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root and (root.Position-station.Position).Magnitude<=16 then
                StateRemote:FireClient(player,{openHordeShop=true,supplies=player:GetAttribute("Supplies") or 0,droneClass=profiles[player] and profiles[player].class=="Dronemaster"})
            end
        end)
        local spawn=Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
        spawn.Name="SurvivorSpawn"; spawn.Size=Vector3.new(12,1,12); spawn.Position=GameConfig.PlayerSpawn
        spawn.Anchored=true; spawn.Neutral=true; spawn.Transparency=0.25; spawn.Parent=Workspace
        addMapAtmosphereDetails(map, true)
        Workspace:SetAttribute("ActiveMapId","MilitaryBase")
        return
    end
    Workspace:SetAttribute("ActiveMapId","CityRuins")

    part(map, "Ground", Vector3.new(480,2,480), Vector3.new(0,-1,0), Color3.fromRGB(72,83,70), Enum.Material.Grass)
    part(map, "MainRoad", Vector3.new(34,0.3,480), Vector3.new(0,0.15,0), Color3.fromRGB(42,44,46), Enum.Material.Asphalt)
    part(map, "CrossRoad", Vector3.new(480,0.3,30), Vector3.new(0,0.17,0), Color3.fromRGB(42,44,46), Enum.Material.Asphalt)
    -- The city safe camp is a 54x54 stud defensive pocket; all lanes stay well outside it.
    -- Four main approach lanes around the city blocks; buildings provide visual cover.
    createZombieSpawnPoints(map,{
        Vector3.new(-105,2,-145),Vector3.new(105,2,-145),
        Vector3.new(-165,2,90),Vector3.new(165,2,90),
    })

    for i=-5,5 do
        if i ~= 0 then
            part(map,"RoadMarking",Vector3.new(1,0.08,12),Vector3.new(0,0.35,i*38),Color3.fromRGB(220,210,160),Enum.Material.Neon)
            part(map,"CrossMarking",Vector3.new(12,0.08,1),Vector3.new(i*38,0.35,0),Color3.fromRGB(220,210,160),Enum.Material.Neon)
        end
    end

    -- Safe survivor camp around the spawn point.
    local safe = Instance.new("Folder")
    safe.Name = "SafeZone"
    safe.Parent = map
    for _,spec in ipairs({
        {Vector3.new(52,8,2),Vector3.new(0,4,-27)},
        {Vector3.new(52,8,2),Vector3.new(0,4,27)},
        {Vector3.new(2,8,52),Vector3.new(-27,4,0)},
        {Vector3.new(2,8,52),Vector3.new(27,4,0)},
    }) do
        local fence = part(safe,"Barricade",spec[1],spec[2],Color3.fromRGB(105,75,48),Enum.Material.WoodPlanks)
        fence.Transparency = 0.12
    end
    part(safe,"CampLight",Vector3.new(2,14,2),Vector3.new(0,7,-18),Color3.fromRGB(65,65,60),Enum.Material.Metal)
    local light = Instance.new("PointLight")
    light.Brightness, light.Range, light.Color = 2, 30, Color3.fromRGB(255,220,155)
    light.Parent = safe.CampLight

    -- Hospital, with an open entrance and first-aid supply.
    local hospital = buildRoom(map,"AbandonedHospital",Vector3.new(-105,0,-100),54,46,20,Color3.fromRGB(190,195,185))
    part(hospital,"HospitalSign",Vector3.new(24,5,1),Vector3.new(-105,15,-123),Color3.fromRGB(165,45,45),Enum.Material.SmoothPlastic)
    local cross = part(hospital,"MedicalCross",Vector3.new(3,12,1.2),Vector3.new(-105,15,-122),Color3.fromRGB(245,245,235),Enum.Material.Neon)
    cross.CanCollide = false
    createSupply(hospital,"First Aid Kit",Vector3.new(-105,2,-92),Color3.fromRGB(170,55,55),"Heal +50")

    -- Military outpost with ammo.
    local base = buildRoom(map,"MilitaryOutpost",Vector3.new(110,0,-100),58,48,22,Color3.fromRGB(88,105,85))
    part(base,"MilitarySign",Vector3.new(28,4,1),Vector3.new(110,16,-124),Color3.fromRGB(55,75,55),Enum.Material.Metal)
    createSupply(base,"Ammo Crate",Vector3.new(110,2,-92),Color3.fromRGB(70,95,65),"Restock ammo")
    createWeaponPickup(base,"Shotgun",Vector3.new(120,2,-90),Color3.fromRGB(90,75,55))

    -- Survivor armory: a dedicated room with an ammunition supply point.
    local armory = buildRoom(map,"WeaponArmory",Vector3.new(0,0,-175),52,38,18,Color3.fromRGB(75,85,92))
    part(armory,"ArmorySign",Vector3.new(24,4,1),Vector3.new(0,13,-195),Color3.fromRGB(55,75,95),Enum.Material.Metal)
    createSupply(armory,"Ammo Crate",Vector3.new(0,2,-165),Color3.fromRGB(70,95,65),"Restock ammo")
    createWeaponPickup(armory,"Rifle",Vector3.new(-10,2,-165),Color3.fromRGB(70,85,105))
    createWeaponPickup(armory,"SMG",Vector3.new(10,2,-165),Color3.fromRGB(80,95,75))
    createTierWeaponCrate(armory,"Tier1",Vector3.new(-16,2,-181))
    createTierWeaponCrate(armory,"Tier2",Vector3.new(0,2,-181))
    createTierWeaponCrate(armory,"Tier3",Vector3.new(16,2,-181))
    createTierWeaponCrate(armory,"Heavy",Vector3.new(0,2,-190))

    local secret=buildRoom(map,"ClassifiedArmory",Vector3.new(185,0,-165),38,34,16,Color3.fromRGB(65,70,78))
    createBreachDoor(secret,Vector3.new(185,6,-148))
    createTierWeaponCrate(secret,"Tier2",Vector3.new(174,2,-165)); createTierWeaponCrate(secret,"Tier3",Vector3.new(185,2,-165)); createTierWeaponCrate(secret,"Heavy",Vector3.new(196,2,-165))
    createSpecialistRemains(map,Vector3.new(-145,1,65)); createSpecialistRemains(map,Vector3.new(145,1,115)); createSpecialistRemains(map,Vector3.new(55,1,-135))
    createTierWeaponCrate(map,"Tier1",Vector3.new(-28,2,35)); createTierWeaponCrate(map,"Tier2",Vector3.new(28,2,35)); createTierWeaponCrate(map,"Tier3",Vector3.new(-28,2,75)); createTierWeaponCrate(map,"Heavy",Vector3.new(28,2,75))

    -- Small enterable houses along the outer streets.
    local houseSpots = {
        Vector3.new(-100,0,85), Vector3.new(105,0,95),
        Vector3.new(-175,0,15), Vector3.new(175,0,25),
        Vector3.new(-165,0,165), Vector3.new(165,0,165),
    }
    for index,position in ipairs(houseSpots) do
        local house = buildRoom(map,"AbandonedHouse_"..index,position,30,28,14,Color3.fromRGB(105,105,100))
        if index == 2 or index == 5 then
            createSupply(house,"Ammo Crate",position+Vector3.new(0,2,0),Color3.fromRGB(70,95,65),"Restock ammo")
        end
    end

    -- Simple road-side cover and low barricades.
    for i=1,10 do
        local z = -190 + i*38
        part(map,"StreetBarricade",Vector3.new(14,3,3),Vector3.new((i%2==0 and -30 or 30),1.5,z),Color3.fromRGB(105,75,48),Enum.Material.WoodPlanks)
    end

    createEquipmentBag(map,Vector3.new(-65,2,45))
    createEquipmentBag(map,Vector3.new(95,2,70))
    createEquipmentBag(map,Vector3.new(155,2,-45))
    local station=part(map,"HordeSupplyStation",Vector3.new(6,4,4),GameConfig.HordeSupplyStationPosition or Vector3.new(0,2,-12),Color3.fromRGB(45,115,85),Enum.Material.Metal)
    local stationPrompt=Instance.new("ProximityPrompt"); stationPrompt.ActionText="Open Supply Store"; stationPrompt.ObjectText="Horde Supply Station"
    stationPrompt.KeyboardKeyCode=Enum.KeyCode.E; stationPrompt.HoldDuration=0.4; stationPrompt.MaxActivationDistance=10; stationPrompt.RequiresLineOfSight=false; stationPrompt.Parent=station
    stationPrompt.Triggered:Connect(function(player)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position-station.Position).Magnitude<=(GameConfig.HordeSupplyStationRadius or 16) then StateRemote:FireClient(player,{openHordeShop=true,supplies=player:GetAttribute("Supplies") or 0,droneClass=profiles[player] and profiles[player].class=="Dronemaster"}) end
    end)
    local spawn = Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
    spawn.Name = "SurvivorSpawn"
    spawn.Size = Vector3.new(12,1,12)
    spawn.Position = GameConfig.PlayerSpawn
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Transparency = 0.25
    spawn.Parent = Workspace
    addMapAtmosphereDetails(map, false)
end

local function isOutsideDefenseZone(position)
    local map=Workspace:FindFirstChild("ZombieMilitaryMap")
    if map then
        -- The playable base lies inside the perimeter walls at roughly +/-246 studs.
        return math.abs(position.X)>248 or math.abs(position.Z)>248
    end
    -- City Ruins safe camp: keep all spawns at least 55 studs from its center.
    return Vector3.new(position.X-GameConfig.PlayerSpawn.X,0,position.Z-GameConfig.PlayerSpawn.Z).Magnitude>=55
end

local function getOutsideSpawnPosition(preferredPosition)
    if isOutsideDefenseZone(preferredPosition) then return preferredPosition end
    local map=Workspace:FindFirstChild("ZombieMilitaryMap") or Workspace:FindFirstChild("ZombieCityMap")
    local folder=map and map:FindFirstChild("ZombieSpawnPoints")
    local markers=folder and folder:GetChildren() or {}
    local valid={}
    for _,marker in ipairs(markers) do
        if marker:IsA("BasePart") and isOutsideDefenseZone(marker.Position) then
            table.insert(valid,marker.Position)
        end
    end
    if #valid>0 then return valid[math.random(1,#valid)] end
    if Workspace:FindFirstChild("ZombieMilitaryMap") then
        local direction=Vector3.new(preferredPosition.X,0,preferredPosition.Z)
        if direction.Magnitude<1 then direction=Vector3.new(1,0,0) end
        direction=direction.Unit
        local scale=258/math.max(math.abs(direction.X),math.abs(direction.Z),0.001)
        return Vector3.new(direction.X*scale,2,direction.Z*scale)
    end
    local direction=Vector3.new(preferredPosition.X-GameConfig.PlayerSpawn.X,0,preferredPosition.Z-GameConfig.PlayerSpawn.Z)
    if direction.Magnitude<1 then direction=Vector3.new(1,0,0) end
    return GameConfig.PlayerSpawn+direction.Unit*105
end

-- Coalesce bursts caused by many zombies spawning/dying in quick succession.
-- HUD counters are cosmetic; a short delay avoids one broadcast per zombie event.
local stateBroadcastPending = false
local function sendState()
    if stateBroadcastPending then return end
    stateBroadcastPending = true
    task.delay(0.12, function()
        stateBroadcastPending = false
        StateRemote:FireAllClients({
            wave = currentWave,
            alive = aliveZombies,
            difficulty = currentDifficulty,
            ammo = nil,
            reserve = nil,
        })
    end)
end

-- Sleeping room ambushes remain part of the wave, but must never soft-lock it.
-- If every active zombie is dead and only dormant ambushers remain, wake them
-- so they path toward the survivors instead of forcing a blind room search.
local function wakeDormantAmbushesIfLastThreats()
    local activeCount, dormant = 0, {}
    for _, zombie in ipairs(zombiesFolder:GetChildren()) do
        local zombieHumanoid = zombie:FindFirstChildOfClass("Humanoid")
        if zombieHumanoid and zombieHumanoid.Health > 0 then
            if zombie:GetAttribute("Dormant") == true then
                table.insert(dormant, zombie)
            else
                activeCount += 1
            end
        end
    end
    if activeCount == 0 and #dormant > 0 then
        for _, zombie in ipairs(dormant) do
            zombie:SetAttribute("Dormant", false)
        end
        StateRemote:FireAllClients({
            notice = "Mai phục trong các tòa nhà đã thức tỉnh và đang tiến về đội. Hãy chuẩn bị!"
        })
        return true
    end
    return false
end

local function makeZombie(position, wave, zombieType, spawnOptions)
    local _, platformProfile = PlatformConfig.Get(Workspace:GetAttribute("MatchPlatform"))
    local activeCap = platformProfile.MaxAliveZombies or GameConfig.MaxAliveZombies or 28
    if aliveZombies >= activeCap then return nil end
    spawnOptions = spawnOptions or {}
    if spawnOptions.allowInterior ~= true then
        position = getOutsideSpawnPosition(position)
    end
    zombieType = zombieType or "Walker"
    local variant = GameConfig.ZombieTypes[zombieType] or GameConfig.ZombieTypes.Walker
    local pool = zombiePool[zombieType] or {}; zombiePool[zombieType] = pool
    local model = table.remove(pool)
    if model then pooledZombieCount = math.max(0, pooledZombieCount - 1) end
    if not model then model = Instance.new("Model") end
    local isBoss = zombieType == "Boss"
    model.Name = isBoss and "Mutated Brute Boss" or zombieType
    model:SetAttribute("Dormant", spawnOptions.dormant == true)

    local root = model:FindFirstChild("HumanoidRootPart")
    if not root then root=Instance.new("Part"); root.Name="HumanoidRootPart"; root.Parent=model end
    root.Size = isBoss and Vector3.new(3.5,3.5,2) or Vector3.new(2,2,1)
    root.CFrame = CFrame.new(position.X,1,position.Z); root.Transparency=1; root.Anchored=false
    root.CanCollide=false; root.CanTouch=false; root.CanQuery=false; root.CollisionGroup=ZOMBIE_COLLISION_GROUP

    local torso = model:FindFirstChild("Torso")
    if not torso then torso=Instance.new("Part"); torso.Name="Torso"; torso.Parent=model end
    torso.Size=isBoss and Vector3.new(4,4.5,2) or Vector3.new(2,2,1); torso.Position=root.Position
    torso.Color=variant.Color; torso.Material=Enum.Material.SmoothPlastic; torso.Anchored=false; torso.Transparency=0
    torso.CanCollide=false; torso.CanTouch=false; torso.CanQuery=true; torso.CollisionGroup=ZOMBIE_COLLISION_GROUP

    local head = model:FindFirstChild("Head")
    if not head then head=Instance.new("Part"); head.Name="Head"; head.Shape=Enum.PartType.Ball; head.Parent=model end
    head.Size=isBoss and Vector3.new(2.2,2.2,2.2) or Vector3.new(1.25,1.25,1.25)
    head.Position=root.Position+Vector3.new(0,isBoss and 3.1 or 1.6,0); head.Color=variant.HeadColor; head.Anchored=false; head.Transparency=0
    head.CanCollide=false; head.CanTouch=false; head.CanQuery=true; head.CollisionGroup=ZOMBIE_COLLISION_GROUP

    local function weld(a, b)
        local w = Instance.new("WeldConstraint")
        w.Part0, w.Part1 = a, b
        w.Parent = a
    end
    if not root:FindFirstChildOfClass("WeldConstraint") then weld(root,torso); weld(root,head) end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid:Destroy() end
    humanoid=Instance.new("Humanoid")
    local difficultyData = GameConfig.Difficulties[currentDifficulty] or GameConfig.Difficulties.Normal
    local healthWave = math.min(wave, MAX_MATCH_WAVES)
    humanoid.MaxHealth = (GameConfig.ZombieHealth + (healthWave - 1) * GameConfig.ZombieHealthPerWave) * variant.HealthMultiplier * (isBoss and GameConfig.BossHealthMultiplier or 1) * difficultyData.HealthMultiplier
    humanoid.Health = humanoid.MaxHealth
    humanoid.WalkSpeed = variant.WalkSpeed
    if isBoss then humanoid.DisplayName = "MUTATED BRUTE" else humanoid.DisplayName = zombieType end
    humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Subject
    humanoid.NameDisplayDistance=isBoss and 250 or 45
    humanoid.HealthDisplayDistance=isBoss and 250 or 35
    humanoid.AutoRotate=true; humanoid.BreakJointsOnDeath=false
    for _,stateType in ipairs({Enum.HumanoidStateType.Climbing,Enum.HumanoidStateType.Swimming,Enum.HumanoidStateType.Seated,Enum.HumanoidStateType.FallingDown,Enum.HumanoidStateType.Ragdoll,Enum.HumanoidStateType.Flying,Enum.HumanoidStateType.GettingUp}) do
        pcall(function() humanoid:SetStateEnabled(stateType,false) end)
    end
    humanoid.Parent = model
    local oldCreator=humanoid:FindFirstChild("creator"); if oldCreator then oldCreator:Destroy() end
    model:SetAttribute("PoolGeneration",(model:GetAttribute("PoolGeneration") or 0)+1)

    model.PrimaryPart = root
    local function visualPart(name,size,color,offset,material)
        local part=model:FindFirstChild(name)
        if not part then
            part=Instance.new("Part"); part.Name=name; part.Size=size; part.Parent=model
            part.Anchored=false; part.CanCollide=false; part.CanTouch=false; part.CanQuery=false
            local weld=Instance.new("WeldConstraint"); weld.Part0=root; weld.Part1=part; weld.Parent=part
        end
        part.Size=size; part.Color=color; part.Material=material or Enum.Material.Metal
        part.Transparency=0; part.CFrame=root.CFrame*CFrame.new(offset)
        return part
    end
    if zombieType=="Charger" then
        visualPart("FrontArmor",Vector3.new(2.2,1.7,0.45),Color3.fromRGB(55,65,75),Vector3.new(0,0.4,-0.72))
    elseif zombieType=="Spitter" then
        visualPart("HazmatTank",Vector3.new(1.15,1.25,0.65),Color3.fromRGB(185,170,45),Vector3.new(0,0.2,0.72))
    elseif zombieType=="Bomber" then
        local pack=visualPart("ExplosivePack",Vector3.new(1.1,1.1,0.45),Color3.fromRGB(80,45,38),Vector3.new(0,0.1,0.75))
        local lamp=pack:FindFirstChild("WarningLamp")
        if not lamp then
            lamp=Instance.new("PointLight"); lamp.Name="WarningLamp"; lamp.Color=Color3.fromRGB(255,25,15); lamp.Range=7; lamp.Parent=pack
        end
        local generation=model:GetAttribute("PoolGeneration")
        task.spawn(function()
            while model.Parent==zombiesFolder and model:GetAttribute("PoolGeneration")==generation and humanoid.Health>0 do
                lamp.Enabled=not lamp.Enabled
                task.wait(0.22)
            end
            lamp.Enabled=false
        end)
    elseif zombieType=="Screamer" then
        visualPart("ScreamerCollar",Vector3.new(1.5,0.35,1.2),Color3.fromRGB(175,165,125),Vector3.new(0,-0.65,0))
    end
    ZombieService.Tag(model, zombieType, isBoss)
    model.Parent = zombiesFolder
    root:SetNetworkOwner(nil)
    aliveZombies += 1
    sendState()

    local oldDied=zombieDiedConnections[model]
    if oldDied then oldDied:Disconnect(); zombieDiedConnections[model]=nil end
    local counted = false
    zombieDiedConnections[model]=humanoid.Died:Connect(function()
        if counted then return end
        counted = true
        aliveZombies = math.max(0, aliveZombies - 1)
        local tag = humanoid:FindFirstChild("creator")
        if tag and tag.Value and tag.Value:IsA("Player") then
            local stats = tag.Value:FindFirstChild("leaderstats")
            if stats then
                stats.Kills.Value += 1
                local difficultyData = GameConfig.Difficulties[currentDifficulty] or GameConfig.Difficulties.Normal
                local baseReward = isBoss and GameConfig.BossReward or 10
                stats.Coins.Value += math.floor(baseReward * difficultyData.RewardMultiplier)
                if matchStats[tag.Value] then matchStats[tag.Value].kills += 1 end
                updateCampaignProgress(tag.Value, "kills", 1)
                local weaponName = combatState[tag.Value] and combatState[tag.Value].weapon
                if weaponName and profiles[tag.Value] then
                    local xp = profiles[tag.Value].weaponXP
                    xp[weaponName] = (xp[weaponName] or 0) + (isBoss and 30 or 5)
                end
            end
        end
        local killer = tag and tag.Value
        if killer and killer:IsA("Player") and missions[killer] then
            local mission = missions[killer]
            if mission.type == "KillZombies" and not mission.completed then
                mission.progress = math.min(mission.target, mission.progress + 1)
                if mission.progress >= mission.target then
                    mission.completed = true
                    local stats = killer:FindFirstChild("leaderstats")
                    if stats then stats.Coins.Value += GameConfig.MissionReward end
                    StateRemote:FireClient(killer, {mission={type=mission.type, progress=mission.progress, target=mission.target, completed=true, reward=GameConfig.MissionReward}})
                else
                    StateRemote:FireClient(killer, {mission={type=mission.type, progress=mission.progress, target=mission.target, completed=false}})
                end
            end
        end
        sendState()
        task.delay(2,function()
            if not model.Parent or humanoid.Health>0 then return end
            model.Parent=nil
            for _,piece in ipairs({root,torso,head}) do piece.Anchored=true; piece.Transparency=1 end
            local bucket=zombiePool[zombieType] or {}; zombiePool[zombieType]=bucket
            local _, poolProfile = PlatformConfig.Get(Workspace:GetAttribute("MatchPlatform"))
            local poolLimit = poolProfile.MaxPooledZombies or MAX_POOLED_ZOMBIES
            -- The limit is shared across all zombie types, not repeated per type.
            if pooledZombieCount < poolLimit then
                model.Parent=zombiePoolFolder
                table.insert(bucket,model)
                pooledZombieCount += 1
            else
                model:Destroy()
            end
        end)
    end)

    local runtimeConfig = table.clone(GameConfig)
    runtimeConfig.ZombieThinkInterval = platformProfile.ZombieThinkInterval or GameConfig.ZombieThinkInterval
    runtimeConfig.FarZombieThinkInterval = platformProfile.FarZombieThinkInterval or (runtimeConfig.ZombieThinkInterval * 1.35)
    runtimeConfig.VeryFarZombieThinkInterval = platformProfile.VeryFarZombieThinkInterval or (runtimeConfig.FarZombieThinkInterval * 1.4)
    runtimeConfig.PathRecomputeInterval = platformProfile.PathRecomputeInterval or 5
    runtimeConfig.MaxConcurrentPathComputes = platformProfile.MaxConcurrentPathComputes or 4
    ZombieAIService.Start(
        model,
        humanoid,
        root,
        zombieType,
        variant,
        runtimeConfig,
        botsFolder,
        function()
            return GameConfig.Difficulties[currentDifficulty] or GameConfig.Difficulties.Normal
        end,
        function(screamPosition)
            StateRemote:FireAllClients({notice="SCREAMER ALERT! Horde incoming!"})
            for i=1,3 do
                local angle=math.rad(i*120)
                local spawnAt=screamPosition+Vector3.new(math.cos(angle)*16,0,math.sin(angle)*16)
                makeZombie(spawnAt,wave,"Runner")
            end
        end,
        damageZombieDoor
    )
    return model
end

local function removeBots(owner)
    for _,bot in ipairs(botsFolder:GetChildren()) do
        if bot:GetAttribute("OwnerUserId") == owner.UserId then bot:Destroy() end
    end
end

local function spawnBots(owner, count)
    removeBots(owner)
    botCountByOwner[owner] = count
    local character = owner.Character
    local ownerRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not ownerRoot then return false end
    for index=1,count do
        local model = Instance.new("Model")
        model.Name = owner.Name.."_SupportBot_"..index
        model:SetAttribute("IsSurvivorBot", true)
        model:SetAttribute("OwnerUserId", owner.UserId)
        local root = Instance.new("Part")
        root.Name = "HumanoidRootPart"
        root.Size = Vector3.new(2,2,1)
        root.Position = ownerRoot.Position + Vector3.new((index-3)*4,2,6)
        root.Transparency = 1
        root.CanCollide = false
        root.Parent = model
        local torso = Instance.new("Part")
        torso.Name = "Torso"
        torso.Size = Vector3.new(2,2,1)
        torso.Position = root.Position
        torso.Color = Color3.fromRGB(65,95,125)
        torso.Parent = model
        local head = Instance.new("Part")
        head.Name = "Head"
        head.Shape = Enum.PartType.Ball
        head.Size = Vector3.new(1.2,1.2,1.2)
        head.Position = root.Position + Vector3.new(0,1.6,0)
        head.Color = Color3.fromRGB(205,175,145)
        head.Parent = model
        local weldA = Instance.new("WeldConstraint"); weldA.Part0=root; weldA.Part1=torso; weldA.Parent=root
        local weldB = Instance.new("WeldConstraint"); weldB.Part0=root; weldB.Part1=head; weldB.Parent=root
        local humanoid = Instance.new("Humanoid")
        humanoid.MaxHealth = 120
        humanoid.Health = 120
        model:SetAttribute("Bandages", GameConfig.StartingBandages or 6)
        humanoid.WalkSpeed = 14
        humanoid.DisplayName = "Survivor "..index
        humanoid.Parent = model
        model.PrimaryPart = root
        model.Parent = botsFolder
        pcall(function() root:SetNetworkOwner(nil) end)
        task.spawn(function()
            local lastShot = 0
            while model.Parent and humanoid.Health > 0 and owner.Parent do
                local currentOwnerCharacter = owner.Character
                local currentOwnerRoot = currentOwnerCharacter and currentOwnerCharacter:FindFirstChild("HumanoidRootPart")
                local currentOwnerHumanoid = currentOwnerCharacter and currentOwnerCharacter:FindFirstChildOfClass("Humanoid")
                if not currentOwnerRoot then break end
                if currentOwnerHumanoid and currentOwnerHumanoid.Health > 0 and currentOwnerHumanoid.Health <= 35
                    and (model:GetAttribute("Bandages") or 0) > 0
                    and (root.Position-currentOwnerRoot.Position).Magnitude <= 10 then
                    model:SetAttribute("Bandages",(model:GetAttribute("Bandages") or 0)-1)
                    currentOwnerHumanoid.Health = math.min(currentOwnerHumanoid.MaxHealth, math.max(60,currentOwnerHumanoid.Health+60))
                    StateRemote:FireClient(owner,{notice=model.Name.." rescued you with a bandage!",bandages=owner:GetAttribute("Bandages") or 6})
                end
                local nearest, nearestDistance
                for _,zombie in ipairs(zombiesFolder:GetChildren()) do
                    local zroot = zombie:FindFirstChild("HumanoidRootPart")
                    local zhum = zombie:FindFirstChildOfClass("Humanoid")
                    if zroot and zhum and zhum.Health > 0 then
                        local distance = (zroot.Position-root.Position).Magnitude
                        if distance < 110 and (not nearestDistance or distance < nearestDistance) then
                            nearest, nearestDistance = zombie, distance
                        end
                    end
                end
                if nearest and nearestDistance then
                    local targetRoot = nearest:FindFirstChild("HumanoidRootPart")
                    local targetHumanoid = nearest:FindFirstChildOfClass("Humanoid")
                    if targetRoot and targetHumanoid then
                        if nearestDistance > 24 then humanoid:MoveTo(currentOwnerRoot.Position + Vector3.new((index-3)*3,0,5)) end
                        if os.clock()-lastShot >= 0.85 then
                            lastShot = os.clock()
                            local origin = head.Position
                            local delta = targetRoot.Position-origin
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = {model, owner.Character}
                            local hit = Workspace:Raycast(origin, delta, params)
                            if hit and hit.Instance:IsDescendantOf(nearest) then
                                targetHumanoid:TakeDamage(9)
                                EffectsRemote:FireAllClients({kind="bullet",from=origin,to=hit.Position})
                                if targetHumanoid.Health > 0 then
                                    EffectsRemote:FireAllClients({kind="blood",position=hit.Position})
                                end
                            end
                        end
                    end
                else
                    humanoid:MoveTo(currentOwnerRoot.Position + Vector3.new((index-3)*3,0,5))
                end
                task.wait(1)
            end
        end)
    end
    StateRemote:FireClient(owner,{notice="Support team deployed: "..count.." bots"})
    return true
end

BotRemote.OnServerEvent:Connect(function(player, requestedCount)
    if not allowRemote(player,"Bots",0.5) then return end
    if not BotService.CanConfigure(#Players:GetPlayers(), currentWave) then
        StateRemote:FireClient(player,{notice="Bots are only available when you play solo"})
        return
    end
    if type(requestedCount) ~= "number" or requestedCount % 1 ~= 0 then return end
    local count = BotService.ClampRequestedCount(requestedCount, #Players:GetPlayers(), GameConfig.MaxSoloBots or 5, GameConfig.MaxPlayers or 6)
    if count == nil then return end
    if count == 0 then removeBots(player); botCountByOwner[player]=0
    else spawnBots(player,count) end
    StateRemote:FireClient(player,{botCount=count,notice="Team size: "..(count+1).."/6"})
end)

local function spawnWave(wave)
    local difficultyData = GameConfig.Difficulties[currentDifficulty] or GameConfig.Difficulties.Normal
    local _, platformProfile = PlatformConfig.Get(Workspace:GetAttribute("MatchPlatform"))
    local waveConfig = table.clone(GameConfig)
    waveConfig.MaxZombiesPerWave = platformProfile.MaxZombiesPerWave or GameConfig.MaxZombiesPerWave
    waveConfig.BaseZombiesPerWave = platformProfile.BaseZombiesPerWave or GameConfig.BaseZombiesPerWave
    waveConfig.ZombiesPerWaveIncrease = platformProfile.ZombiesPerWaveIncrease or GameConfig.ZombiesPerWaveIncrease
    local count = WaveService.GetZombieCount(waveConfig, wave, difficultyData)
    local activePlayers = {}
    for _, player in ipairs(Players:GetPlayers()) do if player:GetAttribute("InLobby") ~= true then table.insert(activePlayers, player) end end
    if #activePlayers == 0 then return end
    local spawnTargets = {}
    for _,p in ipairs(activePlayers) do if p.Character then table.insert(spawnTargets,p.Character) end end
    for _,bot in ipairs(botsFolder:GetChildren()) do if bot:FindFirstChildOfClass("Humanoid") and bot:FindFirstChildOfClass("Humanoid").Health>0 then table.insert(spawnTargets,bot) end end
    if #spawnTargets == 0 then return end
    local mapSpawnFolder=Workspace:FindFirstChild("ZombieMilitaryMap") or Workspace:FindFirstChild("ZombieCityMap")
    mapSpawnFolder=mapSpawnFolder and mapSpawnFolder:FindFirstChild("ZombieSpawnPoints")
    local mapSpawnMarkers=mapSpawnFolder and mapSpawnFolder:GetChildren() or {}
    local MIN_SPAWN_DISTANCE=30
    local MAX_SPAWN_DISTANCE=420
    local rayParams=RaycastParams.new()
    rayParams.FilterType=Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater=true
    local function hiddenFromEverySurvivor(position)
        for _,target in ipairs(spawnTargets) do
            local targetRoot=target and target:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                local exclude={target,zombiesFolder}
                rayParams.FilterDescendantsInstances=exclude
                local origin=targetRoot.Position+Vector3.new(0,2.2,0)
                local direction=position-origin
                local hit=Workspace:Raycast(origin,direction,rayParams)
                -- No obstruction means at least one survivor has a clear view: reject this point.
                if not hit then return false end
            end
        end
        return true
    end
    local function isValidHiddenSpawn(position)
        if not isOutsideDefenseZone(position) then return false end
        local nearest=math.huge
        for _,target in ipairs(spawnTargets) do
            local targetRoot=target and target:FindFirstChild("HumanoidRootPart")
            if targetRoot then nearest=math.min(nearest,(targetRoot.Position-position).Magnitude) end
        end
        return nearest>=MIN_SPAWN_DISTANCE and nearest<=MAX_SPAWN_DISTANCE
            and hiddenFromEverySurvivor(position)
    end
    local function chooseSpawnPosition(fallbackCenter, fallbackSector)
        local candidates={}
        for _,marker in ipairs(mapSpawnMarkers) do
            if marker:IsA("BasePart") and isValidHiddenSpawn(marker.Position) then
                table.insert(candidates,marker.Position)
            end
        end
        if #candidates>0 then return candidates[math.random(1,#candidates)] end
        -- Try concealed positions around the active formation; never fall back to an exposed point.
        for attempt=1,18 do
            local angle=math.atan2(fallbackSector.Y,fallbackSector.X)+math.rad(math.random(-100,100))
            local distance=math.random(150,380)
            local candidate=getOutsideSpawnPosition(fallbackCenter+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance))
            if isValidHiddenSpawn(candidate) then return candidate end
        end
        return nil
    end
    local spawnSectors = {
        Vector2.new(-1, -1), Vector2.new(1, -1),
        Vector2.new(-1, 1), Vector2.new(1, 1),
        Vector2.new(0, -1), Vector2.new(0, 1),
        Vector2.new(-1, 0), Vector2.new(1, 0),
    }
    local mapRoot = Workspace:FindFirstChild("ZombieMilitaryMap") or Workspace:FindFirstChild("ZombieCityMap")
    local ambushRooms = {}
    if mapRoot then
        for _, descendant in ipairs(mapRoot:GetDescendants()) do
            if descendant:IsA("Folder") and descendant:GetAttribute("ZombieAmbushRoom") == true then
                table.insert(ambushRooms, descendant)
            end
        end
    end
    local ambushCount = math.min(#ambushRooms, 3, math.floor(count * 0.08))
    for i = 1, count do
        if matchEscaped or not matchActive or not WaveService.HasActivePlayers(Players:GetPlayers()) then break end
        local _, platformProfile = PlatformConfig.Get(Workspace:GetAttribute("MatchPlatform"))
        while aliveZombies >= (platformProfile.MaxAliveZombies or GameConfig.MaxAliveZombies or 28)
            and not matchEscaped and matchActive and WaveService.HasActivePlayers(Players:GetPlayers()) do task.wait(0.5) end
        if matchEscaped or not matchActive or not WaveService.HasActivePlayers(Players:GetPlayers()) then break end
        local character = spawnTargets[((i - 1) % #spawnTargets) + 1]
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local center = root and root.Position or GameConfig.PlayerSpawn
        local sector = spawnSectors[((i - 1) % #spawnSectors) + 1]
        local spawnPosition
        local spawnOptions
        if i <= ambushCount then
            local roomIndex = math.random(1, #ambushRooms)
            local room = table.remove(ambushRooms, roomIndex)
            spawnPosition = room:GetAttribute("AmbushPosition")
            if typeof(spawnPosition) == "Vector3" then
                spawnOptions = {dormant = true, allowInterior = true}
            else
                spawnPosition = nil
            end
        else
            spawnPosition = chooseSpawnPosition(center,sector)
        end
        if not spawnPosition then
            -- If no concealed point satisfies safety rules, skip rather than pop a zombie into view.
            task.wait(GameConfig.ZombieSpawnInterval or 0.45)
            continue
        end
        local zombieType = "Walker"
        if wave >= 2 and i % 7 == 0 then
            zombieType = "Runner"
        elseif wave >= 3 and i % 11 == 0 then
            zombieType = "Tank"
        elseif wave >= 4 and i % 13 == 0 then
            zombieType = "Exploder"
        elseif wave >= 3 and i % 17 == 0 then
            zombieType = "Charger"
        elseif wave >= 3 and i % 19 == 0 then
            zombieType = "Stalker"
        elseif wave >= 4 and i % 23 == 0 then
            zombieType = "Spitter"
        elseif wave >= 5 and i % 29 == 0 then
            zombieType = "Screamer"
        elseif wave >= 4 and i % 31 == 0 then
            zombieType = "Bomber"
        end
        makeZombie(spawnPosition, wave, zombieType, spawnOptions)
        task.wait(platformProfile.ZombieSpawnInterval or GameConfig.ZombieSpawnInterval or 0.45)
    end
    if not matchEscaped and WaveService.IsBossWave(wave, GameConfig.BossWaveInterval) then
        local _, bossProfile = PlatformConfig.Get(Workspace:GetAttribute("MatchPlatform"))
        while aliveZombies >= (bossProfile.MaxAliveZombies or GameConfig.MaxAliveZombies or 28)
            and not matchEscaped and matchActive and WaveService.HasActivePlayers(Players:GetPlayers()) do
            task.wait(0.5)
        end
        local bossPosition = chooseSpawnPosition(GameConfig.PlayerSpawn,Vector2.new(1,0))
        if not matchEscaped and matchActive and WaveService.HasActivePlayers(Players:GetPlayers()) and bossPosition then makeZombie(bossPosition, wave, "Boss") end
        StateRemote:FireAllClients({notice="BOSS WAVE! MUTATED BRUTE INCOMING"})
    end
end

local function setupPlayer(player)
    if #Players:GetPlayers() > (GameConfig.MaxPlayers or 6) then
        player:Kick("This server is limited to 6 players.")
        return
    end
    local joinData = player:GetJoinData()
    local teleportData = type(joinData) == "table" and type(joinData.TeleportData) == "table" and joinData.TeleportData or {}
    local matchPlatform = PlatformConfig.Normalize(teleportData.platform)
    player:SetAttribute("MatchPlatform", matchPlatform)
    Workspace:SetAttribute("MatchPlatform", matchPlatform)
    local joiningMatch = teleportData.mode == "Horde"
    player:SetAttribute("CampaignChapter",math.clamp(math.floor(tonumber(teleportData.campaignChapter) or 1),1,4))
    if joiningMatch and (teleportData.mapId == "MilitaryBase" or teleportData.mapId == "CityRuins") then activeMapId = teleportData.mapId end
    player:SetAttribute("InLobby", not joiningMatch)
    player:SetAttribute("Bandages", GameConfig.StartingBandages or 6)
    player:SetAttribute("BreachingCharges",0)
    player:SetAttribute("DroneCharges",GameConfig.DroneMaxCharges or 2)
    player:SetAttribute("Supplies",0)
    player:SetAttribute("DroneTargetUserId",player.UserId)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local kills = Instance.new("IntValue")
    kills.Name = "Kills"
    kills.Parent = stats
    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Parent = stats

    local profile = {unlocked={[DEFAULT_WEAPON]=true}, equipped=DEFAULT_WEAPON, damageLevel=0,
        class="Assault", droneRechargePerk=false, blueCoins=0, classXP={}, weaponXP={},
        classPerks={}, attachments={}, weaponUpgrades={}, ownedSkins={FieldOlive=true}, equippedSkin="FieldOlive", equippedAttachments={}, challengeStats={},
        ownedCompanions={}, equippedCompanion=nil, pcKeybinds={},
        graphicsSettings=nil,
        campaignUnlockedChapter=1, activeCampaignChapter=1, campaignProgress={}}
    local data, loadError = PlayerStore:Load(player.UserId)
    if type(data) == "table" then
        coins.Value = math.max(0, tonumber(data.coins) or 0)
        profile.blueCoins = math.max(0, math.floor(tonumber(data.blueCoins) or 0))
        if type(data.classXP) == "table" then for k,v in pairs(data.classXP) do if GameConfig.Classes[k] then profile.classXP[k]=math.max(0,tonumber(v) or 0) end end end
        if type(data.weaponXP) == "table" then for k,v in pairs(data.weaponXP) do if WeaponConfig[k] then profile.weaponXP[k]=math.max(0,tonumber(v) or 0) end end end
        kills.Value = math.max(0, tonumber(data.kills) or 0)
        if type(data.unlocked) == "table" then
            for name, owned in pairs(data.unlocked) do
                if WeaponConfig[name] and owned == true then profile.unlocked[name] = true end
            end
        end
        if type(data.equipped) == "string" and profile.unlocked[data.equipped] then profile.equipped = data.equipped end
        profile.damageLevel = math.clamp(math.floor(tonumber(data.damageLevel) or 0), 0, MAX_DAMAGE_LEVEL)
        if type(data.class) == "string" and GameConfig.Classes[data.class] then profile.class = data.class end
        profile.droneRechargePerk = data.droneRechargePerk == true
        for k,v in pairs(type(data.classPerks)=="table" and data.classPerks or {}) do if GameConfig.Classes[k] and type(v)=="table" then profile.classPerks[k]=v end end
        for weaponName,items in pairs(type(data.attachments)=="table" and data.attachments or {}) do if WeaponConfig[weaponName] and type(items)=="table" then profile.attachments[weaponName]=items end end
        for weaponName,items in pairs(type(data.weaponUpgrades)=="table" and data.weaponUpgrades or {}) do if WeaponConfig[weaponName] and type(items)=="table" then profile.weaponUpgrades[weaponName]=items end end
        for skin,owned in pairs(type(data.ownedSkins)=="table" and data.ownedSkins or {}) do if ProgressionConfig.Skins[skin] and owned==true then profile.ownedSkins[skin]=true end end
        if type(data.equippedSkin)=="string" and profile.ownedSkins[data.equippedSkin] then profile.equippedSkin=data.equippedSkin end
        if type(data.equippedAttachments)=="table" then for weaponName,items in pairs(data.equippedAttachments) do if WeaponConfig[weaponName] and type(items)=="table" then profile.equippedAttachments[weaponName]=items end end end
        if type(data.challengeStats)=="table" then profile.challengeStats=data.challengeStats end
        if type(data.ownedCompanions)=="table" then for id,owned in pairs(data.ownedCompanions) do if CompanionConfig[id] and owned==true then profile.ownedCompanions[id]=true end end end
        if type(data.equippedCompanion)=="string" and profile.ownedCompanions[data.equippedCompanion] and CompanionConfig[data.equippedCompanion] then profile.equippedCompanion=data.equippedCompanion end
        if type(data.pcKeybinds)=="table" then
            local usedKeys={}
            for action,keyName in pairs(data.pcKeybinds) do
                if PC_KEY_ACTIONS[action] and type(keyName)=="string" then
                    local ok,key=pcall(function() return Enum.KeyCode[keyName] end)
                    if ok and key and key~=Enum.KeyCode.Unknown and key~=Enum.KeyCode.Escape
                        and key~=Enum.KeyCode.Backspace and not usedKeys[key] then
                        profile.pcKeybinds[action]=key.Name
                        usedKeys[key]=true
                    end
                end
            end
        end
        if type(data.graphicsSettings)=="table" then
            local savedGraphics=data.graphicsSettings
            local quality=savedGraphics.quality
            if quality=="SuperLow" or quality=="Low" or quality=="Medium" or quality=="High" then
                profile.graphicsSettings={
                    quality=quality,
                    bullet=savedGraphics.bullet==true,
                    blood=savedGraphics.blood==true,
                    shadows=savedGraphics.shadows==true,
                }
            end
        end
        profile.campaignUnlockedChapter = math.clamp(math.floor(tonumber(data.campaignUnlockedChapter) or 1), 1, 5)
        profile.activeCampaignChapter = math.clamp(math.floor(tonumber(data.activeCampaignChapter) or 1), 1, 4)
        if profile.activeCampaignChapter > profile.campaignUnlockedChapter then profile.activeCampaignChapter = profile.campaignUnlockedChapter end
        if type(data.campaignProgress)=="table" then
            for rawId, saved in pairs(data.campaignProgress) do
                local id = tonumber(rawId)
                local definition = id and CampaignConfig.Chapters[id]
                if definition and type(saved)=="table" then
                    local kills = math.clamp(math.floor(tonumber(saved.kills) or 0), 0, definition.Kills)
                    local waves = math.clamp(math.floor(tonumber(saved.waves) or 0), 0, definition.Waves)
                    local completed = saved.completed==true
                    profile.campaignProgress[id] = {kills=kills, waves=waves, completed=completed}
                    if completed then profile.campaignUnlockedChapter = math.max(profile.campaignUnlockedChapter, math.min(5,id+1)) end
                end
            end
        end
        if profile.activeCampaignChapter > 4 then profile.activeCampaignChapter = 4 end
    elseif loadError then
        profile.loadFailed = true
        warn("Zombie Survival load failed; saving is disabled to protect existing data: " .. tostring(loadError))
    end
    if not player.Parent then return end
    profiles[player] = profile
    if profile.loadFailed then
        player:SetAttribute("ProfileLoadFailed", true)
        StateRemote:FireClient(player,{notice="Không tải được dữ liệu đã lưu. Tạm khóa lưu hồ sơ để tránh ghi đè dữ liệu cũ. Hãy thử vào lại sau."})
    end
    missions[player] = {type="KillZombies", progress=0, target=GameConfig.MissionKillTarget, completed=false}
    if joiningMatch then
        if not matchActive then
            matchActive = true
            currentWave = 0
            matchEscaped=false
            activeMatchChapter=math.clamp(math.floor(tonumber(teleportData.campaignChapter) or 1),1,4)
            end
        matchStats[player] = {kills=0, damage=0, waves=0}
        sessionLoadouts[player] = profile.equipped
        player:SetAttribute("ChallengeUsedSupply", false)
    end
    local selected = WeaponService.GetDefinition(WeaponConfig, profile.equipped, DEFAULT_WEAPON)
    combatState[player] = {weapon=profile.equipped, ammo=selected.MagazineSize,
        reserve=selected.StartingReserve, lastShot=0, reloading=false}
    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if humanoid then
            humanoid.WalkSpeed = ClassService.GetWalkSpeed(GameConfig.Classes, profile.class)
            task.spawn(function()
                while character.Parent and humanoid.Health > 0 and player.Parent do
                    local maxWalk = math.max(32, ClassService.GetWalkSpeed(GameConfig.Classes, profile.class) + 12)
                    if humanoid.WalkSpeed > maxWalk then
                        warn("Movement speed validation: "..player.UserId)
                        humanoid.WalkSpeed = ClassService.GetWalkSpeed(GameConfig.Classes, profile.class)
                    end
                    if root and root.Parent then
                        local velocity = root.AssemblyLinearVelocity
                        if velocity.Magnitude > 125 then
                            root.AssemblyLinearVelocity = Vector3.new(
                                math.clamp(velocity.X,-90,90),
                                math.clamp(velocity.Y,-100,100),
                                math.clamp(velocity.Z,-90,90)
                            )
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
        task.wait(0.25)
        updateCharacterAppearance(player)
        if profile.equippedCompanion then CompanionService.Equip(player,profile.equippedCompanion,zombiesFolder) end
        if root and not root:FindFirstChild("RescuePrompt") then
            local rescuePrompt = Instance.new("ProximityPrompt")
            rescuePrompt.Name = "RescuePrompt"
            rescuePrompt.ActionText = "Use 1 bandage"
            rescuePrompt.ObjectText = player.DisplayName
            rescuePrompt.KeyboardKeyCode = Enum.KeyCode.E
            rescuePrompt.HoldDuration = 2
            rescuePrompt.MaxActivationDistance = 9
            rescuePrompt.RequiresLineOfSight = false
            rescuePrompt.Enabled = false
            rescuePrompt.Parent = root
            rescuePrompt.Triggered:Connect(function(rescuer)
                if rescuer == player or not rescuer.Parent then return end
                local rescuerHumanoid = rescuer.Character and rescuer.Character:FindFirstChildOfClass("Humanoid")
                local rescuerRoot = rescuer.Character and rescuer.Character:FindFirstChild("HumanoidRootPart")
                if not rescuerHumanoid or rescuerHumanoid.Health <= 0 or not rescuerRoot then return end
                if humanoid.Health <= 0 or humanoid.Health > 35 then return end
                if (rescuerRoot.Position-root.Position).Magnitude > 10 then return end
                local bandages = rescuer:GetAttribute("Bandages") or 0
                if bandages < 1 then
                    StateRemote:FireClient(rescuer,{notice="Need 1 bandage to rescue a teammate"})
                    return
                end
                rescuer:SetAttribute("Bandages",bandages-1)
                humanoid.Health = math.min(humanoid.MaxHealth, math.max(60, humanoid.Health+60))
                StateRemote:FireClient(rescuer,{notice="Teammate rescued. Bandages: "..tostring(bandages-1),bandages=bandages-1})
                StateRemote:FireClient(player,{notice="You were rescued!",bandages=player:GetAttribute("Bandages") or 0})
            end)
            humanoid.HealthChanged:Connect(function(health)
                rescuePrompt.Enabled = health > 0 and health <= 35
            end)
        end
        StateRemote:FireClient(player,{bandages=player:GetAttribute("Bandages") or 6})
    end)
    if player.Character then
        local currentHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if currentHumanoid then currentHumanoid.WalkSpeed = ClassService.GetWalkSpeed(GameConfig.Classes, profile.class) end
        task.defer(updateCharacterAppearance, player)
        if profile.equippedCompanion then task.defer(CompanionService.Equip,player,profile.equippedCompanion,zombiesFolder) end
    end
    profilePayload(player, "Welcome back")
    if joiningMatch then
        CampaignMapService.Apply(Workspace, teleportData.campaignChapter or 1)
        task.defer(function()
            if player.Parent and bindExtractionPrompt then bindExtractionPrompt() end
        end)
        activeMatchChapter=math.clamp(math.floor(tonumber(teleportData.campaignChapter) or 1),1,4)
        task.delay(2,function() if player.Parent then CampaignSceneRemote:FireClient(player,{chapter=teleportData.campaignChapter or 1,phase="intro"}) end end)
    end
    local incomingRoomId = teleportData.globalRoomId
    if type(incomingRoomId)=="string" and #incomingRoomId<=80 then
        local targetRoom=lobbyRooms[incomingRoomId]
        if targetRoom and #targetRoom.members<(GameConfig.MaxPlayers or 6) and not playerRoom[player] then
            table.insert(targetRoom.members,player)
            targetRoom.ready[player.UserId]=false
            playerRoom[player]=targetRoom
            MatchmakingRemote:FireClient(player,{roomJoined=targetRoom.id,notice="Đã kết nối tới phòng ở máy chủ khác. Hãy sẵn sàng."})
            publishRooms()
        else
            StateRemote:FireClient(player,{notice="Phòng liên server đã đóng hoặc đầy. Hãy làm mới danh sách."})
        end
    end
    StateRemote:FireClient(player, {mission={type="KillZombies", progress=0, target=GameConfig.MissionKillTarget, completed=false}})
end

Players.PlayerAdded:Connect(function(player)
    if #Players:GetPlayers() > (GameConfig.MaxPlayers or 6) then
        player:Kick("This server is limited to 6 players.")
        return
    end
    setupPlayer(player)
end)
for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end
Players.PlayerRemoving:Connect(function(player)
    if removeFromRoom then removeFromRoom(player) end
    stopDrone(player)
    CompanionService.Unequip(player)
    saveProfile(player)
    remoteLimits[player] = nil
    combatState[player] = nil
    profiles[player] = nil
    missions[player] = nil
    classCooldowns[player] = nil
    difficultyVotes[player] = nil
    supplyCooldowns[player] = nil
    removeBots(player)
    botCountByOwner[player] = nil
    task.defer(function()
        if matchActive and not WaveService.HasActivePlayers(Players:GetPlayers()) then
            matchActive=false; matchEscaped=false; currentWave=0; matchStats={}; sessionLoadouts={}
            for _,zombie in ipairs(zombiesFolder:GetChildren()) do zombie:Destroy() end
            aliveZombies=0
            sendState()
        end
    end)
end)

task.spawn(function()
    while true do
        task.wait(120)
        for _, player in ipairs(Players:GetPlayers()) do saveProfile(player) end
    end
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do saveProfile(player) end
    task.wait(2)
end)

local function roomSnapshot()
    local result={}
    for _,room in pairs(lobbyRooms) do
        local members,readyCount={},0
        for _,member in ipairs(room.members) do
            if member.Parent==Players then
                local ready=room.ready[member.UserId]==true
                if ready then readyCount+=1 end
                table.insert(members,{userId=member.UserId,name=member.DisplayName,ready=ready})
            end
        end
        table.insert(result,{id=room.id,leaderId=room.leader.UserId,leader=room.leader.DisplayName,count=#members,max=GameConfig.MaxPlayers or 6,ready=readyCount,mapId=room.mapId,platform=room.platform,campaignChapter=room.campaignChapter or 1,members=members})
    end
    table.sort(result,function(a,b) return a.id<b.id end)
    return result
end
publishRooms = function()
    local snapshot=roomSnapshot()
    MatchmakingRemote:FireAllClients({rooms=snapshot})
    if globalRoomMap then
        task.spawn(function()
            for _,room in ipairs(snapshot) do
                pcall(function()
                    globalRoomMap:SetAsync(room.id,{id=room.id,leaderId=room.leaderId,leader=room.leader,count=room.count,max=room.max,ready=room.ready,mapId=room.mapId,members=room.members,serverId=game.JobId,placeId=game.PlaceId,platform=room.platform or Workspace:GetAttribute("MatchPlatform") or "Mobile",campaignChapter=room.campaignChapter or 1},120,os.time())
                end)
            end
        end)
    end
end
task.spawn(function()
    while true do
        task.wait(45)
        if globalRoomMap then publishRooms() end
    end
end)
local function globalRoomSnapshot()
    if not globalRoomMap then return {} end
    local ok,items=pcall(function() return globalRoomMap:GetRangeAsync(Enum.SortDirection.Ascending,50) end)
    if not ok or type(items)~="table" then return {} end
    local result={}
    for _,item in ipairs(items) do
        local value=item.value
        if type(value)=="table" and value.serverId~=game.JobId then
            table.insert(result,{id=value.id,leaderId=value.leaderId,leader=value.leader,count=value.count,max=value.max,ready=value.ready,mapId=value.mapId,members=value.members,platform=value.platform,global=true})
        end
    end
    return result
end
removeFromRoom = function(player)
    local room=playerRoom[player]
    if not room then return end
    playerRoom[player]=nil; room.ready[player.UserId]=nil
    for i=#room.members,1,-1 do if room.members[i]==player then table.remove(room.members,i) end end
    if #room.members==0 then
        lobbyRooms[room.id]=nil
        if globalRoomMap then task.spawn(function() pcall(function() globalRoomMap:RemoveAsync(room.id) end) end) end
    elseif room.leader==player then room.leader=room.members[1]; room.ready[room.leader.UserId]=true end
    publishRooms()
end


bindExtractionPrompt = function()
    local folder=Workspace:FindFirstChild("CampaignChapterLandmarks",true)
    local vehicle=folder and folder:FindFirstChild("ExtractionVehicle")
    local prompt=vehicle and vehicle:FindFirstChild("EvacuationPrompt")
    if not prompt or not prompt:IsA("ProximityPrompt") then return end
    if prompt:GetAttribute("ServerBound")==true then return end
    prompt:SetAttribute("ServerBound",true)
    prompt.Triggered:Connect(function(player)
        if matchEscaped or not matchActive or not player or player:GetAttribute("InLobby")==true then return end
        local promptCharacter=player.Character
        local promptHumanoid=promptCharacter and promptCharacter:FindFirstChildOfClass("Humanoid")
        local promptRoot=promptCharacter and promptCharacter:FindFirstChild("HumanoidRootPart")
        local promptPart=prompt.Parent
        if not promptHumanoid or promptHumanoid.Health<=0 or not promptRoot or not promptPart or not promptPart:IsA("BasePart") then return end
        if (promptRoot.Position-promptPart.Position).Magnitude>(prompt.MaxActivationDistance+5) then return end
        local routeFolder=Workspace:FindFirstChild("CampaignChapterLandmarks",true)
        if not routeFolder or routeFolder:GetAttribute("RouteObjectivesComplete")~=true then
            local done=routeFolder and routeFolder:GetAttribute("ObjectivesCompleted") or 0
            local total=routeFolder and routeFolder:GetAttribute("RouteObjectiveCount") or 3
            StateRemote:FireClient(player,{notice="Chưa thể sơ tán! Hoàn thành các nhiệm vụ trên bản đồ trước ("..tostring(done).."/"..tostring(total)..")."})
            return
        end
        if routeFolder:GetAttribute("EvacuationPrepared")~=true then
            StateRemote:FireClient(player,{notice="Hãy chuẩn bị phương tiện sơ tán trước khi rời đi."})
            return
        end
        for _,member in ipairs(Players:GetPlayers()) do
            if member:GetAttribute("InLobby")~=true then
                local character=member.Character
                local humanoid=character and character:FindFirstChildOfClass("Humanoid")
                local root=character and character:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health>0 and root and (root.Position-promptRoot.Position).Magnitude>(GameConfig.ExtractionTeamRadius or 60) then
                    StateRemote:FireClient(player,{notice="Hãy tập hợp đồng đội gần xe sơ tán trước khi rời thành phố."})
                    return
                end
            end
        end
        matchEscaped=true
        StateRemote:FireAllClients({notice="EVACUATION! Đội đã rời thành phố. Không cần tiêu diệt Zombie còn lại."})
        for _,member in ipairs(Players:GetPlayers()) do
            if member:GetAttribute("InLobby")~=true then
                local profile=profiles[member]
                local definition=CampaignConfig.Chapters[activeMatchChapter]
                if profile and definition then
                    profile.campaignProgress=profile.campaignProgress or {}
                    local progress=profile.campaignProgress[activeMatchChapter] or {kills=0,waves=0,completed=false}
                    profile.campaignProgress[activeMatchChapter]=progress
                    if not progress.completed then
                        progress.completed=true
                        profile.campaignUnlockedChapter=math.max(profile.campaignUnlockedChapter or 1,math.min(5,activeMatchChapter+1))
                        if activeMatchChapter<4 then profile.activeCampaignChapter=activeMatchChapter+1 end
                        local stats=member:FindFirstChild("leaderstats")
                        if stats and stats:FindFirstChild("Coins") then stats.Coins.Value+=definition.Reward end
                        ProgressionRemote:FireClient(member,{campaign=campaignPayload(profile),message="CITY EVACUATED: "..definition.Name.." • +"..definition.Reward.." Yellow Coins"})
                        saveProfile(member)
                    end
                end
                StateRemote:FireClient(member,{extractionComplete=true,nextChapter=math.min(4,activeMatchChapter+1)})
            end
        end
    end)
end

local function startRoomInCurrentServer(room, party, platform)
    local partySet = {}
    for _, member in ipairs(party) do partySet[member] = true end
    for _, member in ipairs(Players:GetPlayers()) do
        if member:GetAttribute("InLobby") ~= true and not partySet[member] then
            StateRemote:FireClient(room.leader,{notice="Máy chủ này đang có một trận khác. Hãy tạo phòng ở máy chủ sảnh trống."})
            return false
        end
    end

    -- A public lobby server can host one co-op match without a second Place.
    -- Rebuild the selected map only after confirming nobody outside this party is deployed.
    for _, zombie in ipairs(zombiesFolder:GetChildren()) do zombie:Destroy() end
    aliveZombies = 0
    local oldCity = Workspace:FindFirstChild("ZombieCityMap")
    local oldBase = Workspace:FindFirstChild("ZombieMilitaryMap")
    if oldCity then oldCity:Destroy() end
    if oldBase then oldBase:Destroy() end
    activeMapId = room.mapId == "MilitaryBase" and "MilitaryBase" or "CityRuins"
    buildMap()
    CampaignMapService.Apply(Workspace, room.campaignChapter or 1)
    bindExtractionPrompt()
    activeMatchChapter=math.clamp(math.floor(tonumber(room.campaignChapter) or 1),1,4)
    matchEscaped=false

    Workspace:SetAttribute("MatchPlatform", platform)
    matchActive = true
    currentWave = 0
    currentDifficulty = "Normal"
    difficultyVotes = {}
    matchStats = {}
    sessionLoadouts = {}
    for _, member in ipairs(party) do
        playerRoom[member] = nil
        sessionLoadouts[member] = profiles[member] and profiles[member].equipped or DEFAULT_WEAPON
        matchStats[member] = {kills=0, damage=0, waves=0}
        member:SetAttribute("MatchPlatform", platform)
        member:SetAttribute("InLobby", false)
        member:SetAttribute("ChallengeUsedSupply", false)
        CampaignSceneRemote:FireClient(member,{chapter=room.campaignChapter or 1,phase="intro"})
        StateRemote:FireClient(member,{notice="Đội đã triển khai! Wave 1 sắp bắt đầu."})
    end
    lobbyRooms[room.id] = nil
    if globalRoomMap then task.spawn(function() pcall(function() globalRoomMap:RemoveAsync(room.id) end) end) end
    publishRooms()
    sendState()
    return true
end

local function teleportRoom(room)
    local party={}
    for _,member in ipairs(room.members) do if member.Parent==Players then table.insert(party,member) end end
    if #party<1 or #party>(GameConfig.MaxPlayers or 6) then return end
    for _,member in ipairs(party) do
        if member~=room.leader and room.ready[member.UserId]~=true then
            StateRemote:FireClient(room.leader,{notice="Còn thành viên chưa sẵn sàng."}); return
        end
        if member:GetAttribute("InLobby") ~= true or not profiles[member] then
            StateRemote:FireClient(room.leader,{notice="Có thành viên chưa sẵn sàng hoặc dữ liệu chưa tải xong."}); return
        end
    end
    local platform=room.platform or PlatformConfig.Normalize(room.leader:GetAttribute("MatchPlatform"))
    local placeId=tonumber(PlatformConfig.MatchPlaceId) or 0
    if placeId<=0 then
        startRoomInCurrentServer(room, party, platform)
        return
    end
    local ok,accessCode=pcall(function() return TeleportService:ReserveServerAsync(placeId) end)
    if not ok or type(accessCode)~="string" then
        StateRemote:FireClient(room.leader,{notice="Không thể tạo máy chủ trận. Kiểm tra Place ID và quyền truy cập."})
        warn("Match reservation failed: "..tostring(accessCode)); return
    end
    local options=Instance.new("TeleportOptions")
    options.ReservedServerAccessCode=accessCode
    options:SetTeleportData({platform=platform,mode="Horde",mapId=room.mapId,roomId=room.id,campaignChapter=room.campaignChapter or 1,createdBy=room.leader.UserId,version=3})
    local sent,err=pcall(function() TeleportService:TeleportAsync(placeId,party,options) end)
    if not sent then
        StateRemote:FireClient(room.leader,{notice="Chuyển đội vào trận thất bại. Vui lòng thử lại."})
        warn("Party teleport failed: "..tostring(err))
    end
end
MatchmakingRemote.OnServerEvent:Connect(function(player,action,value,requestedPlatform)
    if not allowRemote(player,"Matchmaking",0.3) or player:GetAttribute("InLobby")~=true then return end
    if action=="Refresh" then
        local rooms=roomSnapshot()
        for _,globalRoom in ipairs(globalRoomSnapshot()) do table.insert(rooms,globalRoom) end
        MatchmakingRemote:FireClient(player,{rooms=rooms})
    elseif action=="CreateRoom" then
        if playerRoom[player] then removeFromRoom(player) end
        roomSequence+=1
        local mapId=value=="MilitaryBase" and "MilitaryBase" or "CityRuins"
        local chapter=math.clamp(math.floor(tonumber(profiles[player] and profiles[player].activeCampaignChapter) or 1),1,4)
        local room={id=string.format("%d-%d-%s",player.UserId,roomSequence,string.sub(game.JobId,1,6)),leader=player,members={player},ready={[player.UserId]=true},mapId=mapId,platform=PlatformConfig.Normalize(requestedPlatform),campaignChapter=chapter}
        lobbyRooms[room.id]=room; playerRoom[player]=room
        MatchmakingRemote:FireClient(player,{roomJoined=room.id,notice="Đã tạo phòng. Mời đồng đội tham gia."})
        publishRooms()
    elseif action=="JoinRoom" then
        local roomId=tostring(value or "")
        local room=lobbyRooms[roomId]
        if not room and globalRoomMap then
            local ok,record=pcall(function() return globalRoomMap:GetAsync(roomId) end)
            if ok and type(record)=="table" and type(record.serverId)=="string" and record.serverId~="" then
                local teleportData={globalRoomId=roomId,platform=record.platform or "Mobile"}
                local sent,err=pcall(function() TeleportService:TeleportToPlaceInstance(record.placeId or game.PlaceId,record.serverId,player,nil,teleportData) end)
                if not sent then StateRemote:FireClient(player,{notice="Không thể chuyển sang máy chủ chứa phòng: "..tostring(err)}) end
                return
            end
        end
        if not room or #room.members>=(GameConfig.MaxPlayers or 6) or playerRoom[player] then
            StateRemote:FireClient(player,{notice="Phòng không tồn tại, đã đầy hoặc bạn đang ở phòng khác."}); return
        end
        table.insert(room.members,player); room.ready[player.UserId]=false; playerRoom[player]=room
        MatchmakingRemote:FireClient(player,{roomJoined=room.id,notice="Đã vào phòng. Hãy sẵn sàng."})
        publishRooms()
    elseif action=="LeaveRoom" then
        removeFromRoom(player); MatchmakingRemote:FireClient(player,{roomLeft=true})
    elseif action=="Ready" then
        local room=playerRoom[player]
        if room and player~=room.leader then room.ready[player.UserId]=not (room.ready[player.UserId]==true); publishRooms() end
    elseif action=="StartRoom" then
        local room=playerRoom[player]
        if room and room.leader==player then teleportRoom(room) end
    end
end)

LobbyRemote.OnServerEvent:Connect(function(player, action)
    if not allowRemote(player,"Lobby",0.25) then return end
    if action == "Enter" then
        if not matchActive then
            matchActive = true
            currentWave = 0
            matchEscaped=false
            activeMatchChapter=math.clamp(math.floor(tonumber(profiles[player] and profiles[player].activeCampaignChapter) or 1),1,4)
            CampaignMapService.Apply(Workspace,activeMatchChapter)
            bindExtractionPrompt()
            matchStats = {}
            sessionLoadouts = {}
        end
        if not sessionLoadouts[player] then sessionLoadouts[player] = profiles[player] and profiles[player].equipped or DEFAULT_WEAPON end
        matchStats[player] = {kills=0, damage=0, waves=0}
        player:SetAttribute("InLobby", false)
        player:SetAttribute("ChallengeUsedSupply",false)
        StateRemote:FireClient(player, {notice="Deployment approved. Survive the horde!"})
    elseif action == "Return" then
        if currentWave > 0 then StateRemote:FireClient(player, {notice="Headquarters access closes after Wave 1 begins"}); return end
        player:SetAttribute("InLobby", true)
        player:SetAttribute("ChallengeMode",nil)
        stopDrone(player)
        local anyActiveMatchPlayer=false
        for _,member in ipairs(Players:GetPlayers()) do
            if member:GetAttribute("InLobby") ~= true then anyActiveMatchPlayer=true; break end
        end
        if matchActive and not anyActiveMatchPlayer then
            matchActive=false; matchEscaped=false; currentWave=0; matchStats={}; sessionLoadouts={}
            for _,zombie in ipairs(zombiesFolder:GetChildren()) do zombie:Destroy() end
            aliveZombies=0
            sendState()
        end
        StateRemote:FireClient(player, {notice="Returned to survivor headquarters"})
    end
end)

ShopRemote.OnServerEvent:Connect(function(player, action, itemName)
    if not allowRemote(player,"Shop",0.18) then return end
    local profile, state = profiles[player], combatState[player]
    local stats = player:FindFirstChild("leaderstats")
    if not profile or not state or not stats then return end
    if action == "Get" then profilePayload(player, "") return end

    if action == "Buy" or action == "Equip" then
        if player:GetAttribute("InLobby") ~= true then
            profilePayload(player, "Return to headquarters before buying or changing weapons")
            return
        end
        if type(itemName) ~= "string" or #itemName>40 or not WeaponConfig[itemName] then return end
        local item = WeaponConfig[itemName]
        if profile.unlocked[itemName] then
            if action == "Equip" then
                if profile.equipped == itemName and state.weapon == itemName then
                    profilePayload(player, "This weapon is already equipped")
                    return
                end
                if state.reloading then profilePayload(player, "Wait for reload to finish") return end
                profile.equipped, state.weapon = itemName, itemName
                updateCharacterAppearance(player)
                state.ammo, state.reserve, state.reloading = item.MagazineSize, item.StartingReserve, false
                StateRemote:FireClient(player, {ammo=state.ammo, reserve=state.reserve})
                profilePayload(player, "Equipped " .. item.DisplayName)
            end
            return
        end
        if action ~= "Buy" or stats.Coins.Value < item.Price then profilePayload(player, "Not enough Coins") return end
        stats.Coins.Value -= item.Price
        profile.unlocked[itemName] = true
        profile.equipped, state.weapon = itemName, itemName
        updateCharacterAppearance(player)
        state.ammo, state.reserve, state.reloading = item.MagazineSize, item.StartingReserve, false
        StateRemote:FireClient(player, {ammo=state.ammo, reserve=state.reserve})
        profilePayload(player, "Purchased " .. item.DisplayName)
        saveProfile(player)
    elseif action == "UpgradeDamage" then
        if profile.damageLevel >= MAX_DAMAGE_LEVEL then profilePayload(player, "Damage is max level") return end
        local price = 100 * (profile.damageLevel + 1)
        if stats.Coins.Value < price then profilePayload(player, "Not enough Coins") return end
        stats.Coins.Value -= price
        profile.damageLevel += 1
        profilePayload(player, "Damage upgraded")
        saveProfile(player)
    end
end)


SettingsRemote.OnServerEvent:Connect(function(player,action,payload)
    local allowedSettingsActions={GetGraphics=true,SaveGraphicsSettings=true,GetPCKeybinds=true,SavePCKeybinds=true}
    if type(action)~="string" or not allowedSettingsActions[action]
        or not allowRemote(player,"Settings_"..action,0.5) then return end
    local profile=profiles[player]
    if not profile then return end
    if action=="GetGraphics" then
        SettingsRemote:FireClient(player,{graphicsSettings=profile.graphicsSettings})
        return
    elseif action=="SaveGraphicsSettings" then
        if type(payload)~="table" then return end
        local quality=payload.quality
        if quality~="SuperLow" and quality~="Low" and quality~="Medium" and quality~="High" then return end
        profile.graphicsSettings={
            quality=quality,
            bullet=payload.bullet==true,
            blood=payload.blood==true,
            shadows=payload.shadows==true,
        }
        saveProfile(player)
        SettingsRemote:FireClient(player,{graphicsSettings=profile.graphicsSettings})
        return
    elseif action=="GetPCKeybinds" then
        SettingsRemote:FireClient(player,{pcKeybinds=profile.pcKeybinds or {}})
        return
    end
    if action~="SavePCKeybinds" or type(payload)~="table" then return end
    local sanitized,usedKeys={},{}
    for keyAction,keyName in pairs(payload) do
        if PC_KEY_ACTIONS[keyAction] and type(keyName)=="string" then
            local ok,key=pcall(function() return Enum.KeyCode[keyName] end)
            if ok and key and key~=Enum.KeyCode.Unknown and key~=Enum.KeyCode.Escape
                and key~=Enum.KeyCode.Backspace and not usedKeys[key] then
                sanitized[keyAction]=key.Name
                usedKeys[key]=true
            end
        end
    end
    profile.pcKeybinds=sanitized
    saveProfile(player)
    SettingsRemote:FireClient(player,{pcKeybinds=sanitized})
end)

local function progressionLevel(xp) return math.floor(math.sqrt(math.max(0,tonumber(xp) or 0)/100))+1 end
local function sendProgression(player,message)
    local p=profiles[player]; if not p then return end
    local stats=player:FindFirstChild("leaderstats")
    ProgressionRemote:FireClient(player,{profile=true,coins=stats and stats:FindFirstChild("Coins") and stats.Coins.Value or 0,class=p.class,classLevel=progressionLevel((p.classXP or {})[p.class] or 0),
        blueCoins=p.blueCoins or 0,classPerks=p.classPerks or {},attachments=p.attachments or {},
        weaponUpgrades=p.weaponUpgrades or {},ownedSkins=p.ownedSkins or {},equippedSkin=p.equippedSkin or "FieldOlive",
        equippedAttachments=p.equippedAttachments or {},weapon=p.equipped,challengeStats=p.challengeStats or {},
        catalogue={ClassPerks=ProgressionConfig.ClassPerks,Attachments=ProgressionConfig.Attachments,
        WeaponUpgrades=ProgressionConfig.WeaponUpgrades,Skins=ProgressionConfig.Skins,Challenges=ProgressionConfig.Challenges,Companions=CompanionConfig,
        Campaign=CampaignConfig.Chapters},
        ownedCompanions=p.ownedCompanions or {},equippedCompanion=p.equippedCompanion,
        campaign=campaignPayload(p),message=message or ""})
end
local function getWeaponLevelForClass(p,className)
    return progressionLevel(((p.classXP or {})[className]) or 0)
end
ProgressionRemote.OnServerEvent:Connect(function(player,action,a,b)
    if not allowRemote(player,"Progression",0.18) then return end
    local p=profiles[player]; local stats=player:FindFirstChild("leaderstats")
    if not p or not stats or type(action)~="string" then return end
    if action=="Get" then sendProgression(player); return end
    if action=="SelectCampaignChapter" then
        if player:GetAttribute("InLobby")~=true then sendProgression(player,"Campaign chapter can only be selected in Headquarters"); return end
        local chapterId=tonumber(a)
        if not chapterId or chapterId%1~=0 or not CampaignConfig.Chapters[chapterId] then return end
        if chapterId>(p.campaignUnlockedChapter or 1) then sendProgression(player,"Complete the previous chapter first"); return end
        local progress=p.campaignProgress[chapterId]
        if progress and progress.completed then sendProgression(player,"This chapter is already complete"); return end
        p.activeCampaignChapter=chapterId
        saveProfile(player)
        sendProgression(player,"Selected campaign: "..CampaignConfig.Chapters[chapterId].Name)
        return
    end
    local coins=stats.Coins
    if action=="UnlockPerk" then
        local perkId=tostring(a or ""); local className=p.class
        for _,perk in ipairs(ProgressionConfig.ClassPerks[className] or {}) do
            if perk.Id==perkId then
                local level=getWeaponLevelForClass(p,className)
                if level<perk.Level then sendProgression(player,"Reach class level "..perk.Level.." to unlock this perk"); return end
                p.classPerks[className]=p.classPerks[className] or {}
                p.classPerks[className][perkId]=true; saveProfile(player); sendProgression(player,"Perk unlocked: "..perk.Name); return
            end
        end
    elseif action=="BuyAttachment" or action=="EquipAttachment" then
        local weaponName,attachmentId=tostring(a or ""),tostring(b or "")
        if not WeaponConfig[weaponName] or not ProgressionConfig.Attachments[attachmentId] then return end
        p.attachments[weaponName]=p.attachments[weaponName] or {}
        if action=="BuyAttachment" then
            local item=ProgressionConfig.Attachments[attachmentId]
            if p.attachments[weaponName][attachmentId] then sendProgression(player,"Attachment already owned"); return end
            if coins.Value<item.Cost then sendProgression(player,"Not enough Yellow Coins"); return end
            coins.Value-=item.Cost; p.attachments[weaponName][attachmentId]=true
        else
            if not p.attachments[weaponName][attachmentId] then sendProgression(player,"Buy this attachment first"); return end
            p.equippedAttachments[weaponName]=p.equippedAttachments[weaponName] or {}
            p.equippedAttachments[weaponName][attachmentId]=not (p.equippedAttachments[weaponName][attachmentId]==true)
        end
        saveProfile(player); sendProgression(player,"Attachment updated"); return
    elseif action=="UpgradeWeapon" then
        local weaponName,upgradeId=tostring(a or ""),tostring(b or "")
        local definition=ProgressionConfig.WeaponUpgrades[upgradeId]
        if not WeaponConfig[weaponName] or not definition then return end
        p.weaponUpgrades[weaponName]=p.weaponUpgrades[weaponName] or {}
        local level=math.clamp(math.floor(tonumber(p.weaponUpgrades[weaponName][upgradeId]) or 0),0,definition.Max)
        if level>=definition.Max then sendProgression(player,"Upgrade is at maximum"); return end
        local cost=definition.BaseCost*(level+1)
        if coins.Value<cost then sendProgression(player,"Not enough Yellow Coins"); return end
        coins.Value-=cost; p.weaponUpgrades[weaponName][upgradeId]=level+1
        saveProfile(player); sendProgression(player,definition.Name.." upgraded to "..(level+1)); return
    elseif action=="BuySkin" or action=="EquipSkin" then
        local skinId=tostring(a or ""); local skin=ProgressionConfig.Skins[skinId]
        if not skin then return end
        p.ownedSkins=p.ownedSkins or {FieldOlive=true}
        if action=="BuySkin" then
            if p.ownedSkins[skinId] then sendProgression(player,"Skin already owned"); return end
            if coins.Value<skin.Cost then sendProgression(player,"Not enough Yellow Coins"); return end
            coins.Value-=skin.Cost; p.ownedSkins[skinId]=true
        else
            if not p.ownedSkins[skinId] then sendProgression(player,"Skin is locked"); return end
            p.equippedSkin=skinId
        end
        updateCharacterAppearance(player)
        saveProfile(player); sendProgression(player,"Skin updated"); return
    elseif action=="BuyCompanion" or action=="EquipCompanion" or action=="UnequipCompanion" then
        if player:GetAttribute("InLobby") ~= true or currentWave > 0 then
            sendProgression(player,"Companions can only be changed at Headquarters")
            return
        end
        p.ownedCompanions = p.ownedCompanions or {}
        if action=="UnequipCompanion" then
            p.equippedCompanion = nil
            CompanionService.Unequip(player)
            saveProfile(player); sendProgression(player,"K9 companion returned to kennel"); return
        end
        local companionId=tostring(a or "")
        local definition=CompanionConfig[companionId]
        if not definition then return end
        if action=="BuyCompanion" then
            if p.ownedCompanions[companionId] then sendProgression(player,"Companion already owned"); return end
            if coins.Value < (definition.Cost or 0) then sendProgression(player,"Not enough Yellow Coins"); return end
            coins.Value -= definition.Cost or 0
            p.ownedCompanions[companionId] = true
            saveProfile(player); sendProgression(player,"Companion unlocked: "..definition.Name); return
        end
        if not p.ownedCompanions[companionId] then sendProgression(player,"Unlock this companion first"); return end
        p.equippedCompanion = companionId
        CompanionService.Equip(player,companionId,zombiesFolder)
        saveProfile(player); sendProgression(player,"Companion equipped: "..definition.Name); return
    elseif action=="StartChallenge" then
        local challengeId=tostring(a or "")
        if not ProgressionConfig.Challenges[challengeId] then return end
        if player:GetAttribute("InLobby")~=true or matchActive then sendProgression(player,"Start challenges from headquarters"); return end
        player:SetAttribute("ChallengeMode",challengeId)
        LobbyRemote:FireClient(player,{challengeReady=true,challenge=challengeId})
        sendProgression(player,"Challenge selected: "..ProgressionConfig.Challenges[challengeId].Name)
        return
    end
end)

DifficultyRemote.OnServerEvent:Connect(function(player, selectedDifficulty)
    if not allowRemote(player,"Difficulty",0.5) then return end
    if not ClassService.CanChangeDifficulty(currentWave) or type(selectedDifficulty) ~= "string" or not GameConfig.Difficulties[selectedDifficulty] then return end
    difficultyVotes[player] = selectedDifficulty
    local counts = {}
    for name in pairs(GameConfig.Difficulties) do counts[name] = 0 end
    for voter, choice in pairs(difficultyVotes) do
        if voter.Parent == Players and counts[choice] ~= nil then counts[choice] += 1 end
    end
    local bestName, bestCount = currentDifficulty, -1
    for _, name in ipairs({"Easy", "Normal", "Hard"}) do
        local count = counts[name] or 0
        if count > bestCount then bestName, bestCount = name, count end
    end
    currentDifficulty = bestName
    StateRemote:FireAllClients({difficulty=currentDifficulty, difficultyVotes=counts,
        notice="Difficulty vote: " .. currentDifficulty})
end)

local activeDrones = {}
local function droneStatus(player,message)
    StateRemote:FireClient(player,{droneCharges=player:GetAttribute("DroneCharges") or 0,supplies=player:GetAttribute("Supplies") or 0,droneTarget=player:GetAttribute("DroneTargetUserId") or player.UserId,dronePerk=profiles[player] and profiles[player].droneRechargePerk or false,notice=message})
end
stopDrone = function(player)
    local record=activeDrones[player]
    if record then record.running=false; if record.model then record.model:Destroy() end; activeDrones[player]=nil end
end
local function launchDrone(player)
    if not profiles[player] or profiles[player].class~="Dronemaster" then StateRemote:FireClient(player,{notice="Only Dronemaster can deploy the drone"}); return end
    local charges=player:GetAttribute("DroneCharges") or 0
    if charges<=0 then droneStatus(player,"Drone battery empty. Find an Equipment Bag or buy a charge."); return end
    local character=player.Character; local root=character and character:FindFirstChild("HumanoidRootPart"); if not root then return end
    if activeDrones[player] then StateRemote:FireClient(player,{notice="Drone is already deployed"}); return end
    player:SetAttribute("DroneCharges",charges-1)
    local drone=Instance.new("Part"); drone.Name="DefenseDrone_"..player.UserId; drone.Shape=Enum.PartType.Ball; drone.Size=Vector3.new(2,1,2)
    drone.Material=Enum.Material.Metal; drone.Color=Color3.fromRGB(65,190,145); drone.Anchored=true; drone.CanCollide=false; drone.Position=root.Position+Vector3.new(0,5,0); drone.Parent=Workspace
    local light=Instance.new("PointLight"); light.Color=drone.Color; light.Range=12; light.Brightness=1.5; light.Parent=drone
    local record={model=drone,running=true}; activeDrones[player]=record
    local dronePerks=profiles[player].classPerks and profiles[player].classPerks.Dronemaster or {}
    local ammo=GameConfig.DroneAmmo or 20; local expires=os.clock()+(GameConfig.DroneDuration or 25)+(dronePerks.DroneBattery and 10 or 0)
    local droneDamage=18+(dronePerks.DroneAim and 5 or 0)
    droneStatus(player,"Defense Drone deployed: "..ammo.." shots")
    task.spawn(function()
        local lastShot=0
        while record.running and drone.Parent and os.clock()<expires and ammo>0 and player.Parent do
            local targetId=player:GetAttribute("DroneTargetUserId") or player.UserId
            local targetPlayer=Players:GetPlayerByUserId(targetId); if not targetPlayer or not targetPlayer.Parent then targetPlayer=player end
            local targetCharacter=targetPlayer.Character; local targetRoot=targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
            local targetHumanoid=targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
            if targetRoot and targetHumanoid and targetHumanoid.Health>0 then
                drone.Position=drone.Position:Lerp(targetRoot.Position+Vector3.new(0,5,3),0.22)
                local nearest,nearestRoot,nearestHumanoid,nearestDistance
                for _,zombie in ipairs(zombiesFolder:GetChildren()) do
                    local zr=zombie:FindFirstChild("HumanoidRootPart"); local zh=zombie:FindFirstChildOfClass("Humanoid")
                    if zr and zh and zh.Health>0 then local distance=(zr.Position-drone.Position).Magnitude; if distance<=85 and (not nearestDistance or distance<nearestDistance) then nearest,nearestRoot,nearestHumanoid,nearestDistance=zombie,zr,zh,distance end end
                end
                if nearest and os.clock()-lastShot>=0.65 then
                    lastShot=os.clock(); local origin=drone.Position; local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={drone,targetCharacter}
                    local hit=Workspace:Raycast(origin,nearestRoot.Position-origin,params)
                    if hit and hit.Instance:IsDescendantOf(nearest) then
                        ammo-=1
                        local creator=nearestHumanoid:FindFirstChild("creator") or Instance.new("ObjectValue"); creator.Name="creator"; creator.Value=player; creator.Parent=nearestHumanoid
                        nearestHumanoid:TakeDamage(droneDamage); EffectsRemote:FireAllClients({kind="bullet",from=origin,to=hit.Position})
                        if nearestHumanoid.Health>0 then EffectsRemote:FireAllClients({kind="blood",position=hit.Position}) end
                        StateRemote:FireClient(player,{droneAmmo=ammo})
                    end
                end
            end
            task.wait(0.15)
        end
        if activeDrones[player]==record then stopDrone(player); droneStatus(player,ammo<=0 and "Drone ammo depleted" or "Drone returned") end
    end)
end
local function isNearHordeSupplyStation(player)
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local stationPosition=GameConfig.HordeSupplyStationPosition or Vector3.new(0,2,-12)
    local radius=GameConfig.HordeSupplyStationRadius or 16
    return root~=nil and (root.Position-stationPosition).Magnitude<=radius
end

DroneRemote.OnServerEvent:Connect(function(player,action,targetUserId)
    local profile=profiles[player]
    if not profile then return end
    if action=="Activate" then
        if profile.class~="Dronemaster" then StateRemote:FireClient(player,{notice="Only Dronemaster can deploy the drone"}); return end
        launchDrone(player)
    elseif action=="Target" then
        if profile.class~="Dronemaster" or type(targetUserId)~="number" then return end
        local target=Players:GetPlayerByUserId(targetUserId)
        if not target or target.Parent~=Players then return end
        player:SetAttribute("DroneTargetUserId",target.UserId)
        droneStatus(player,"Drone assigned to "..target.DisplayName)
    elseif action=="BuyAmmo" or action=="BuyHeal" or action=="BuyPerk" or action=="BuyCharge" then
        if not isNearHordeSupplyStation(player) then StateRemote:FireClient(player,{notice="Move closer to the Horde Supply Station"}); return end
        player:SetAttribute("ChallengeUsedSupply",true)
        local supplies=player:GetAttribute("Supplies") or 0
        if action=="BuyAmmo" then
            local state=combatState[player]
            local weapon=state and weaponData(player)
            player:SetAttribute("ChallengeUsedSupply",true)
            local cost=GameConfig.HordeAmmoCost or 5
            if not state or not weapon then return end
            if supplies<cost then droneStatus(player,"Need "..cost.." Supplies for ammo"); return end
            player:SetAttribute("Supplies",supplies-cost)
            state.ammo=weapon.MagazineSize
            state.reserve=math.min(weapon.StartingReserve*2,math.max(state.reserve,weapon.StartingReserve))
            state.reloading=false
            StateRemote:FireClient(player,{ammo=state.ammo,reserve=state.reserve})
            droneStatus(player,"Ammo restocked")
        elseif action=="BuyHeal" then
            local character=player.Character
            local humanoid=character and character:FindFirstChildOfClass("Humanoid")
            local cost=GameConfig.HordeHealCost or 10
            if not humanoid or humanoid.Health<=0 then return end
            if humanoid.Health>=humanoid.MaxHealth then droneStatus(player,"Health is already full"); return end
            if supplies<cost then droneStatus(player,"Need "..cost.." Supplies for medical kit"); return end
            player:SetAttribute("Supplies",supplies-cost)
            humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+50)
            droneStatus(player,"Medical kit used: +50 HP")
        elseif action=="BuyPerk" then
            if profile.class~="Dronemaster" then StateRemote:FireClient(player,{notice="Auto-Recharge is a Dronemaster perk"}); return end
            if profile.droneRechargePerk then droneStatus(player,"Auto-Recharge perk already unlocked"); return end
            local cost=GameConfig.DroneRechargePerkCost or 40
            if supplies<cost then droneStatus(player,"Need "..cost.." Supplies to unlock Auto-Recharge"); return end
            player:SetAttribute("Supplies",supplies-cost)
            profile.droneRechargePerk=true
            saveProfile(player)
            player:SetAttribute("DroneNextRecharge",os.clock()+(GameConfig.DroneAutoRechargeSeconds or 90))
            droneStatus(player,"Auto-Recharge perk unlocked")
        elseif action=="BuyCharge" then
            if profile.class~="Dronemaster" then StateRemote:FireClient(player,{notice="Drone charges are for Dronemaster"}); return end
            local charges=player:GetAttribute("DroneCharges") or 0
            if charges>=(GameConfig.DroneMaxCharges or 2) then droneStatus(player,"Drone battery is full"); return end
            local cost=GameConfig.DroneChargeCost or 10
            if supplies<cost then droneStatus(player,"Need "..cost.." Supplies for a Drone charge"); return end
            player:SetAttribute("Supplies",supplies-cost)
            player:SetAttribute("DroneCharges",charges+1)
            droneStatus(player,"Purchased 1 Drone charge")
        end
    end
end)
ClassRemote.OnServerEvent:Connect(function(player, action, className)
    if not allowRemote(player,"Class",0.15) then return end
    local profile = profiles[player]
    if not profile then return end
    if action == "Select" then
        if not ClassService.CanSelect(currentWave) then StateRemote:FireClient(player,{notice="Class selection locks after Wave 1"}); return end
        if type(className) ~= "string" or not ClassService.GetDefinition(GameConfig.Classes, className) then return end
        if profile.class=="Dronemaster" and className~="Dronemaster" then stopDrone(player) end
        profile.class = className
        updateCharacterAppearance(player)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = GameConfig.Classes[className].WalkSpeed end
        profilePayload(player, "Class selected: " .. GameConfig.Classes[className].DisplayName)
        saveProfile(player)
        return
    end
    if action ~= "Skill" then return end
    local now = os.clock()
    local cooldown = classCooldowns[player] or 0
    if now < cooldown then
        StateRemote:FireClient(player, {notice="Skill cooldown: " .. tostring(math.ceil(cooldown-now)) .. "s"})
        return
    end
    local classData = ClassService.GetDefinition(GameConfig.Classes, profile.class) or GameConfig.Classes.Assault
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then return end
    local state=combatState[player]; if not state then return end
    if profile.class=="Medic" then
        if humanoid.Health>=humanoid.MaxHealth then StateRemote:FireClient(player,{notice="Health is already full"}); return end
        local perks=profile.classPerks and profile.classPerks.Medic or {}
        local heal=60+(perks.FieldCare and 15 or 0)
        humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+heal); StateRemote:FireClient(player,{notice="Medic: restored "..heal.." HP"})
    elseif profile.class=="Scout" then
        local perks=profile.classPerks and profile.classPerks.Scout or {}
        local speedBonus=perks.LightFeet and 1.5 or 0
        humanoid.WalkSpeed=classData.WalkSpeed+9+speedBonus; task.delay(7,function() if humanoid.Parent and humanoid.Health>0 and profiles[player]==profile then humanoid.WalkSpeed=classData.WalkSpeed+speedBonus end end); StateRemote:FireClient(player,{notice="Scout sprint activated"})
    elseif profile.class=="Engineer" or profile.class=="Fixer" then
        local weapon=weaponData(player); state.reserve=math.min(weapon.StartingReserve*2,state.reserve+weapon.MagazineSize*3)
        if profile.class=="Fixer" then local charges=player:GetAttribute("BreachingCharges") or 0; player:SetAttribute("BreachingCharges",math.min(GameConfig.BreachingChargeMax or 3,charges+1)) end
        StateRemote:FireClient(player,{ammo=state.ammo,reserve=state.reserve,breachingCharges=player:GetAttribute("BreachingCharges"),notice=classData.Skill.." supplied"})
    elseif profile.class=="Hellraiser" or profile.class=="Exterminator" then
        local root=character:FindFirstChild("HumanoidRootPart"); if not root then return end
        local perks=profile.classPerks and profile.classPerks[profile.class] or {}
        local radius=(profile.class=="Hellraiser" and 32 or 26)*(perks.BlastRadius and 1.15 or 1)
        local damage=(profile.class=="Hellraiser" and 130 or 95)*(perks.Demolition and 1.15 or 1)*(perks.Scorched and 1.08 or 1)
        for _,z in ipairs(zombiesFolder:GetChildren()) do local zr=z:FindFirstChild("HumanoidRootPart"); local zh=z:FindFirstChildOfClass("Humanoid"); if zr and zh and zh.Health>0 and (zr.Position-root.Position).Magnitude<=radius then local tag=zh:FindFirstChild("creator") or Instance.new("ObjectValue"); tag.Name="creator"; tag.Value=player; tag.Parent=zh; zh:TakeDamage(damage) end end
        StateRemote:FireClient(player,{notice=classData.Skill.." activated!"})
    elseif profile.class=="Dronemaster" then
        launchDrone(player)
    elseif profile.class=="Vanguard" then
        local perks=profile.classPerks and profile.classPerks.Vanguard or {}
        local shield=Instance.new("ForceField"); shield.Visible=true; shield.Parent=character; Debris:AddItem(shield,perks.Fortified and 8 or 6); StateRemote:FireClient(player,{notice="Vanguard shield active"})
    elseif profile.class=="Slasher" then
        humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+35); humanoid.WalkSpeed=classData.WalkSpeed+5
        task.delay(5,function() if humanoid.Parent and humanoid.Health>0 and profiles[player]==profile then humanoid.WalkSpeed=classData.WalkSpeed end end)
        StateRemote:FireClient(player,{notice="Adrenaline surge!"})
    else
        state.damageBoostUntil=now+10; state.lastShot=0; StateRemote:FireClient(player,{notice=classData.Skill.." activated: damage boost"})
    end
    classCooldowns[player] = now + 45
end)

UtilityRemote.OnServerEvent:Connect(function(player, action)
    if type(action) ~= "string" or not allowRemote(player,"Utility",0.6) then return end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 or player:GetAttribute("InLobby") == true then return end
    if action == "Melee" then
        local now = os.clock()
        local state = combatState[player]
        if not state or now - (state.lastMelee or 0) < 1.1 then return end
        state.lastMelee = now
        local forward = root.CFrame.LookVector
        for _, zombie in ipairs(zombiesFolder:GetChildren()) do
            local zr = zombie:FindFirstChild("HumanoidRootPart")
            local zh = zombie:FindFirstChildOfClass("Humanoid")
            if zr and zh and zh.Health > 0 then
                local delta = zr.Position - root.Position
                if delta.Magnitude <= 8 and forward:Dot(delta.Unit) > 0.25 then
                    local creator = zh:FindFirstChild("creator") or Instance.new("ObjectValue")
                    creator.Name = "creator"; creator.Value = player; creator.Parent = zh
                    zh:TakeDamage(35)
                    zr.AssemblyLinearVelocity = forward * 48 + Vector3.new(0,18,0)
                end
            end
        end
        StateRemote:FireClient(player,{notice="Melee shove!"})
    elseif action == "Grenade" then
        local now = os.clock()
        local state = combatState[player]
        if not state or now - (state.lastGrenade or 0) < 8 then return end
        state.lastGrenade = now
        local grenade = Instance.new("Part")
        grenade.Name = "SurvivorGrenade"
        grenade.Shape = Enum.PartType.Ball
        grenade.Size = Vector3.new(0.7,0.7,0.7)
        grenade.Material = Enum.Material.Metal
        grenade.Color = Color3.fromRGB(65,75,55)
        grenade.CFrame = root.CFrame * CFrame.new(0,1,-2)
        grenade.CanCollide = true
        grenade.Parent = Workspace
        grenade:SetNetworkOwner(nil)
        grenade.AssemblyLinearVelocity = root.CFrame.LookVector * 62 + Vector3.new(0,24,0)
        Debris:AddItem(grenade,3)
        task.delay(1.8,function()
            if not grenade.Parent then return end
            local blast = Instance.new("Explosion")
            blast.Position = grenade.Position
            blast.BlastRadius = 0
            blast.BlastPressure = 0
            blast.DestroyJointRadiusPercent = 0
            blast.Parent = Workspace
            local radius = 15
            for _, zombie in ipairs(zombiesFolder:GetChildren()) do
                local zr = zombie:FindFirstChild("HumanoidRootPart")
                local zh = zombie:FindFirstChildOfClass("Humanoid")
                if zr and zh and zh.Health > 0 then
                    local distance = (zr.Position - grenade.Position).Magnitude
                    if distance <= radius then
                        local creator = zh:FindFirstChild("creator") or Instance.new("ObjectValue")
                        creator.Name = "creator"; creator.Value = player; creator.Parent = zh
                        zh:TakeDamage(180 * (1 - distance/radius))
                    end
                end
            end
            grenade:Destroy()
            Debris:AddItem(blast,1)
        end)
        StateRemote:FireClient(player,{notice="Grenade thrown"})
    end
end)

FireRemote.OnServerEvent:Connect(function(player, direction)
    if not allowRemote(player,"Fire",0.035) then return end
    local state = combatState[player]
    if not state or typeof(direction) ~= "Vector3" or direction.Magnitude < 0.5 or direction.Magnitude > 1.5 then return end
    if state.reloading then return end
    local now = os.clock()
    local weapon = weaponData(player)
    local upgrades=(profiles[player] and profiles[player].weaponUpgrades or {})[state.weapon] or {}
    local attachments=(profiles[player] and profiles[player].equippedAttachments or {})[state.weapon] or {}
    local rateScale=1
    for id,on in pairs(attachments) do if on and ProgressionConfig.Attachments[id] then rateScale*=ProgressionConfig.Attachments[id].FireRate or 1 end end
    if now-state.lastShot < weapon.FireRate*rateScale then return end
    if state.ammo <= 0 then
        StateRemote:FireClient(player, {empty = true, ammo = state.ammo, reserve = state.reserve})
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local head = character and character:FindFirstChild("Head")
    if not humanoid or humanoid.Health <= 0 or not head then return end

    state.lastShot = now
    state.ammo -= 1
    ZombieSensesService.RegisterNoise(head.Position, 190, player.UserId)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    local damageScale=1+(tonumber(upgrades.Damage) or 0)*0.08
    local rangeScale=1+(tonumber(upgrades.Range) or 0)*0.08
    local attachmentRange,attachmentDamage=1,1
    for id,on in pairs(attachments) do if on and ProgressionConfig.Attachments[id] then local att=ProgressionConfig.Attachments[id]; attachmentRange*=att.Range or 1; attachmentDamage*=att.Damage or 1 end end
    local result = Workspace:Raycast(head.Position, direction.Unit * weapon.Range * rangeScale * attachmentRange, params)
    local tracerEnd = result and result.Position or (head.Position + direction.Unit * weapon.Range)
    EffectsRemote:FireAllClients({kind="bullet",from=head.Position,to=tracerEnd})
    if result then
        local targetModel = result.Instance:FindFirstAncestorOfClass("Model")
        local targetHumanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
        if targetHumanoid and ZombieService.IsZombie(targetModel) and targetHumanoid.Health > 0 then
            local creator = targetHumanoid:FindFirstChild("creator") or Instance.new("ObjectValue")
            creator.Name = "creator"
            creator.Value = player
            creator.Parent = targetHumanoid
            local profile = profiles[player]
            local level = profile and profile.damageLevel or 0
            local classData = profile and GameConfig.Classes[profile.class] or GameConfig.Classes.Assault
            local classMultiplier = classData and classData.DamageMultiplier or 1
            local boost = state.damageBoostUntil and os.clock() < state.damageBoostUntil and 1.5 or 1
            local perks=(profile and profile.classPerks and profile.classPerks[profile.class]) or {}
            local perkScale=(perks.DeadEye and 1.08 or 1)*(perks.CombatDrill and 1.05 or 1)*(perks.Veteran and 1.10 or 1)*(perks.Warrior and 1.08 or 1)
            local dealt = math.min(targetHumanoid.Health, WeaponService.CalculateDamage(weapon, level, classMultiplier, boost) * damageScale * attachmentDamage * perkScale)
            targetHumanoid:TakeDamage(dealt)
            if matchStats[player] then matchStats[player].damage += dealt end
            EffectsRemote:FireAllClients({kind="blood",position=result.Position})
            EffectsRemote:FireClient(player,{kind="hitmarker",headshot=result.Instance.Name=="Head",killed=targetHumanoid.Health<=0})
        end
    end
    StateRemote:FireClient(player, {ammo = state.ammo, reserve = state.reserve})
end)

ReloadRemote.OnServerEvent:Connect(function(player)
    if not allowRemote(player,"Reload",0.25) then return end
    local state = combatState[player]
    local weapon = weaponData(player)
    if not state or state.reloading or state.reserve <= 0 then return end
    local p=profiles[player]
    local upgrades=p and p.weaponUpgrades and p.weaponUpgrades[state.weapon] or {}
    local attachments=p and p.equippedAttachments and p.equippedAttachments[state.weapon] or {}
    local magazineScale=1+(tonumber(upgrades.Magazine) or 0)*0.12
    if attachments.Magazine then magazineScale*=ProgressionConfig.Attachments.Magazine.Magazine or 1 end
    local capacity=math.floor(weapon.MagazineSize*magazineScale)
    if state.ammo>=capacity then return end
    state.reloading = true
    StateRemote:FireClient(player, {reloading = true, ammo = state.ammo, reserve = state.reserve})
    local profile=profiles[player]
    local upgrades=profile and profile.weaponUpgrades and profile.weaponUpgrades[state.weapon] or {}
    local reloadScale=1-(tonumber(upgrades.Reload) or 0)*0.08
    local perkSet=profile and profile.classPerks and profile.classPerks[profile.class] or {}
    if perkSet.QuickHands then reloadScale*=0.90 end
    task.delay(weapon.ReloadSeconds*reloadScale, function()
        if not player.Parent or combatState[player] ~= state then return end
        local profile=profiles[player]
        local upgrades=profile and profile.weaponUpgrades and profile.weaponUpgrades[state.weapon] or {}
        local attachments=profile and profile.equippedAttachments and profile.equippedAttachments[state.weapon] or {}
        local magazineScale=1+(tonumber(upgrades.Magazine) or 0)*0.12
        if attachments.Magazine then magazineScale*=ProgressionConfig.Attachments.Magazine.Magazine or 1 end
        local capacity=math.floor(weapon.MagazineSize*magazineScale)
        local perks=profile and profile.classPerks and profile.classPerks[profile.class] or {}
        if perks.AmmoSaver then capacity+=2 end
        local amount=math.min(state.reserve,math.max(0,capacity-state.ammo))
        state.ammo += amount
        state.reserve -= amount
        state.reloading = false
        StateRemote:FireClient(player, {ammo = state.ammo, reserve = state.reserve, reloaded = true})
    end)
end)

buildMap()
local initialChapter = 1
for _, joiningPlayer in ipairs(Players:GetPlayers()) do initialChapter = math.clamp(math.floor(tonumber(joiningPlayer:GetAttribute("CampaignChapter")) or 1),1,4); break end
CampaignMapService.Apply(Workspace, initialChapter)
task.spawn(function()
    while true do
        task.wait(1)
        for player,profile in pairs(profiles) do
            if player.Parent and profile.droneRechargePerk then
                local now=os.clock(); local nextAt=player:GetAttribute("DroneNextRecharge")
                if not nextAt then nextAt=now+(GameConfig.DroneAutoRechargeSeconds or 90); player:SetAttribute("DroneNextRecharge",nextAt) end
                if now>=nextAt then
                    local charges=player:GetAttribute("DroneCharges") or 0
                    if charges<(GameConfig.DroneMaxCharges or 2) then player:SetAttribute("DroneCharges",charges+1); StateRemote:FireClient(player,{droneCharges=charges+1,notice="Auto-Recharge: +1 Drone charge"}) end
                    player:SetAttribute("DroneNextRecharge",now+(GameConfig.DroneAutoRechargeSeconds or 90))
                end
            end
        end
    end
end)
task.spawn(function()
    while true do
        task.wait(GameConfig.IntermissionSeconds)
        if WaveService.HasActivePlayers(Players:GetPlayers()) then
            currentWave += 1
            sendState()
            spawnWave(currentWave)
            while aliveZombies > 0 and matchActive and WaveService.HasActivePlayers(Players:GetPlayers()) and not matchEscaped do
                wakeDormantAmbushesIfLastThreats()
                task.wait(1)
            end
            if not matchActive then continue end
            for _,player in ipairs(Players:GetPlayers()) do
                if player:GetAttribute("InLobby") ~= true and matchStats[player] then
                    local waveCleared = not matchEscaped and aliveZombies <= 0
                    if waveCleared then matchStats[player].waves = currentWave end
                    local profile = profiles[player]
                    if profile and waveCleared then
                        local className = profile.class or "Assault"
                        profile.classXP[className] = (profile.classXP[className] or 0) + 25
                        updateCampaignProgress(player, "waves", 1)
                    end
                end
            end
            if currentWave >= MAX_MATCH_WAVES and not matchEscaped then
                StateRemote:FireAllClients({notice="Horde đã tràn qua thành phố. Hoàn thành nhiệm vụ tuyến đường và sơ tán để kết thúc chiến dịch."})
                while matchActive and not matchEscaped and WaveService.HasActivePlayers(Players:GetPlayers()) do
                    task.wait(1)
                end
                if not matchActive then continue end
            end
            if matchEscaped then
                for _,player in ipairs(Players:GetPlayers()) do
                    if player:GetAttribute("InLobby") ~= true then
                        local profile, state, stats = profiles[player], combatState[player], player:FindFirstChild("leaderstats")
                        local run = matchStats[player] or {kills=0, damage=0, waves=MAX_MATCH_WAVES}
                        if profile and state and stats then
                            local earnedCoins = 100 + run.kills * 3 + run.waves * 20 + (matchEscaped and (GameConfig.ExtractionRewardCoins or 150) or 0)
                            local blueReward=0
                            local challengeId=player:GetAttribute("ChallengeMode")
                            if challengeId and ProgressionConfig.Challenges[challengeId] then
                                local valid=challengeId=="LastStand" and player.Character and player.Character:FindFirstChildOfClass("Humanoid") and player.Character:FindFirstChildOfClass("Humanoid").Health>=player.Character:FindFirstChildOfClass("Humanoid").MaxHealth*0.75
                                    or challengeId=="HeadHunter" and run.kills>=20
                                    or challengeId=="NoSupply" and (player:GetAttribute("ChallengeUsedSupply")~=true)
                                if valid then blueReward=ProgressionConfig.Challenges[challengeId].Reward; profile.blueCoins=(profile.blueCoins or 0)+blueReward end
                                player:SetAttribute("ChallengeMode",nil); player:SetAttribute("ChallengeUsedSupply",false)
                            end
                            stats.Coins.Value += earnedCoins
                            local className = profile.class or "Assault"
                            profile.classXP[className] = (profile.classXP[className] or 0) + run.kills * 2
                            local usedWeapon = state.weapon
                            profile.weaponXP[usedWeapon] = (profile.weaponXP[usedWeapon] or 0) + math.floor(run.damage / 20)
                            local oldWeapon = sessionLoadouts[player] or DEFAULT_WEAPON
                            local oldItem = WeaponConfig[oldWeapon] or WeaponConfig[DEFAULT_WEAPON]
                            profile.equipped, state.weapon = oldWeapon, oldWeapon
                            state.ammo, state.reserve, state.reloading = oldItem.MagazineSize, oldItem.StartingReserve, false
                            player:SetAttribute("InLobby", true)
                            stopDrone(player)
                            updateCharacterAppearance(player)
                            StateRemote:FireClient(player,{matchResults=true, waves=run.waves, kills=run.kills,
                                classXP=profile.classXP[className], weaponXP=profile.weaponXP[usedWeapon],
                                coins=earnedCoins, blueCoins=blueReward, notice=matchEscaped and "CITY EVACUATED • Survived and moved to the next city" or "SWARM RUSH COMPLETE • Field loot returned"})
                            profilePayload(player,"Match rewards saved")
                            saveProfile(player)
                        end
                    end
                end
                matchActive = false
                matchEscaped = false
                currentWave = 0
                matchStats = {}
                sessionLoadouts = {}
                for _,zombie in ipairs(zombiesFolder:GetChildren()) do zombie:Destroy() end
                aliveZombies = 0
                sendState()
            end
            for _,player in ipairs(Players:GetPlayers()) do
                if matchActive and not matchEscaped and player:GetAttribute("InLobby") ~= true then
                local supplies=player:GetAttribute("Supplies") or 0
                player:SetAttribute("Supplies",supplies+(GameConfig.HordeWaveSupplies or 15))
                StateRemote:FireClient(player,{supplies=player:GetAttribute("Supplies"),notice="Wave cleared: +"..(GameConfig.HordeWaveSupplies or 15).." Supplies"})
                end
            end
            task.wait(4)
        end
    end
end)
