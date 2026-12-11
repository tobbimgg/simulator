-- LobbyMenu.client.lua
-- Vintage military headquarters menu for Zombie Survival.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ZombieRemotes")
local LobbyRemote = remotes:WaitForChild("Lobby")
local ShopRemote = remotes:WaitForChild("Shop")
local ClassRemote = remotes:WaitForChild("Class")
local StateRemote = remotes:WaitForChild("State")
local WeaponConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("WeaponConfig"))
local GameConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))

local COLORS = {
    background = Color3.fromRGB(19, 23, 20),
    panel = Color3.fromRGB(34, 39, 32),
    panelLight = Color3.fromRGB(48, 54, 43),
    parchment = Color3.fromRGB(218, 205, 170),
    muted = Color3.fromRGB(158, 153, 128),
    gold = Color3.fromRGB(183, 151, 91),
    red = Color3.fromRGB(133, 55, 45),
    green = Color3.fromRGB(83, 103, 73),
    line = Color3.fromRGB(103, 99, 76),
}
local FONT = Enum.Font.Garamond
local gui = Instance.new("ScreenGui")
gui.Name = "ZombieSurvivalMainMenu"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Parent = gui
local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        local size = camera.ViewportSize
        scale.Scale = math.clamp(math.min(size.X / 760, size.Y / 570), 0.40, 1)
    end
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 4)
    c.Parent = object
end
local function stroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.line
    s.Thickness = thickness or 1
    s.Parent = object
end
local function label(parent, text, size, position, fontSize, color, align)
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Text = text
    item.Size = size
    item.Position = position
    item.Font = FONT
    item.TextSize = fontSize or 22
    item.TextColor3 = color or COLORS.parchment
    item.TextXAlignment = align or Enum.TextXAlignment.Left
    item.TextYAlignment = Enum.TextYAlignment.Center
    item.TextWrapped = true
    item.Parent = parent
    return item
end
local function button(parent, text, size, position, fill)
    local b = Instance.new("TextButton")
    b.AutoButtonColor = true
    b.Text = text
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = fill or COLORS.panelLight
    b.TextColor3 = COLORS.parchment
    b.Font = FONT
    b.TextSize = 21
    b.TextWrapped = true
    b.Parent = parent
    corner(b, 4)
    stroke(b, COLORS.line, 1)
    return b
end
local root = Instance.new("Frame")
root.Name = "MainMenuRoot"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.background
root.BackgroundTransparency = 0.06
root.Active = true
root.Parent = gui

-- 2D Roblox-style illustrated quarantine base backdrop (built from flat GUI shapes).
local scene = Instance.new("Frame")
scene.Name = "Illustrated2DBackground"
scene.Size = UDim2.fromScale(1, 1)
scene.BackgroundColor3 = Color3.fromRGB(83, 66, 62)
scene.BorderSizePixel = 0
scene.ZIndex = 1
scene.Parent = root
local skyGradient = Instance.new("UIGradient")
skyGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(42, 49, 48)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(137, 75, 62)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 35, 32)),
})
skyGradient.Rotation = 90
skyGradient.Parent = scene
local function artRect(name, x, y, w, h, color, z, parent)
    local r = Instance.new("Frame")
    r.Name = name
    r.Position = UDim2.fromScale(x, y)
    r.Size = UDim2.fromScale(w, h)
    r.BackgroundColor3 = color
    r.BorderSizePixel = 0
    r.ZIndex = z or 1
    r.Parent = parent or scene
    return r
end
local function artCircle(name, x, y, w, h, color, z)
    local r = artRect(name, x, y, w, h, color, z)
    local round = Instance.new("UICorner")
    round.CornerRadius = UDim.new(1, 0)
    round.Parent = r
    return r
end
-- Sunset and distant ruined skyline.
artCircle("BloodMoon", 0.70, 0.13, 0.16, 0.27, Color3.fromRGB(222, 133, 94), 1)
local skyline = {
    {0.48,0.28,0.09,0.38},{0.57,0.36,0.08,0.30},{0.66,0.25,0.10,0.42},
    {0.77,0.33,0.08,0.34},{0.86,0.24,0.11,0.43},{0.96,0.39,0.07,0.28},
}
for i, b in ipairs(skyline) do
    local building = artRect("RuinedBuilding"..i,b[1],b[2],b[3],b[4],Color3.fromRGB(49+i%2*7,48,48),1)
    for row = 1, 4 do
        for col = 1, 3 do
            if (row+col+i)%3 ~= 0 then
                artRect("DarkWindow",b[1]+0.012+(col-1)*0.024,b[2]+0.035+(row-1)*0.065,0.012,0.027,Color3.fromRGB(25,29,29),2)
            end
        end
    end
end
-- Military watchtower, fence and sandbag line.
artRect("TowerLegL",0.42,0.30,0.012,0.43,Color3.fromRGB(27,31,29),2)
artRect("TowerLegR",0.53,0.30,0.012,0.43,Color3.fromRGB(27,31,29),2)
artRect("TowerDeck",0.405,0.29,0.15,0.025,Color3.fromRGB(35,39,34),3)
artRect("TowerCabin",0.43,0.19,0.10,0.10,Color3.fromRGB(48,54,45),3)
artRect("TowerRoof",0.415,0.175,0.13,0.018,Color3.fromRGB(24,29,26),3)
artRect("Ground",0,0.78,1,0.22,Color3.fromRGB(39,39,33),2)
artRect("FenceRail",0.30,0.64,0.70,0.012,Color3.fromRGB(26,30,27),3)
for i=0,24 do artRect("FencePost",0.30+i*0.029,0.61,0.004,0.18,Color3.fromRGB(29,33,29),3) end
for i=0,10 do artRect("Sandbag"..i,0.35+i*0.055,0.76,0.06,0.045,Color3.fromRGB(92,91,68),4) end
-- Blocky Roblox-style survivor silhouette, intentionally flat 2D.
artRect("SoldierBoots",0.57,0.82,0.045,0.12,Color3.fromRGB(24,27,26),5)
artRect("SoldierBoots2",0.64,0.82,0.045,0.12,Color3.fromRGB(24,27,26),5)
artRect("SoldierLegs",0.575,0.68,0.10,0.17,Color3.fromRGB(43,48,39),5)
artRect("SoldierTorso",0.55,0.48,0.15,0.22,Color3.fromRGB(69,79,54),5)
artRect("SoldierArmL",0.52,0.51,0.045,0.17,Color3.fromRGB(69,79,54),5)
artRect("SoldierArmR",0.69,0.51,0.045,0.16,Color3.fromRGB(69,79,54),5)
artRect("SoldierFace",0.585,0.37,0.08,0.12,Color3.fromRGB(205,158,111),6)
artRect("SoldierHelmet",0.575,0.345,0.10,0.045,Color3.fromRGB(39,48,37),7)
artRect("SoldierHelmetBrim",0.565,0.38,0.12,0.018,Color3.fromRGB(29,36,29),7)
artRect("RifleStock",0.60,0.58,0.18,0.018,Color3.fromRGB(26,28,27),8)
artRect("RifleBarrel",0.73,0.56,0.11,0.012,Color3.fromRGB(20,23,23),8)
-- Small infected silhouettes approaching through the city.
for i=1,4 do
    local x=0.80+(i-1)*0.047
    artRect("Infected"..i,x,0.69-(i%2)*0.018,0.022,0.055,Color3.fromRGB(48,42,39),4)
    artRect("InfectedHead"..i,x+0.002,0.66-(i%2)*0.018,0.018,0.025,Color3.fromRGB(89,79,66),4)
end
local vignette = artRect("BottomShade",0,0.88,1,0.12,Color3.fromRGB(17,20,18),9)
vignette.BackgroundTransparency = 0.22


local header = Instance.new("Frame")
header.Size = UDim2.new(1, -36, 0, 72)
header.Position = UDim2.fromOffset(18, 14)
header.BackgroundColor3 = COLORS.panel
header.BackgroundTransparency = 0.08
header.Parent = root
corner(header, 4)
stroke(header, COLORS.gold, 1)
label(header, "ZOMBIE SURVIVAL", UDim2.new(0.64, -20, 0, 36), UDim2.fromOffset(18, 3), 34, COLORS.parchment)
label(header, "FIELD OPERATIONS  •  EST. 1998", UDim2.new(0.64, -20, 0, 22), UDim2.fromOffset(20, 39), 14, COLORS.muted)
local playerName = label(header, string.upper(player.DisplayName), UDim2.new(0.32, -20, 0, 28), UDim2.new(0.68, 0, 0, 10), 18, COLORS.gold, Enum.TextXAlignment.Right)
local playerStats = label(header, "SURVIVOR   •   0 COINS", UDim2.new(0.32, -20, 0, 22), UDim2.new(0.68, 0, 0, 38), 14, COLORS.parchment, Enum.TextXAlignment.Right)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 178, 1, -108)
sidebar.Position = UDim2.fromOffset(18, 96)
sidebar.BackgroundColor3 = COLORS.panel
sidebar.BackgroundTransparency = 0.12
sidebar.Parent = root
corner(sidebar, 4)
stroke(sidebar, COLORS.line, 1)
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -214, 1, -108)
content.Position = UDim2.fromOffset(196, 96)
content.BackgroundColor3 = COLORS.panel
content.BackgroundTransparency = 0.16
content.Parent = root
corner(content, 4)
stroke(content, COLORS.line, 1)

local pages = {}
local navButtons = {}
local activePage = "HOME"
local returnButton
local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = content
    pages[name] = page
    return page
end
local function showPage(name)
    activePage = name
    for key, page in pairs(pages) do page.Visible = key == name end
    for key, b in pairs(navButtons) do
        b.BackgroundColor3 = key == name and COLORS.red or COLORS.panelLight
        b.TextColor3 = key == name and Color3.fromRGB(255, 235, 205) or COLORS.parchment
    end
    if name == "ARMORY" then ShopRemote:FireServer("Get") end
end
local navItems = {
    {"HOME", "HEADQUARTERS"},
    {"ARMORY", "KHO VŨ KHÍ"},
    {"CLASSES", "LỚP NHÂN VẬT"},
    {"UPGRADES", "NÂNG CẤP"},
    {"MISSIONS", "NHIỆM VỤ"},
    {"SETTINGS", "CÀI ĐẶT"},
}
for index, item in ipairs(navItems) do
    local b = button(sidebar, item[2], UDim2.new(1, -16, 0, 42), UDim2.fromOffset(8, 12 + (index - 1) * 49), COLORS.panelLight)
    b.TextSize = 18
    b.Activated:Connect(function() showPage(item[1]) end)
    navButtons[item[1]] = b
end
label(sidebar, "HEADQUARTERS", UDim2.new(1, -16, 0, 24), UDim2.new(0, 8, 1, -38), 14, COLORS.gold, Enum.TextXAlignment.Center)

local home = makePage("HOME")
label(home, "SURVIVOR HEADQUARTERS", UDim2.new(1, -32, 0, 48), UDim2.fromOffset(18, 12), 31, COLORS.gold)
label(home, "The city has fallen. Hold the line, protect your team, and make every round count.", UDim2.new(1, -40, 0, 54), UDim2.fromOffset(20, 58), 20, COLORS.parchment)
local briefing = Instance.new("Frame")
briefing.Size = UDim2.new(1, -40, 0, 112)
briefing.Position = UDim2.fromOffset(20, 125)
briefing.BackgroundColor3 = COLORS.panelLight
briefing.BackgroundTransparency = 0.10
briefing.Parent = home
corner(briefing, 4)
stroke(briefing, COLORS.line, 1)
label(briefing, "FIELD BRIEFING  /  OPERATION LAST LIGHT", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 8), 19, COLORS.gold)
label(briefing, "Cooperate with up to six survivors. Search the ruins for supplies, secure weapons, and prepare for the next wave.", UDim2.new(1, -24, 0, 62), UDim2.fromOffset(12, 40), 18, COLORS.parchment)
local playButton = button(home, "▶   DEPLOY / CHƠI", UDim2.new(0.48, -22, 0, 58), UDim2.fromOffset(20, 255), COLORS.red)
playButton.TextSize = 25
local inventoryButton = button(home, "▣   OPEN ARMORY / KHO", UDim2.new(0.48, -22, 0, 58), UDim2.new(0.52, 2, 0, 255), COLORS.green)
inventoryButton.TextSize = 22
playButton.Activated:Connect(function()
    pages.PLAY.Visible = true
    for key, page in pairs(pages) do if key ~= "PLAY" then page.Visible = false end end
end)
inventoryButton.Activated:Connect(function() showPage("ARMORY") end)

local playPage = makePage("PLAY")
label(playPage, "SELECT OPERATION", UDim2.new(1, -32, 0, 48), UDim2.fromOffset(18, 12), 31, COLORS.gold)
label(playPage, "Choose how your squad will enter the quarantine zone.", UDim2.new(1, -32, 0, 32), UDim2.fromOffset(20, 58), 18, COLORS.muted)
local hordeButton = button(playPage, "HORDE MODE  /  SURVIVAL", UDim2.new(1, -40, 0, 58), UDim2.fromOffset(20, 112), COLORS.red)
hordeButton.TextSize = 24
label(playPage, "Endless waves • Up to 6 survivors • Solo support bots", UDim2.new(1, -44, 0, 30), UDim2.fromOffset(22, 174), 17, COLORS.parchment)
local campaignButton = button(playPage, "CAMPAIGN MODE  /  CLASSIFIED", UDim2.new(1, -40, 0, 52), UDim2.fromOffset(20, 224), COLORS.panelLight)
campaignButton.TextSize = 22
label(playPage, "Campaign chapters are planned for a future update.", UDim2.new(1, -44, 0, 28), UDim2.fromOffset(22, 279), 16, COLORS.muted)
local backFromPlay = button(playPage, "← BACK TO HEADQUARTERS", UDim2.new(0, 230, 0, 38), UDim2.fromOffset(20, 330), COLORS.green)
backFromPlay.Activated:Connect(function() showPage("HOME") end)
hordeButton.Activated:Connect(function()
    LobbyRemote:FireServer("Enter")
    root.Visible = false
    returnButton.Visible = true
    local ok, controls = pcall(function()
        return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
    end)
    if ok and controls then controls:Enable() end
end)
campaignButton.Activated:Connect(function()
    campaignButton.Text = "CLASSIFIED  /  COMING SOON"
end)

local armory = makePage("ARMORY")
label(armory, "WEAPON LOCKER", UDim2.new(1, -32, 0, 48), UDim2.fromOffset(18, 12), 31, COLORS.gold)
local armoryCoins = label(armory, "COINS: 0", UDim2.new(1, -40, 0, 28), UDim2.fromOffset(20, 58), 18, COLORS.parchment)
local weaponList = Instance.new("ScrollingFrame")
weaponList.Size = UDim2.new(1, -40, 1, -110)
weaponList.Position = UDim2.fromOffset(20, 94)
weaponList.BackgroundColor3 = COLORS.background
weaponList.BorderSizePixel = 0
weaponList.ScrollBarThickness = 5
weaponList.CanvasSize = UDim2.new()
weaponList.Parent = armory
corner(weaponList, 4)
local weaponLayout = Instance.new("UIListLayout")
weaponLayout.Padding = UDim.new(0, 6)
weaponLayout.Parent = weaponList
weaponLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    weaponList.CanvasSize = UDim2.new(0, 0, 0, weaponLayout.AbsoluteContentSize.Y + 8)
end)
local currentProfile = {unlocked = {"Rifle"}, equipped = "Rifle", coins = 0}
local function ownsWeapon(name)
    for _, owned in ipairs(currentProfile.unlocked or {}) do if owned == name then return true end end
    return false
end
local function renderArmory()
    for _, child in ipairs(weaponList:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    armoryCoins.Text = "COINS: " .. tostring(currentProfile.coins or 0)
    local names = {}
    for name in pairs(WeaponConfig) do table.insert(names, name) end
    table.sort(names, function(a,b)
        local ta,tb=WeaponConfig[a].Tier,WeaponConfig[b].Tier
        local order={Tier1=1,Tier2=2,Tier3=3,Heavy=4}
        if (order[ta] or 9) ~= (order[tb] or 9) then return (order[ta] or 9) < (order[tb] or 9) end
        return a < b
    end)
    for _, name in ipairs(names) do
        local data = WeaponConfig[name]
        local owned = ownsWeapon(name)
        local equipped = currentProfile.equipped == name
        local action = equipped and "EQUIPPED" or (owned and "EQUIP" or (data.Price > 0 and ("BUY  •  "..data.Price.." COINS") or "FIELD PICKUP"))
        local b = button(weaponList, string.upper(data.DisplayName or name).."   /   "..tostring(data.Tier).."     ["..action.."]", UDim2.new(1,-12,0,42), UDim2.new(), equipped and COLORS.green or COLORS.panelLight)
        b.TextSize = 17
        b.Activated:Connect(function()
            if equipped then return end
            if owned then ShopRemote:FireServer("Equip", name)
            elseif data.Price and data.Price > 0 then ShopRemote:FireServer("Buy", name)
            else b.Text = string.upper(data.DisplayName or name).."   /   FIND IN FIELD SUPPLIES" end
        end)
    end
end

local classes = makePage("CLASSES")
label(classes, "SURVIVOR ROSTER", UDim2.new(1,-32,0,48), UDim2.fromOffset(18,12), 31, COLORS.gold)
label(classes, "Select your specialist before deployment. Class selection locks after Wave 1.", UDim2.new(1,-40,0,34), UDim2.fromOffset(20,58), 17, COLORS.muted)
local classList = Instance.new("ScrollingFrame")
classList.Size = UDim2.new(1,-40,1,-112)
classList.Position = UDim2.fromOffset(20,98)
classList.BackgroundColor3 = COLORS.background
classList.BorderSizePixel = 0
classList.ScrollBarThickness = 5
classList.Parent = classes
corner(classList,4)
local classLayout = Instance.new("UIListLayout")
classLayout.Padding = UDim.new(0,5)
classLayout.Parent = classList
classLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() classList.CanvasSize=UDim2.new(0,0,0,classLayout.AbsoluteContentSize.Y+8) end)
local classNames = {}
for name in pairs(GameConfig.Classes) do table.insert(classNames,name) end
table.sort(classNames)
for _, name in ipairs(classNames) do
    local data = GameConfig.Classes[name]
    local b = button(classList, string.upper(name).."   —   "..tostring(data.Skill or data.Description or "SPECIALIST"), UDim2.new(1,-12,0,40), UDim2.new(), COLORS.panelLight)
    b.TextSize = 17
    b.Activated:Connect(function() ClassRemote:FireServer("Select",name) end)
end

local upgrades = makePage("UPGRADES")
label(upgrades, "FIELD WORKSHOP", UDim2.new(1,-32,0,48), UDim2.fromOffset(18,12), 31, COLORS.gold)
label(upgrades, "Improve weapon damage and prepare your equipment before the next deployment.", UDim2.new(1,-40,0,54), UDim2.fromOffset(20,58), 18, COLORS.parchment)
local upgradeButton = button(upgrades, "UPGRADE WEAPON DAMAGE", UDim2.new(1,-40,0,54), UDim2.fromOffset(20,128), COLORS.green)
upgradeButton.Activated:Connect(function() ShopRemote:FireServer("UpgradeDamage") end)
local upgradeInfo = label(upgrades, "Damage upgrades increase weapon damage. Maximum level: 5.", UDim2.new(1,-40,0,46), UDim2.fromOffset(20,190), 17, COLORS.muted)
local missions = makePage("MISSIONS")
label(missions, "DUTY ROSTER", UDim2.new(1,-32,0,48), UDim2.fromOffset(18,12), 31, COLORS.gold)
local missionText = label(missions, "CURRENT ORDER\nEliminate infected targets.\n\nProgress: waiting for deployment.", UDim2.new(1,-44,0,160), UDim2.fromOffset(22,72), 22, COLORS.parchment)
local settings = makePage("SETTINGS")
label(settings, "GAME SETTINGS", UDim2.new(1,-32,0,48), UDim2.fromOffset(18,12), 31, COLORS.gold)
label(settings, "Choose a visual preset. Super Low is recommended for older phones. These settings affect your client only.", UDim2.new(1,-44,0,66), UDim2.fromOffset(22,66), 18, COLORS.parchment)
local settingTip = label(settings, "CURRENT PRESET: MEDIUM", UDim2.new(1,-44,0,30), UDim2.fromOffset(22,140), 18, COLORS.gold)
local function setLobbyGraphics(preset)
    local event = player:WaitForChild("PlayerGui"):WaitForChild("ZombieGraphicsControl", 8)
    if event then event:Fire("Quality", preset); settingTip.Text = "CURRENT PRESET: "..string.upper(preset)
    else settingTip.Text = "GRAPHICS CONTROL NOT READY - TRY AGAIN" end
end
local superLowButton = button(settings, "SUPER LOW", UDim2.new(0.46,-14,0,48), UDim2.fromOffset(22,184), COLORS.red)
local lowButton = button(settings, "LOW", UDim2.new(0.46,-14,0,48), UDim2.new(0.52,0,0,184), COLORS.green)
local mediumButton = button(settings, "MEDIUM", UDim2.new(0.46,-14,0,48), UDim2.fromOffset(22,242), COLORS.panelLight)
local highButton = button(settings, "HIGH", UDim2.new(0.46,-14,0,48), UDim2.new(0.52,0,0,242), COLORS.panelLight)
superLowButton.Activated:Connect(function() setLobbyGraphics("SuperLow") end)
lowButton.Activated:Connect(function() setLobbyGraphics("Low") end)
mediumButton.Activated:Connect(function() setLobbyGraphics("Medium") end)
highButton.Activated:Connect(function() setLobbyGraphics("High") end)

local footer = label(root, "QUARANTINE ZONE  •  SURVIVOR NETWORK  •  VERSION 14", UDim2.new(1,-36,0,22), UDim2.new(0,18,1,-28), 13, COLORS.muted, Enum.TextXAlignment.Center)
returnButton = button(gui, "HEADQUARTERS  /  MENU", UDim2.fromOffset(190,38), UDim2.new(1,-204,0,12), COLORS.panel)
returnButton.Visible = false
returnButton.TextSize = 16
returnButton.Activated:Connect(function()
    LobbyRemote:FireServer("Return")
    root.Visible = true
    returnButton.Visible = false
    showPage("HOME")
    local ok, controls = pcall(function()
        return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
    end)
    if ok and controls then controls:Disable() end
end)

ShopRemote.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" or data.profile ~= true then return end
    currentProfile = data
    playerStats.Text = "SURVIVOR   •   "..tostring(data.coins or 0).." COINS   •   "..tostring(data.kills or 0).." KILLS"
    armoryCoins.Text = "COINS: "..tostring(data.coins or 0)
    if activePage == "ARMORY" then renderArmory() end
    upgradeInfo.Text = "DAMAGE LEVEL "..tostring(data.damageLevel or 0).." / "..tostring(data.maxDamageLevel or 5).."   •   CLASS: "..string.upper(data.class or "ASSAULT")
end)
StateRemote.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" then return end
    if data.wave and data.wave > 0 then returnButton.Visible = false end
    if data.mission then
        local m=data.mission
        missionText.Text="CURRENT ORDER\nEliminate infected targets.\n\nProgress: "..tostring(m.progress).."/"..tostring(m.target)..(m.completed and "\n\nORDER COMPLETE  •  REWARD "..tostring(m.reward or 0).." COINS" or "")
    end
end)

local ok, controls = pcall(function()
    return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
end)
if ok and controls then controls:Disable() end
ShopRemote:FireServer("Get")
showPage("HOME")
