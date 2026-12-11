-- Simple blocky zombie NPCs and escalating wave loop.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local zombieFolder = Workspace:FindFirstChild("Zombies") or Instance.new("Folder")
zombieFolder.Name = "Zombies"
zombieFolder.Parent = Workspace

local function makeZombie(position, wave)
    local model = Instance.new("Model")
    model.Name = "Walker"
    model:SetAttribute("IsZombie", true)

    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(2, 2, 1)
    root.Transparency = 1
    root.CanCollide = false
    root.Anchored = false
    root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
    root.Parent = model

    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(2, 2, 1)
    torso.Color = Color3.fromRGB(74, 105, 70)
    torso.Material = Enum.Material.SmoothPlastic
    torso.Parent = model
    torso.CFrame = root.CFrame

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.Parent = root

    local function addBodyPart(name, size, offset, color)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Color = color or torso.Color
        part.Material = Enum.Material.SmoothPlastic
        part.CanCollide = false
        part.CFrame = torso.CFrame * CFrame.new(offset)
        part.Parent = model
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = torso
        weld.Part1 = part
        weld.Parent = part
    end

    addBodyPart("Head", Vector3.new(1.25, 1.25, 1.25), Vector3.new(0, 1.65, 0), Color3.fromRGB(103, 132, 82))
    addBodyPart("Left Arm", Vector3.new(0.7, 2, 0.7), Vector3.new(-1.35, 0, 0))
    addBodyPart("Right Arm", Vector3.new(0.7, 2, 0.7), Vector3.new(1.35, 0, 0))
    addBodyPart("Left Leg", Vector3.new(0.8, 1.7, 0.8), Vector3.new(-0.5, -1.75, 0), Color3.fromRGB(52, 60, 49))
    addBodyPart("Right Leg", Vector3.new(0.8, 1.7, 0.8), Vector3.new(0.5, -1.75, 0), Color3.fromRGB(52, 60, 49))

    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = 70 + wave * 12
    humanoid.Health = humanoid.MaxHealth
    humanoid.WalkSpeed = math.min(10 + wave * 0.45, 17)
    humanoid.DisplayName = "Zombie"
    humanoid.BreakJointsOnDeath = false
    humanoid.Parent = model

    model.PrimaryPart = root
    model.Parent = zombieFolder
    pcall(function() root:SetNetworkOwner(nil) end)

    humanoid.Died:Connect(function()
        task.delay(2, function()
            if model.Parent then model:Destroy() end
        end)
    end)
    return model, humanoid
end

local function nearestSurvivor(position)
    local nearest, nearestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if humanoid and root and humanoid.Health > 0 then
            local distance = (root.Position - position).Magnitude
            if not nearestDistance or distance < nearestDistance then
                nearest = {humanoid = humanoid, root = root}
                nearestDistance = distance
            end
        end
    end
    return nearest, nearestDistance
end

local function startZombieAI(model, humanoid)
    task.spawn(function()
        local lastAttack = 0
        while model.Parent and humanoid.Health > 0 do
            local root = model.PrimaryPart
            local target, distance = root and nearestSurvivor(root.Position)
            if target then
                humanoid:MoveTo(target.root.Position)
                if distance and distance < 4.5 and os.clock() - lastAttack >= 1.2 then
                    lastAttack = os.clock()
                    target.humanoid:TakeDamage(12)
                end
            end
            task.wait(0.65)
        end
    end)
end

local function spawnWave(wave)
    local map = Workspace:FindFirstChild("ZombieCity")
    local folder = map and map:FindFirstChild("ZombieSpawnPoints")
    local points = folder and folder:GetChildren() or {}
    local count = math.min(4 + wave * 2, 22)
    for i = 1, count do
        local position
        if #points > 0 then
            position = points[((i-1) % #points) + 1].Position
        else
            position = Vector3.new(math.random(-100, 100), 2, math.random(-100, 100))
        end
        local model, humanoid = makeZombie(position, wave)
        startZombieAI(model, humanoid)
        task.wait(0.35)
    end
end

local waveValue = Workspace:FindFirstChild("CurrentWave") or Instance.new("IntValue")
waveValue.Name = "CurrentWave"
waveValue.Parent = Workspace

task.wait(5)
local wave = 0
while true do
    wave += 1
    waveValue.Value = wave
    print("Zombie Survival - Wave", wave)
    spawnWave(wave)
    repeat task.wait(1) until #zombieFolder:GetChildren() == 0
    task.wait(8)
end
