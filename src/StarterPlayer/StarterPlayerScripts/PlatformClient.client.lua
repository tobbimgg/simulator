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

-- Existing LobbyMenu and ZombieHUD UIScale controllers handle viewport resizing.\n\n-- Conservative local defaults: Mobile disables costly local lighting; PC starts at Medium.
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

-- PC-only weapon flashlight and local muzzle flash.
if profile.Flashlight or profile.MuzzleFlash then
    local flashlightEnabled = false
    local function getBarrel()
        local character = player.Character
        local weapon = character and character:FindFirstChild("EquippedWeaponVisual")
        return weapon and (weapon:FindFirstChild("Barrel") or weapon.PrimaryPart)
    end
    local function attachFlashlight()
        local barrel = getBarrel()
        if not barrel then return end
        local light = barrel:FindFirstChild("PCWeaponFlashlight")
        if not light then
            light = Instance.new("SpotLight")
            light.Name = "PCWeaponFlashlight"
            light.Angle = 62
            light.Range = 48
            light.Brightness = 2
            light.Color = Color3.fromRGB(225, 220, 190)
            light.Enabled = flashlightEnabled
            light.Parent = barrel
        end
    end
    player.CharacterAdded:Connect(function()
        task.wait(1)
        attachFlashlight()
    end)
    task.defer(attachFlashlight)
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.F and profile.Flashlight then
            flashlightEnabled = not flashlightEnabled
            attachFlashlight()
            local barrel = getBarrel()
            local light = barrel and barrel:FindFirstChild("PCWeaponFlashlight")
            if light then light.Enabled = flashlightEnabled end
        end
    end)
    local function muzzleFlash()
        if not profile.MuzzleFlash then return end
        local barrel = getBarrel()
        if not barrel then return end
        local light = Instance.new("PointLight")
        light.Name = "LocalMuzzleFlash"
        light.Color = Color3.fromRGB(255, 184, 92)
        light.Brightness = 4
        light.Range = 12
        light.Shadows = false
        light.Parent = barrel
        game:GetService("Debris"):AddItem(light, 0.055)
    end
    task.spawn(function()
        local hud = player:WaitForChild("PlayerGui"):WaitForChild("ZombieHUD", 10)
        local fireButton = hud and hud:FindFirstChild("Fire")
        if fireButton and fireButton:IsA("GuiButton") then fireButton.Activated:Connect(muzzleFlash) end
    end)
end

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
