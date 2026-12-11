-- ZombieClient.client.lua - third-person mobile HUD and weapon shop.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ZombieRemotes")
local FireRemote, ReloadRemote, StateRemote, ShopRemote, ClassRemote, DifficultyRemote = remotes:WaitForChild("Fire"), remotes:WaitForChild("Reload"), remotes:WaitForChild("State"), remotes:WaitForChild("Shop"), remotes:WaitForChild("Class"), remotes:WaitForChild("Difficulty")
player.CameraMode = Enum.CameraMode.Classic
player.CameraMinZoomDistance, player.CameraMaxZoomDistance = 8, 16

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "ZombieHUD", false, player:WaitForChild("PlayerGui")
local function rounded(obj, radius)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 12); c.Parent = obj
end
local function label(name, text, size, pos)
    local x = Instance.new("TextLabel"); x.Name=name; x.Text=text; x.Size=size; x.Position=pos
    x.BackgroundColor3=Color3.fromRGB(20,24,25); x.BackgroundTransparency=0.2
    x.TextColor3=Color3.new(1,1,1); x.TextScaled=true; x.Font=Enum.Font.GothamBold; x.Parent=gui; rounded(x); return x
end
local function button(parent, name, text, size, pos, color)
    local x=Instance.new("TextButton"); x.Name=name; x.Text=text; x.Size=size; x.Position=pos
    x.BackgroundColor3=color or Color3.fromRGB(45,65,58); x.TextColor3=Color3.new(1,1,1)
    x.TextScaled=true; x.Font=Enum.Font.GothamBold; x.Parent=parent; rounded(x); return x
end
local wave=label("Wave","WAVE 0",UDim2.fromOffset(140,38),UDim2.new(0.5,-70,0,10))
local alive=label("Alive","ZOMBIES: 0",UDim2.fromOffset(150,30),UDim2.new(0.5,-75,0,52))
local ammo=label("Ammo","30 / 120",UDim2.fromOffset(145,40),UDim2.new(1,-158,1,-58))
local coins=label("Coins","COINS: 0",UDim2.fromOffset(130,32),UDim2.new(0,12,0,12))
local kills=label("Kills","KILLS: 0",UDim2.fromOffset(110,30),UDim2.new(0,12,0,50))
local hint=label("Hint","",UDim2.fromOffset(220,30),UDim2.new(0.5,-110,0,88)); hint.BackgroundTransparency=1
local missionLabel=label("Mission","MISSION: KILL 10 ZOMBIES (0/10)",UDim2.fromOffset(260,32),UDim2.new(0.5,-130,0,122)); missionLabel.BackgroundTransparency=0.25
local fire=button(gui,"Fire","BẮN",UDim2.fromOffset(88,88),UDim2.new(1,-24,1,-155),Color3.fromRGB(170,55,45))
local reload=button(gui,"Reload","NẠP",UDim2.fromOffset(72,52),UDim2.new(1,-34,1,-72),Color3.fromRGB(45,90,140))
local shopToggle=button(gui,"ShopToggle","SHOP",UDim2.fromOffset(86,42),UDim2.new(0,12,1,-58),Color3.fromRGB(145,105,35))
local classToggle=button(gui,"ClassToggle","CLASS",UDim2.fromOffset(86,42),UDim2.new(0,108,1,-58),Color3.fromRGB(65,95,135))
local skillButton=button(gui,"ClassSkill","SKILL",UDim2.fromOffset(82,72),UDim2.new(1,-112,1,-155),Color3.fromRGB(105,75,150))
local difficultyToggle=button(gui,"DifficultyToggle","MODE",UDim2.fromOffset(82,42),UDim2.new(0,204,1,-58),Color3.fromRGB(115,75,45))
local difficultyPanel=Instance.new("Frame"); difficultyPanel.Name="DifficultyPanel"; difficultyPanel.Size=UDim2.fromOffset(250,205)
difficultyPanel.Position=UDim2.new(0.5,-125,0.5,-102); difficultyPanel.BackgroundColor3=Color3.fromRGB(25,30,34)
difficultyPanel.Visible=false; difficultyPanel.Parent=gui; rounded(difficultyPanel,16)
local difficultyTitle=Instance.new("TextLabel"); difficultyTitle.Size=UDim2.new(1,-16,0,34); difficultyTitle.Position=UDim2.fromOffset(8,6)
difficultyTitle.BackgroundTransparency=1; difficultyTitle.Text="VOTE DIFFICULTY (BEFORE WAVE 1)"
difficultyTitle.TextColor3=Color3.new(1,1,1); difficultyTitle.Font=Enum.Font.GothamBlack
difficultyTitle.TextScaled=true; difficultyTitle.Parent=difficultyPanel
local easyMode=button(difficultyPanel,"EasyMode","EASY - LESS ZOMBIES",UDim2.new(1,-20,0,38),UDim2.fromOffset(10,48),Color3.fromRGB(55,100,70))
local normalMode=button(difficultyPanel,"NormalMode","NORMAL",UDim2.new(1,-20,0,38),UDim2.fromOffset(10,94),Color3.fromRGB(65,85,115))
local hardMode=button(difficultyPanel,"HardMode","HARD - MORE REWARDS",UDim2.new(1,-20,0,38),UDim2.fromOffset(10,140),Color3.fromRGB(130,60,55))
local function voteDifficulty(name) DifficultyRemote:FireServer(name) end
difficultyToggle.Activated:Connect(function() difficultyPanel.Visible=not difficultyPanel.Visible end)
easyMode.Activated:Connect(function() voteDifficulty("Easy") end)
normalMode.Activated:Connect(function() voteDifficulty("Normal") end)
hardMode.Activated:Connect(function() voteDifficulty("Hard") end)


local shop=Instance.new("Frame"); shop.Name="WeaponShop"; shop.Size=UDim2.fromOffset(280,300)
shop.Position=UDim2.new(0.5,-140,0.5,-150); shop.BackgroundColor3=Color3.fromRGB(25,30,34); shop.Visible=false; shop.Parent=gui; rounded(shop,16)
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-20,0,38); title.Position=UDim2.fromOffset(10,8)
title.BackgroundTransparency=1; title.Text="WEAPON SHOP"; title.TextColor3=Color3.new(1,1,1); title.Font=Enum.Font.GothamBlack; title.TextScaled=true; title.Parent=shop
local shopCoins=Instance.new("TextLabel"); shopCoins.Size=UDim2.new(1,-20,0,24); shopCoins.Position=UDim2.fromOffset(10,45)
shopCoins.BackgroundTransparency=1; shopCoins.TextColor3=Color3.fromRGB(255,220,100); shopCoins.Text="Coins: 0"; shopCoins.Font=Enum.Font.GothamBold; shopCoins.TextScaled=true; shopCoins.Parent=shop
local function row(name,text,y) return button(shop,name,text,UDim2.new(1,-24,0,42),UDim2.fromOffset(12,y),Color3.fromRGB(55,75,67)) end
local rifleBtn=row("Rifle","RIFLE - EQUIPPED",76)
local shotgunBtn=row("Shotgun","SHOTGUN - 350 COINS",124)
local smgBtn=row("SMG","SMG - 500 COINS",172)
local upgradeBtn=row("Upgrade","UPGRADE DAMAGE - 100",220)
local closeBtn=button(shop,"Close","CLOSE",UDim2.new(1,-24,0,30),UDim2.fromOffset(12,266),Color3.fromRGB(95,55,55))
local classPanel=Instance.new("Frame"); classPanel.Name="ClassPanel"; classPanel.Size=UDim2.fromOffset(270,250)
classPanel.Position=UDim2.new(0.5,-135,0.5,-125); classPanel.BackgroundColor3=Color3.fromRGB(25,30,34)
classPanel.Visible=false; classPanel.Parent=gui; rounded(classPanel,16)
local classTitle=Instance.new("TextLabel"); classTitle.Size=UDim2.new(1,-16,0,34); classTitle.Position=UDim2.fromOffset(8,6)
classTitle.BackgroundTransparency=1; classTitle.Text="CHOOSE SURVIVOR CLASS"; classTitle.TextColor3=Color3.new(1,1,1)
classTitle.Font=Enum.Font.GothamBlack; classTitle.TextScaled=true; classTitle.Parent=classPanel
local function classButton(name,text,y) return button(classPanel,name,text,UDim2.new(1,-20,0,38),UDim2.fromOffset(10,y),Color3.fromRGB(55,75,90)) end
local assaultClass=classButton("AssaultClass","ASSAULT - DAMAGE +10%",46)
local medicClass=classButton("MedicClass","MEDIC - HEAL 45 HP",88)
local scoutClass=classButton("ScoutClass","SCOUT - FAST SPRINT",130)
local engineerClass=classButton("EngineerClass","ENGINEER - AMMO",172)
local classClose=button(classPanel,"ClassClose","CLOSE",UDim2.new(1,-20,0,30),UDim2.fromOffset(10,214),Color3.fromRGB(95,55,55))
local profile={unlocked={"Rifle"},equipped="Rifle",damageLevel=0,coins=0,class="Assault"}
local function owns(name) for _,v in ipairs(profile.unlocked or {}) do if v==name then return true end end return false end
local function refresh()
    shopCoins.Text="Coins: "..tostring(profile.coins or 0)
    rifleBtn.Text=profile.equipped=="Rifle" and "RIFLE - EQUIPPED" or "RIFLE - EQUIP"
    shotgunBtn.Text=owns("Shotgun") and (profile.equipped=="Shotgun" and "SHOTGUN - EQUIPPED" or "SHOTGUN - EQUIP") or "SHOTGUN - 350 COINS"
    smgBtn.Text=owns("SMG") and (profile.equipped=="SMG" and "SMG - EQUIPPED" or "SMG - EQUIP") or "SMG - 500 COINS"
    local lv=profile.damageLevel or 0; upgradeBtn.Text=lv >= (profile.maxDamageLevel or 5) and "DAMAGE - MAX" or ("DAMAGE LV."..lv.." - "..((lv+1)*100).." COINS")
end
local function request(action,item) ShopRemote:FireServer(action,item) end
local function chooseClass(name) ClassRemote:FireServer("Select",name) end
classToggle.Activated:Connect(function() classPanel.Visible=not classPanel.Visible end)
classClose.Activated:Connect(function() classPanel.Visible=false end)
assaultClass.Activated:Connect(function() chooseClass("Assault") end)
medicClass.Activated:Connect(function() chooseClass("Medic") end)
scoutClass.Activated:Connect(function() chooseClass("Scout") end)
engineerClass.Activated:Connect(function() chooseClass("Engineer") end)
skillButton.Activated:Connect(function() ClassRemote:FireServer("Skill") end)
shopToggle.Activated:Connect(function() shop.Visible=not shop.Visible; if shop.Visible then request("Get") end end)
closeBtn.Activated:Connect(function() shop.Visible=false end)
rifleBtn.Activated:Connect(function() request("Equip","Rifle") end)
shotgunBtn.Activated:Connect(function() request(owns("Shotgun") and "Equip" or "Buy","Shotgun") end)
smgBtn.Activated:Connect(function() request(owns("SMG") and "Equip" or "Buy","SMG") end)
upgradeBtn.Activated:Connect(function() request("UpgradeDamage") end)
local function shoot() local camera=workspace.CurrentCamera; if camera then FireRemote:FireServer(camera.CFrame.LookVector) end end
fire.Activated:Connect(shoot); reload.Activated:Connect(function() ReloadRemote:FireServer() end)
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then shoot()
    elseif input.KeyCode==Enum.KeyCode.R then ReloadRemote:FireServer()
    elseif input.KeyCode==Enum.KeyCode.B then shop.Visible=not shop.Visible; if shop.Visible then request("Get") end
    elseif input.KeyCode==Enum.KeyCode.G then ClassRemote:FireServer("Skill")
    elseif input.KeyCode==Enum.KeyCode.M then difficultyPanel.Visible=not difficultyPanel.Visible end
end)
StateRemote.OnClientEvent:Connect(function(data)
    if data.wave then wave.Text="WAVE "..tostring(data.wave) end
    if data.difficulty then difficultyToggle.Text=string.upper(data.difficulty) end
    if data.alive~=nil then alive.Text="ZOMBIES: "..tostring(data.alive) end
    if data.ammo~=nil then ammo.Text=tostring(data.ammo).." / "..tostring(data.reserve or 0) end
    if data.empty then ammo.Text="HẾT ĐẠN - NẠP" end
    if data.reloading then ammo.Text="ĐANG NẠP..." end
    if data.notice then hint.Text=data.notice; task.delay(3,function() if hint.Parent then hint.Text="" end end) end
    if data.mission then
        local m=data.mission
        missionLabel.Text=m.completed and ("MISSION COMPLETE! + "..tostring(m.reward or 0).." COINS") or ("MISSION: KILL ZOMBIES ("..tostring(m.progress).."/"..tostring(m.target)..")")
    end
end)
ShopRemote.OnClientEvent:Connect(function(data)
    if not data.profile then return end
    profile=data; coins.Text="COINS: "..tostring(data.coins or 0); kills.Text="KILLS: "..tostring(data.kills or 0); refresh()
    skillButton.Text=string.upper(tostring(data.class or "Assault")).." SKILL"
    if data.message and data.message~="" then hint.Text=data.message; task.delay(2,function() if hint.Parent then hint.Text="" end end) end
end)
request("Get")
