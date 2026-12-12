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
    addPart(model, "Tail", Vector3.new(0.22, 0.22, 0.75), dark, Vector3.new(0, 0.52, 0.78))
    local collar = addPart(model, "FieldCollar", Vector3.new(0.9, 0.16, 0.82), Color3.fromRGB(55, 105, 75), Vector3.new(0, 0.55, -0.58))
    collar.Material = Enum.Material.Metal
    local tag = addPart(model, "K9Tag", Vector3.new(0.22, 0.24, 0.08), Color3.fromRGB(205, 175, 95), Vector3.new(0, 0.32, -0.98))
    tag.Material = Enum.Material.Metal
    model.Parent = workspace
    return model
end

function CompanionService.Unequip(player)
    local record = active[player]
    if record then
        record.running = false
        if record.model then record.model:Destroy() end
        active[player] = nil
    end
end

function CompanionService.Equip(player, companionId, zombiesFolder)
    local definition = CompanionConfig[companionId]
    if not definition or not player or not player.Parent then return false end
    CompanionService.Unequip(player)
    local model = createK9(player)
    local record = {model = model, running = true}
    active[player] = record

    task.spawn(function()
        local nextMark = 0
        while record.running and active[player] == record and model.Parent and player.Parent do
            local character = player.Character
            local ownerRoot = character and character:FindFirstChild("HumanoidRootPart")
            if ownerRoot then
                local desired = ownerRoot.Position - ownerRoot.CFrame.LookVector * 4 + ownerRoot.CFrame.RightVector * 2
                desired = Vector3.new(desired.X, ownerRoot.Position.Y - 2.4, desired.Z)
                local current = model:GetPivot().Position
                local follow = current:Lerp(desired, 0.28)
                local lookAt = Vector3.new(ownerRoot.Position.X, follow.Y, ownerRoot.Position.Z)
                if (lookAt - follow).Magnitude > 0.1 then
                    model:PivotTo(CFrame.lookAt(follow, lookAt))
                else
                    model:PivotTo(CFrame.new(follow))
                end

                local now = os.clock()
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
                        local old = nearest:FindFirstChild("K9ScoutMark")
                        if old then old:Destroy() end
                        local highlight = Instance.new("Highlight")
                        highlight.Name = "K9ScoutMark"
                        highlight.Adornee = nearest
                        highlight.FillColor = Color3.fromRGB(210, 155, 65)
                        highlight.OutlineColor = Color3.fromRGB(255, 225, 150)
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
