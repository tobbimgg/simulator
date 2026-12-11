-- Touch-friendly combat HUD. Uses the default Roblox third-person camera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local fireEvent = ReplicatedStorage:WaitForChild("CombatFire")
local reloadEvent = ReplicatedStorage:WaitForChild("CombatReload")
local updateEvent = ReplicatedStorage:WaitForChild("CombatUpdate")

local gui = Instance.new("ScreenGui")
gui.Name = "ZombieCombatHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function rounded(instance)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = instance
end

local function label(name, text, size, position)
    local item = Instance.new("TextLabel")
    item.Name = name
    item.Size = size
    item.Position = position
    item.BackgroundColor3 = Color3.fromRGB(18, 23, 28)
    item.BackgroundTransparency = 0.2
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Font = Enum.Font.GothamBold
    item.TextScaled = true
    item.Text = text
    item.Parent = gui
    rounded(item)
    return item
end

local function button(name, text, size, position, color)
    local item = Instance.new("TextButton")
    item.Name = name
    item.Size = size
    item.Position = position
    item.BackgroundColor3 = color
    item.BackgroundTransparency = 0.08
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Font = Enum.Font.GothamBlack
    item.TextScaled = true
    item.Text = text
    item.Parent = gui
    rounded(item)
    return item
end

local ammoLabel = label("Ammo", "12 / 72", UDim2.fromOffset(150, 42), UDim2.new(1, -165, 1, -62))
local waveLabel = label("Wave", "WAVE 1", UDim2.fromOffset(130, 38), UDim2.new(0, 14, 0, 14))
local hintLabel = label("Hint", "SURVIVE THE HORDE", UDim2.fromOffset(220, 32), UDim2.new(0.5, -110, 0, 14))
local fireButton = button("FireButton", "FIRE", UDim2.fromOffset(104, 104), UDim2.new(1, -125, 1, -190), Color3.fromRGB(180, 55, 48))
local reloadButton = button("ReloadButton", "RELOAD", UDim2.fromOffset(92, 48), UDim2.new(1, -115, 1, -78), Color3.fromRGB(55, 105, 155))
local crosshair = label("Crosshair", "+", UDim2.fromOffset(32, 32), UDim2.new(0.5, -16, 0.5, -16))
crosshair.BackgroundTransparency = 1

local function shoot()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local ray = camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
    fireEvent:FireServer(ray.Direction)
end

fireButton.Activated:Connect(shoot)
reloadButton.Activated:Connect(function()
    reloadEvent:FireServer()
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        shoot()
    elseif input.KeyCode == Enum.KeyCode.R then
        reloadEvent:FireServer()
    end
end)

updateEvent.OnClientEvent:Connect(function(ammo, reserve, message)
    ammoLabel.Text = tostring(ammo) .. " / " .. tostring(reserve)
    if message and message ~= "" then
        hintLabel.Text = string.upper(message)
        task.delay(1.8, function()
            if hintLabel.Parent then hintLabel.Text = "SURVIVE THE HORDE" end
        end)
    end
end)

local waveValue = Workspace:WaitForChild("CurrentWave", 30)
if waveValue then
    local function updateWave()
        waveLabel.Text = "WAVE " .. tostring(waveValue.Value)
    end
    updateWave()
    waveValue:GetPropertyChangedSignal("Value"):Connect(updateWave)
end
