-- PlatformClient.client.lua
-- Client-only platform defaults and PC combat presentation.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local PlatformConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("PlatformConfig"))
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local platformName, profile = PlatformConfig.Get(isMobile and "Mobile" or "PC")
player:SetAttribute("DevicePlatform", platformName)
player:SetAttribute("PlatformGraphicsDefault", profile.Graphics)

-- Responsive scaling for the two primary screens without changing their layout.
local function updateScale(gui)
    if not gui or not gui:IsA("ScreenGui") then return end
    local scale = gui:FindFirstChild("PlatformResponsiveScale")
    if not scale then
        scale = Instance.new("UIScale")
        scale.Name = "PlatformResponsiveScale"
        scale.Parent = gui
    end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local view = camera.ViewportSize
    local base = platformName == "PC" and math.min(view.X / 1050, view.Y / 720) or math.min(view.X / 430, view.Y / 650)
    scale.Scale = math.clamp(base, platformName == "PC" and 0.78 or 0.72, 1.12)
end

local function updateAllGui()
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end
    for _, name in ipairs({"ZombieHUD", "ZombieSurvivalLobby"}) do
        updateScale(playerGui:FindFirstChild(name))
    end
end
task.defer(updateAllGui)
player:WaitForChild("PlayerGui").ChildAdded:Connect(function(child)
    if child:IsA("ScreenGui") then task.defer(function() updateScale(child) end) end
end)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(updateAllGui)
    local camera = workspace.CurrentCamera
    if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAllGui) end
end)
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAllGui)
end

-- Conservative local defaults: Mobile disables costly local lighting; PC starts at Medium.
Lighting.GlobalShadows = platformName == "PC"
if platformName == "PC" then
    pcall(function() Lighting.Technology = Enum.Technology.ShadowMap end)
end
local function applyExistingSettings()
    local pg = player:FindFirstChildOfClass("PlayerGui")
    local control = pg and pg:FindFirstChild("ZombieGraphicsControl")
    if control and control:IsA("BindableEvent") then
        control:Fire("Quality", profile.Graphics)
        control:Fire("BulletEffects", platformName == "PC")
        control:Fire("BloodEffects", profile.BloodDecals)
        control:Fire("Shadows", platformName == "PC")
    end
end
task.delay(2, applyExistingSettings)

-- PC-only dynamic crosshair. Mobile keeps the existing touch controls unobstructed.
if profile.DynamicCrosshair then
    local gui = Instance.new("ScreenGui")
    gui.Name = "PCCombatReticle"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 25
    gui.Parent = player:WaitForChild("PlayerGui")
    local reticle = Instance.new("Frame")
    reticle.Name = "Reticle"
    reticle.AnchorPoint = Vector2.new(0.5, 0.5)
    reticle.Position = UDim2.fromScale(0.5, 0.5)
    reticle.Size = UDim2.fromOffset(34, 34)
    reticle.BackgroundTransparency = 1
    reticle.Parent = gui
    local lines = {}
    for i = 1, 4 do
        local line = Instance.new("Frame")
        line.Name = "ReticleLine" .. i
        line.BorderSizePixel = 0
        line.BackgroundColor3 = Color3.fromRGB(225, 220, 195)
        line.Size = UDim2.fromOffset(i % 2 == 1 and 2 or 10, i % 2 == 1 and 10 or 2)
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Parent = reticle
        lines[i] = line
    end
    local spread = 8
    local targetSpread = 8
    local camera = workspace.CurrentCamera
    local function layout()
        lines[1].Position = UDim2.new(0.5, 0, 0.5, -spread)
        lines[2].Position = UDim2.new(0.5, spread, 0.5, 0)
        lines[3].Position = UDim2.new(0.5, 0, 0.5, spread)
        lines[4].Position = UDim2.new(0.5, -spread, 0.5, 0)
    end
    layout()
    local function recoil()
        targetSpread = math.min(20, targetSpread + 5)
        camera = workspace.CurrentCamera
        if camera then camera.CFrame = camera.CFrame * CFrame.Angles(math.rad(-0.45), math.rad(math.random(-12,12)/100), 0) end
    end
    local hud = player:WaitForChild("PlayerGui"):WaitForChild("ZombieHUD", 10)
    local fireButton = hud and hud:FindFirstChild("Fire")
    if fireButton and fireButton:IsA("GuiButton") then fireButton.Activated:Connect(recoil) end
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then recoil() end
    end)
    RunService.RenderStepped:Connect(function(dt)
        targetSpread = math.max(8, targetSpread - dt * 18)
        spread = spread + (targetSpread - spread) * math.min(1, dt * 16)
        layout()
    end)
end

print("Zombie Survival platform profile: " .. platformName .. " / default graphics: " .. profile.Graphics)
