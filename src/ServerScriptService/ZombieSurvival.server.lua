-- ZombieSurvival.server.lua
-- Place in ServerScriptService. Server owns waves, zombie damage, ammo and rewards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local DataStoreService = game:GetService("DataStoreService")
local PlayerStore = DataStoreService:GetDataStore("ZombieSurvival_PlayerData_v2")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))
local WeaponConfig = require(Modules:WaitForChild("WeaponConfig"))
local DEFAULT_WEAPON = "Rifle"
local MAX_DAMAGE_LEVEL = 5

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

local zombiesFolder = Workspace:FindFirstChild("Zombies") or Instance.new("Folder")
zombiesFolder.Name = "Zombies"
zombiesFolder.Parent = Workspace

local combatState, profiles = {}, {}
local currentWave, aliveZombies = 0, 0

local function weaponData(player)
    local state = combatState[player]
    return WeaponConfig[state and state.weapon or DEFAULT_WEAPON] or WeaponConfig[DEFAULT_WEAPON]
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
        maxDamageLevel=MAX_DAMAGE_LEVEL, message=message or ""})
end

local function saveProfile(player)
    local profile = profiles[player]
    local stats = player:FindFirstChild("leaderstats")
    if not profile or not stats then return end
    local data = {coins=stats.Coins.Value, kills=stats.Kills.Value, unlocked=profile.unlocked,
        equipped=profile.equipped, damageLevel=profile.damageLevel}
    local ok, err = pcall(function()
        PlayerStore:SetAsync("player_" .. player.UserId, data)
    end)
    if not ok then warn("Zombie Survival save failed: " .. tostring(err)) end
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
    return p
end

local function buildMap()
    if Workspace:FindFirstChild("ZombieCityMap") then return end
    local map = Instance.new("Folder")
    map.Name = "ZombieCityMap"
    map.Parent = Workspace

    part(map, "Ground", Vector3.new(480, 2, 480), Vector3.new(0, -1, 0), Color3.fromRGB(72, 83, 70), Enum.Material.Grass)
    part(map, "MainRoad", Vector3.new(34, 0.3, 480), Vector3.new(0, 0.15, 0), Color3.fromRGB(42, 44, 46), Enum.Material.Asphalt)
    part(map, "CrossRoad", Vector3.new(480, 0.3, 30), Vector3.new(0, 0.17, 0), Color3.fromRGB(42, 44, 46), Enum.Material.Asphalt)

    local rng = Random.new(712)
    for i = 1, 18 do
        local x = (i % 2 == 0 and 1 or -1) * rng:NextNumber(48, 190)
        local z = rng:NextNumber(-190, 190)
        if math.abs(z) > 28 then
            local w, d, h = rng:NextNumber(24, 42), rng:NextNumber(24, 40), rng:NextNumber(18, 48)
            local building = part(map, "AbandonedBuilding", Vector3.new(w, h, d), Vector3.new(x, h/2, z), Color3.fromRGB(rng:NextInteger(75,115), rng:NextInteger(78,115), rng:NextInteger(78,115)), Enum.Material.Concrete)
            building.Anchored = true
            local roof = part(map, "Roof", Vector3.new(w+1, 1, d+1), Vector3.new(x, h+0.5, z), Color3.fromRGB(45,48,50), Enum.Material.Metal)
            roof.Parent = map
        end
    end

    for i = -5, 5 do
        if i ~= 0 then
            part(map, "RoadMarking", Vector3.new(1, 0.08, 12), Vector3.new(0, 0.35, i*38), Color3.fromRGB(220, 210, 160), Enum.Material.Neon)
        end
    end

    local spawn = Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
    spawn.Name = "SurvivorSpawn"
    spawn.Size = Vector3.new(12, 1, 12)
    spawn.Position = GameConfig.PlayerSpawn
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Transparency = 0.25
    spawn.Parent = Workspace
end

local function sendState()
    StateRemote:FireAllClients({
        wave = currentWave,
        alive = aliveZombies,
        ammo = nil,
        reserve = nil,
    })
end

local function makeZombie(position, wave, zombieType)
    zombieType = zombieType or "Walker"
    local variant = GameConfig.ZombieTypes[zombieType] or GameConfig.ZombieTypes.Walker
    local model = Instance.new("Model")
    model.Name = zombieType

    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(2, 2, 1)
    root.Position = Vector3.new(position.X, 1, position.Z)
    root.Transparency = 1
    root.CanCollide = false
    root.Parent = model

    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(2, 2, 1)
    torso.Position = root.Position
    torso.Color = variant.Color
    torso.Material = Enum.Material.SmoothPlastic
    torso.Parent = model

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Shape = Enum.PartType.Ball
    head.Size = Vector3.new(1.25, 1.25, 1.25)
    head.Position = root.Position + Vector3.new(0, 1.6, 0)
    head.Color = variant.HeadColor
    head.Parent = model

    local function weld(a, b)
        local w = Instance.new("WeldConstraint")
        w.Part0, w.Part1 = a, b
        w.Parent = a
    end
    weld(root, torso)
    weld(root, head)

    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = (GameConfig.ZombieHealth + (wave - 1) * GameConfig.ZombieHealthPerWave) * variant.HealthMultiplier
    humanoid.Health = humanoid.MaxHealth
    humanoid.WalkSpeed = variant.WalkSpeed
    humanoid.DisplayName = zombieType
    humanoid.Parent = model

    model.PrimaryPart = root
    model:SetAttribute("IsZombie", true)
    model:SetAttribute("ZombieType", zombieType)
    model.Parent = zombiesFolder
    root:SetNetworkOwner(nil)
    aliveZombies += 1
    sendState()

    local counted = false
    humanoid.Died:Connect(function()
        if counted then return end
        counted = true
        aliveZombies = math.max(0, aliveZombies - 1)
        local tag = humanoid:FindFirstChild("creator")
        if tag and tag.Value and tag.Value:IsA("Player") then
            local stats = tag.Value:FindFirstChild("leaderstats")
            if stats then
                stats.Kills.Value += 1
                stats.Coins.Value += 10
            end
        end
        sendState()
        Debris:AddItem(model, 2)
    end)

    task.spawn(function()
        local lastAttack = 0
        while model.Parent and humanoid.Health > 0 do
            local nearest, nearestDistance
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                    local distance = (targetRoot.Position - root.Position).Magnitude
                    if not nearestDistance or distance < nearestDistance then
                        nearest, nearestDistance = player, distance
                    end
                end
            end

            if nearest and nearest.Character then
                local targetRoot = nearest.Character:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = nearest.Character:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid then
                    humanoid:MoveTo(targetRoot.Position)
                    local attackDistance = zombieType == "Exploder" and GameConfig.ExploderDetonateDistance or GameConfig.ZombieAttackDistance
                    if nearestDistance and nearestDistance <= attackDistance and os.clock() - lastAttack >= GameConfig.ZombieAttackCooldown then
                        lastAttack = os.clock()
                        if zombieType == "Exploder" then
                            local blast = Instance.new("Part")
                            blast.Name = "ExploderBlast"
                            blast.Shape = Enum.PartType.Ball
                            blast.Size = Vector3.new(1, 1, 1)
                            blast.CFrame = root.CFrame
                            blast.Anchored = true
                            blast.CanCollide = false
                            blast.Material = Enum.Material.Neon
                            blast.Color = Color3.fromRGB(255, 95, 25)
                            blast.Transparency = 0.25
                            blast.Parent = Workspace
                            game:GetService("TweenService"):Create(blast, TweenInfo.new(0.25), {Size=Vector3.new(GameConfig.ExploderRadius*2, GameConfig.ExploderRadius*2, GameConfig.ExploderRadius*2), Transparency=1}):Play()
                            Debris:AddItem(blast, 0.35)
                            for _, victim in ipairs(Players:GetPlayers()) do
                                local victimCharacter = victim.Character
                                local victimRoot = victimCharacter and victimCharacter:FindFirstChild("HumanoidRootPart")
                                local victimHumanoid = victimCharacter and victimCharacter:FindFirstChildOfClass("Humanoid")
                                if victimRoot and victimHumanoid and victimHumanoid.Health > 0 and (victimRoot.Position-root.Position).Magnitude <= GameConfig.ExploderRadius then
                                    victimHumanoid:TakeDamage(GameConfig.ExploderDamage)
                                end
                            end
                            humanoid.Health = 0
                        else
                            targetHumanoid:TakeDamage(variant.Damage or GameConfig.ZombieDamage)
                        end
                    end
                end
            end
            task.wait(0.35)
        end
    end)
    return model
end

local function spawnWave(wave)
    local count = GameConfig.BaseZombiesPerWave + (wave - 1) * GameConfig.ZombiesPerWaveIncrease
    local activePlayers = Players:GetPlayers()
    if #activePlayers == 0 then return end
    for i = 1, count do
        local target = activePlayers[((i - 1) % #activePlayers) + 1]
        local character = target.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local center = root and root.Position or GameConfig.PlayerSpawn
        local angle = math.rad((i * 137) % 360)
        local distance = GameConfig.ZombieSpawnRadius + math.random(0, 18)
        local spawnPosition = center + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
        local zombieType = "Walker"
        if wave >= 2 and i % 7 == 0 then
            zombieType = "Runner"
        elseif wave >= 3 and i % 11 == 0 then
            zombieType = "Tank"
        elseif wave >= 4 and i % 13 == 0 then
            zombieType = "Exploder"
        end
        makeZombie(spawnPosition, wave, zombieType)
        task.wait(0.35)
    end
end

local function setupPlayer(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local kills = Instance.new("IntValue")
    kills.Name = "Kills"
    kills.Parent = stats
    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Parent = stats

    local profile = {unlocked={[DEFAULT_WEAPON]=true}, equipped=DEFAULT_WEAPON, damageLevel=0}
    local ok, data = pcall(function() return PlayerStore:GetAsync("player_" .. player.UserId) end)
    if ok and type(data) == "table" then
        coins.Value = math.max(0, tonumber(data.coins) or 0)
        kills.Value = math.max(0, tonumber(data.kills) or 0)
        if type(data.unlocked) == "table" then
            for name, owned in pairs(data.unlocked) do
                if WeaponConfig[name] and owned == true then profile.unlocked[name] = true end
            end
        end
        if type(data.equipped) == "string" and profile.unlocked[data.equipped] then profile.equipped = data.equipped end
        profile.damageLevel = math.clamp(math.floor(tonumber(data.damageLevel) or 0), 0, MAX_DAMAGE_LEVEL)
    elseif not ok then
        warn("Zombie Survival load failed: " .. tostring(data))
    end
    if not player.Parent then return end
    profiles[player] = profile
    local selected = WeaponConfig[profile.equipped]
    combatState[player] = {weapon=profile.equipped, ammo=selected.MagazineSize,
        reserve=selected.StartingReserve, lastShot=0, reloading=false}
    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid then humanoid.WalkSpeed = 16 end
    end)
    profilePayload(player, "Welcome back")
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do setupPlayer(player) end
Players.PlayerRemoving:Connect(function(player)
    saveProfile(player)
    combatState[player] = nil
    profiles[player] = nil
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

ShopRemote.OnServerEvent:Connect(function(player, action, itemName)
    local profile, state = profiles[player], combatState[player]
    local stats = player:FindFirstChild("leaderstats")
    if not profile or not state or not stats then return end
    if action == "Get" then profilePayload(player, "") return end

    if action == "Buy" or action == "Equip" then
        if type(itemName) ~= "string" or not WeaponConfig[itemName] then return end
        local item = WeaponConfig[itemName]
        if profile.unlocked[itemName] then
            if action == "Equip" then
                if state.reloading then profilePayload(player, "Wait for reload to finish") return end
                profile.equipped, state.weapon = itemName, itemName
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

FireRemote.OnServerEvent:Connect(function(player, direction)
    local state = combatState[player]
    if not state or typeof(direction) ~= "Vector3" or direction.Magnitude < 0.5 or direction.Magnitude > 1.5 then return end
    if state.reloading then return end
    local now = os.clock()
    local weapon = weaponData(player)
    if now - state.lastShot < weapon.FireRate then return end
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
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    local result = Workspace:Raycast(head.Position, direction.Unit * weapon.Range, params)
    if result then
        local targetModel = result.Instance:FindFirstAncestorOfClass("Model")
        local targetHumanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
        if targetHumanoid and targetModel:GetAttribute("IsZombie") == true and targetHumanoid.Health > 0 then
            local creator = targetHumanoid:FindFirstChild("creator") or Instance.new("ObjectValue")
            creator.Name = "creator"
            creator.Value = player
            creator.Parent = targetHumanoid
            local profile = profiles[player]
            local level = profile and profile.damageLevel or 0
            targetHumanoid:TakeDamage(math.floor(weapon.Damage * (1 + level * 0.15)))
        end
    end
    StateRemote:FireClient(player, {ammo = state.ammo, reserve = state.reserve})
end)

ReloadRemote.OnServerEvent:Connect(function(player)
    local state = combatState[player]
    local weapon = weaponData(player)
    if not state or state.reloading or state.ammo >= weapon.MagazineSize or state.reserve <= 0 then return end
    state.reloading = true
    StateRemote:FireClient(player, {reloading = true, ammo = state.ammo, reserve = state.reserve})
    task.delay(weapon.ReloadSeconds, function()
        if not player.Parent or combatState[player] ~= state then return end
        local amount = math.min(weapon.MagazineSize - state.ammo, state.reserve)
        state.ammo += amount
        state.reserve -= amount
        state.reloading = false
        StateRemote:FireClient(player, {ammo = state.ammo, reserve = state.reserve, reloaded = true})
    end)
end)

buildMap()
task.spawn(function()
    while true do
        task.wait(GameConfig.IntermissionSeconds)
        if #Players:GetPlayers() > 0 then
            currentWave += 1
            sendState()
            spawnWave(currentWave)
            while aliveZombies > 0 and #Players:GetPlayers() > 0 do
                task.wait(1)
            end
            task.wait(4)
        end
    end
end)
