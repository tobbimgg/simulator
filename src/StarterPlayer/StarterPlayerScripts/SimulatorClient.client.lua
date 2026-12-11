-- SimulatorClient.client.lua
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Builds a simple touch-friendly click UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local clickEvent = ReplicatedStorage:WaitForChild("SimulatorClick")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SimulatorHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(260, 150)
panel.Position = UDim2.new(0.5, -130, 1, -180)
panel.BackgroundColor3 = Color3.fromRGB(30, 35, 55)
panel.BackgroundTransparency = 0.08
panel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Name = "CoinsLabel"
coinsLabel.Size = UDim2.new(1, -20, 0, 42)
coinsLabel.Position = UDim2.fromOffset(10, 8)
coinsLabel.BackgroundTransparency = 1
coinsLabel.Font = Enum.Font.GothamBold
coinsLabel.TextColor3 = Color3.fromRGB(255, 230, 90)
coinsLabel.TextScaled = true
coinsLabel.Text = "Coins: 0"
coinsLabel.Parent = panel

local clickButton = Instance.new("TextButton")
clickButton.Name = "ClickButton"
clickButton.Size = UDim2.new(1, -24, 0, 82)
clickButton.Position = UDim2.fromOffset(12, 58)
clickButton.BackgroundColor3 = Color3.fromRGB(70, 160, 255)
clickButton.TextColor3 = Color3.new(1, 1, 1)
clickButton.Font = Enum.Font.GothamBlack
clickButton.TextScaled = true
clickButton.Text = "CLICK!"
clickButton.AutoButtonColor = true
clickButton.Parent = panel

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 14)
buttonCorner.Parent = clickButton

clickButton.Activated:Connect(function()
    clickEvent:FireServer()
end)

local function connectCoins()
    local leaderstats = player:WaitForChild("leaderstats")
    local coins = leaderstats:WaitForChild("Coins")

    local function update()
        coinsLabel.Text = "Coins: " .. tostring(coins.Value)
    end

    update()
    coins:GetPropertyChangedSignal("Value"):Connect(update)
end

task.spawn(connectCoins)
