-- CompanionService.lua
-- Lightweight cosmetic K9 follower with short-lived team-visible infected marking.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CompanionConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CompanionConfig"))

local CompanionService = {}
local active = {}

local function addPart(model, name, size, color, offset, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    if shape then part.Shape = shape end
    part.CFrame = CFrame.new(offset)
    part.Parent = model
    return part
end

local function createK9(player)
    local model = Instance.new("Model")
    model.Name = "K9Scout_" .. tostring(player.UserId)
    model:SetAttribute("CompanionOwnerUserId", player.UserId)
    local root = Instance.new("Part")
    root.Name = "Root"
    root.Size = Vector3.new(1, 1, 1)
    root.Transparency = 1
    root.Anchored = true
    root.CanCollide = false
    root.CanTouch = false
    root.CanQuery = false
    root.Parent = model
    model.PrimaryPart = root

    local brown = Color3.fromRGB(112, 78, 52)
    local dark = Color3.fromRGB(48, 43, 38)
    local tan = Color3.fromRGB(178, 143, 105)
    addPart(model, "Body", Vector3.new(2.0, 1.05, 1.05), brown, Vector3.new(0, 0.25, 0))
    addPart(model, "Chest", Vector3.new(0.9, 0.9, 0.9), tan, Vector3.new(0, 0.22, -0.55))
    addPart(model, "Head", Vector3.new(0.92, 0.82, 0.82), brown, Vector3.new(0, 0.48, -0.92))
    addPart(model, "Muzzle", Vector3.new(0.52, 0.36, 0.48), tan, Vector3.new(0, 0.28, -1.32))
    addPart(model, "Nose", Vector3.new(0.22, 0.18, 0.16), dark, Vector3.new(0, 0.34, -1.58))
    addPart(model, "EarLeft", Vector3.new(0.22, 0.48, 0.28), dark, Vector3.new(-0.34, 0.94, -0.88))
    addPart(model, "EarRight", Vector3.new(0.22, 0.48, 0.28), dark, Vector3.new(0.34, 0.94, -0.88))
    addPart(model, "LegFrontLeft", Vector3.new(0.28, 0.72, 0.32), dark, Vector3.new(-0.58, -0.55, -0.35))
    addPart(model, "LegFrontRight", Vector3.new(0.28, 0.72, 0.32), dark, Vector3.new(0.58, -0.55, -0.35))
    addPart(model, "LegBackLeft", Vector3.new(0.3, 0.72, 0.32), dark, Vector3.new(-0.58, -0.55, 0.42))
    addPart(model, "LegBackRight", Vector3.new(0.3, 0.72, 0.32), dark, Vector3.new(0.58, -0.55, 0.42))
    local tail = addPart(model, "Tail", Vector3.new(0.22, 0.22, 0.75), dark, Vector3.new(0, 0.52, 0.78))
    tail:SetAttribute("LocalCFrame", tail.CFrame)
    local collar = addPart(model, "FieldCollar", Vector3.new(0.9, 0.16, 0.82), Color3.fromRGB(55, 105, 75), Vector3.new(0, 0.55, -0.58))
    collar.Material = Enum.Material.Metal
    local tag = addPart(model, "K9Tag", Vector3.new(0.22, 0.24, 0.08), Color3.fromRGB(205, 175, 95), Vector3.new(0, 0.32, -0.98))
    tag.Material = Enum.Material.Metal
    model.Parent = workspace
    return model
end


local function createRootedModel(player, name)
    local model = Instance.new("Model")
    model.Name = name .. "_" .. tostring(player.UserId)
    model:SetAttribute("CompanionOwnerUserId", player.UserId)
    local root = Instance.new("Part")
    root.Name = "Root"
    root.Size = Vector3.new(1, 1, 1)
    root.Transparency = 1
    root.Anchored = true
    root.CanCollide = false
    root.CanTouch = false
    root.CanQuery = false
    root.Parent = model
    model.PrimaryPart = root
    return model
end

local function createReconDrone(player)
    local model = createRootedModel(player, "ReconDrone")
    local shell = addPart(model, "DroneShell", Vector3.new(1.8, 0.65, 1.8),
        Color3.fromRGB(65, 83, 98), Vector3.new(0, 0, 0), Enum.PartType.Ball)
    shell.Material = Enum.Material.Metal
    local eye = addPart(model, "ScannerEye", Vector3.new(0.48, 0.48, 0.48),
        Color3.fromRGB(85, 190, 255), Vector3.new(0, -0.05, -0.82), Enum.PartType.Ball)
    eye.Material = Enum.Material.Neon
    local glow = Instance.new("PointLight")
    glow.Color = eye.Color
    glow.Brightness = 0.65
    glow.Range = 12
    glow.Shadows = false
    glow.Parent = eye
    for _, side in ipairs({-1, 1}) do
        for _, forward in ipairs({-1, 1}) do
            local arm = addPart(model, "RotorArm", Vector3.new(1.1, 0.12, 0.18),
                Color3.fromRGB(42, 49, 57), Vector3.new(side * 0.9, 0.12, forward * 0.72))
            arm.Orientation = Vector3.new(0, side * forward * 35, 0)
            local rotor = addPart(model, "Rotor", Vector3.new(0.62, 0.08, 0.62),
                Color3.fromRGB(125, 145, 155), Vector3.new(side * 1.28, 0.2, forward * 1.02),
                Enum.PartType.Cylinder)
            rotor.Orientation = Vector3.new(0, 0, 90)
            rotor:SetAttribute("LocalCFrame", rotor.CFrame)
        end
    end
    model.Parent = workspace
    return model
end

local function createFieldBot(player)
    local model = createRootedModel(player, "FieldBot")
    local body = addPart(model, "Body", Vector3.new(1.45, 1.55, 1.05),
        Color3.fromRGB(74, 91, 82), Vector3.new(0, 0.05, 0))
    body.Material = Enum.Material.Metal
    local head = addPart(model, "Head", Vector3.new(1.15, 0.72, 0.82),
        Color3.fromRGB(91, 111, 103), Vector3.new(0, 0.95, -0.08))
    head.Material = Enum.Material.Metal
    local visor = addPart(model, "Visor", Vector3.new(0.72, 0.2, 0.12),
        Color3.fromRGB(105, 225, 170), Vector3.new(0, 0.98, -0.51))
    visor.Material = Enum.Material.Neon
    for _, x in ipairs({-0.48, 0.48}) do
        addPart(model, "Arm", Vector3.new(0.28, 1.05, 0.32),
            Color3.fromRGB(48, 57, 54), Vector3.new(x, -0.12, 0))
        addPart(model, "Foot", Vector3.new(0.48, 0.25, 0.62),
            Color3.fromRGB(39, 45, 43), Vector3.new(x, -0.9, -0.08))
    end
    local beacon = addPart(model, "Beacon", Vector3.new(0.28, 0.28, 0.28),
        Color3.fromRGB(105, 225, 170), Vector3.new(0, 1.45, 0), Enum.PartType.Ball)
    beacon.Material = Enum.Material.Neon
    model.Parent = workspace
    return model
end

local function createCompanion(player, companionId, definition)
    if definition.Model == "Drone" then return createReconDrone(player) end
    if definition.Model == "Bot" then return createFieldBot(player) end
    return createK9(player)
end

function CompanionService.Unequip(player)
    local record = active[player]
    if record then
        record.running = false
        if record.model then record.model:Destroy() end
        active[player] = nil
    end
end

local function animateCompanion(model, companionId, elapsed)
    if not model or not model.Parent then return end
    local bob = math.sin(elapsed * (companionId == "ReconDrone" and 3.4 or 5.2))
    local yaw = math.sin(elapsed * 1.7) * 0.035
    local pivot = model:GetPivot()
    local lift = companionId == "ReconDrone" and bob * 0.34 or bob * 0.09
    model:PivotTo(pivot * CFrame.new(0, lift, 0) * CFrame.Angles(0, yaw, 0))
    if companionId == "ReconDrone" then
        for _, part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") and part.Name == "Rotor" then
                local base = part:GetAttribute("LocalCFrame")
                if base then part.CFrame = model:GetPivot() * base * CFrame.Angles(0, elapsed * 8, 0) end
            end
        end
    elseif companionId == "FieldBot" then
        local beacon = model:FindFirstChild("Beacon")
        if beacon then beacon.Transparency = 0.12 + (math.sin(elapsed * 5) + 1) * 0.18 end
    elseif companionId == "K9Scout" then
        local tail = model:FindFirstChild("Tail")
        if tail then
            local base = tail:GetAttribute("LocalCFrame")
            if base then tail.CFrame = model:GetPivot() * base * CFrame.Angles(math.sin(elapsed * 7) * 0.22, 0, 0) end
        end
    end
end

function CompanionService.Equip(player, companionId, zombiesFolder)
    local definition = CompanionConfig[companionId]
    if not definition or not player or not player.Parent then return false end
    CompanionService.Unequip(player)
    local model = createCompanion(player, companionId, definition)
    local record = {model = model, running = true}
    active[player] = record

    task.spawn(function()
        local nextMark = 0
        local startedAt = os.clock()
        while record.running and active[player] == record and model.Parent and player.Parent do
            local character = player.Character
            local ownerRoot = character and character:FindFirstChild("HumanoidRootPart")
            if ownerRoot then
                local desired = ownerRoot.Position - ownerRoot.CFrame.LookVector * (definition.FollowDistance or 4)
                    + ownerRoot.CFrame.RightVector * (definition.FollowSideOffset or 2)
                desired = Vector3.new(desired.X, ownerRoot.Position.Y + (definition.FollowHeight or -2.4), desired.Z)
                local current = model:GetPivot().Position
                local follow = current:Lerp(desired, 0.28)
                local lookAt = Vector3.new(ownerRoot.Position.X, follow.Y, ownerRoot.Position.Z)
                if (lookAt - follow).Magnitude > 0.1 then
                    model:PivotTo(CFrame.lookAt(follow, lookAt))
                else
                    model:PivotTo(CFrame.new(follow))
                end

                local now = os.clock()
                animateCompanion(model, companionId, now - startedAt)
                if now >= nextMark and zombiesFolder and zombiesFolder.Parent then
                    local nearest, nearestDistance
                    for _, zombie in ipairs(zombiesFolder:GetChildren()) do
                        local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")
                        local humanoid = zombie:FindFirstChildOfClass("Humanoid")
                        if zombieRoot and humanoid and humanoid.Health > 0 then
                            local distance = (zombieRoot.Position - ownerRoot.Position).Magnitude
                            if distance <= (definition.MarkRange or 55) and (not nearestDistance or distance < nearestDistance) then
                                nearest, nearestDistance = zombie, distance
                            end
                        end
                    end
                    if nearest then
                        local markName = "CompanionMark_" .. tostring(player.UserId)
                        local old = nearest:FindFirstChild(markName)
                        if old then old:Destroy() end
                        local highlight = Instance.new("Highlight")
                        highlight.Name = markName
                        highlight.Adornee = nearest
                        highlight.FillColor = definition.MarkColor or Color3.fromRGB(210, 155, 65)
                        highlight.OutlineColor = definition.MarkColor or Color3.fromRGB(255, 225, 150)
                        highlight.FillTransparency = 0.78
                        highlight.OutlineTransparency = 0
                        highlight.DepthMode = Enum.HighlightDepthMode.Occluded
                        highlight.Parent = nearest
                        Debris:AddItem(highlight, definition.MarkDuration or 1.6)
                    end
                    nextMark = now + (definition.MarkInterval or 3)
                end
            end
            task.wait(0.15)
        end
        if active[player] == record then active[player] = nil end
        if model.Parent then model:Destroy() end
    end)
    return true
end

return CompanionService
