-- Server-authoritative starter pistol.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local function getRemote(name)
    local remote = ReplicatedStorage:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = ReplicatedStorage
    end
    return remote
end

local fireEvent = getRemote("CombatFire")
local reloadEvent = getRemote("CombatReload")
local updateEvent = getRemote("CombatUpdate")

local MAG_SIZE, START_RESERVE = 12, 72
local DAMAGE, RANGE, FIRE_DELAY, RELOAD_TIME = 34, 260, 0.24, 1.65
local playerState = {}

local function updateClient(player, message)
    local state = playerState[player]
    if state then updateEvent:FireClient(player, state.ammo, state.reserve, message or "") end
end

Players.PlayerAdded:Connect(function(player)
    playerState[player] = {ammo = MAG_SIZE, reserve = START_RESERVE, lastShot = 0, reloading = false}
    task.defer(updateClient, player, "Ready")
end)

Players.PlayerRemoving:Connect(function(player)
    playerState[player] = nil
end)

reloadEvent.OnServerEvent:Connect(function(player)
    local state = playerState[player]
    if not state or state.reloading or state.ammo >= MAG_SIZE or state.reserve <= 0 then return end
    state.reloading = true
    updateClient(player, "Reloading")
    task.delay(RELOAD_TIME, function()
        if not player.Parent or playerState[player] ~= state then return end
        local amount = math.min(MAG_SIZE - state.ammo, state.reserve)
        state.ammo += amount
        state.reserve -= amount
        state.reloading = false
        updateClient(player, "Loaded")
    end)
end)

fireEvent.OnServerEvent:Connect(function(player, direction)
    local state = playerState[player]
    if not state or state.reloading or typeof(direction) ~= "Vector3" or direction.Magnitude < 0.9 then return end
    local now = os.clock()
    if now - state.lastShot < FIRE_DELAY then return end
    if state.ammo <= 0 then updateClient(player, "Press reload"); return end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local head = character and character:FindFirstChild("Head")
    if not humanoid or humanoid.Health <= 0 or not head then return end

    state.lastShot = now
    state.ammo -= 1
    updateClient(player, "")

    local origin = head.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    params.IgnoreWater = true
    local result = workspace:Raycast(origin, direction.Unit * RANGE, params)

    local hitPosition = origin + direction.Unit * RANGE
    if result then
        hitPosition = result.Position
        local model = result.Instance:FindFirstAncestorOfClass("Model")
        local targetHumanoid = model and model:FindFirstChildOfClass("Humanoid")
        if targetHumanoid and model:GetAttribute("IsZombie") == true and targetHumanoid.Health > 0 then
            targetHumanoid:TakeDamage(DAMAGE)
            if targetHumanoid.Health <= 0 then
                local stats = player:FindFirstChild("leaderstats")
                local coins = stats and stats:FindFirstChild("Coins")
                local kills = stats and stats:FindFirstChild("Kills")
                if coins then coins.Value += 10 end
                if kills then kills.Value += 1 end
            end
        end
    end

    local distance = (hitPosition - origin).Magnitude
    local tracer = Instance.new("Part")
    tracer.Name = "BulletTracer"
    tracer.Anchored = true
    tracer.CanCollide = false
    tracer.Material = Enum.Material.Neon
    tracer.Color = Color3.fromRGB(255, 220, 120)
    tracer.Size = Vector3.new(0.055, 0.055, distance)
    tracer.CFrame = CFrame.lookAt(origin, hitPosition) * CFrame.new(0, 0, -distance/2)
    tracer.Parent = workspace
    Debris:AddItem(tracer, 0.055)
end)
