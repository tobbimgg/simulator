-- ZombieClient.client.lua
-- Place in StarterPlayer > StarterPlayerScripts (LocalScript).
-- Third-person mobile controls. Server validates fire rate, ammo and damage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ZombieRemotes")
local FireRemote = remotes:WaitForChild("Fire")
local ReloadRemote = remotes:WaitForChild("Reload")
local StateRemote = remotes:WaitForChild("State")

player.CameraMode = Enum.CameraMode.Classic
player.CameraMinZoomDistance = 8
player.CameraMaxZoomDistance = 16

local gui = Instance.new("ScreenGui")
gui.Name = "ZombieHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function makeLabel(name, text, size, position, anchor)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.AnchorPoint = anchor or Vector2.zero
    label.BackgroundColor3 = Color3.fromRGB(20, 24, 25)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.Parent = gui
    return label
end

local waveLabel = makeLabel("Wave", "WAVE 0", UDim2.fromOffset(150, 42), UDim2.new(0.5, -75, 0, 12))
local aliveLabel = makeLabel("Alive", "ZOMBIES: 0", UDim2.fromOffset(160, 34), UDim2.new(0.5, -80, 0, 58))
local ammoLabel = makeLabel("Ammo", "30 / 120", UDim2.fromOffset(150, 42), UDim2.new(1, -165, 1, -60))

local function makeButton(name, text, size, position, anchor)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = size
    button.Position = position
    button.AnchorPoint = anchor or Vector2.zero
    button.BackgroundColor3 = Color3.fromRGB(45, 65, 58)
    button.BackgroundTransparency = 0.12
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = button
    return button
end

local fireButton = makeButton("Fire", "BẮN", UDim2.fromOffset(88, 88), UDim2.new(1, -24, 1, -155), Vector2.new(1, 1))
local reloadButton = makeButton("Reload", "NẠP", UDim2.fromOffset(72, 54), UDim2.new(1, -34, 1, -72), Vector2.new(1, 1))

local function shoot()
    local camera = workspace.CurrentCamera
    if not camera then return end
    FireRemote:FireServer(camera.CFrame.LookVector)
end

fireButton.Activated:Connect(shoot)
reloadButton.Activated:Connect(function()
    ReloadRemote:FireServer()
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        shoot()
    elseif input.KeyCode == Enum.KeyCode.R then
        ReloadRemote:FireServer()
    end
end)

StateRemote.OnClientEvent:Connect(function(state)
    if state.wave then waveLabel.Text = "WAVE " .. tostring(state.wave) end
    if state.alive ~= nil then aliveLabel.Text = "ZOMBIES: " .. tostring(state.alive) end
    if state.ammo ~= nil then ammoLabel.Text = tostring(state.ammo) .. " / " .. tostring(state.reserve or 0) end
    if state.empty then ammoLabel.Text = "HẾT ĐẠN - NẠP" end
    if state.reloading then ammoLabel.Text = "ĐANG NẠP..." end
end)

local function updateHealth()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.HealthChanged:Connect(function(health)
            -- Kept intentionally lightweight; Roblox default health display remains available.
        end)
    end
end
player.CharacterAdded:Connect(updateHealth)
if player.Character then updateHealth() end
