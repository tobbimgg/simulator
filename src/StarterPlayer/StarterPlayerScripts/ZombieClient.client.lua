-- ZombieClient.client.lua - third-person mobile HUD and weapon shop.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ZombieRemotes")
local FireRemote, ReloadRemote, StateRemote, ShopRemote, ClassRemote, DifficultyRemote = remotes:WaitForChild("Fire"), remotes:WaitForChild("Reload"), remotes:WaitForChild("State"), remotes:WaitForChild("Shop"), remotes:WaitForChild("Class"), remotes:WaitForChild("Difficulty")
local BotRemote, EffectsRemote = remotes:WaitForChild("Bots"), remotes:WaitForChild("Effects")
local DroneRemote = remotes:WaitForChild("Drone")
local SettingsRemote = remotes:WaitForChild("Settings")
player.CameraMode = Enum.CameraMode.Classic
player.CameraMinZoomDistance, player.CameraMaxZoomDistance = 8, 16

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "ZombieHUD", false, player:WaitForChild("PlayerGui")
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local hudScale=Instance.new("UIScale")
hudScale.Name="ResponsiveHudScale"
hudScale.Parent=gui
local function updateHudScale()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local viewport=camera.ViewportSize
    hudScale.Scale=math.clamp(math.min(viewport.X/400,viewport.Y/520),0.75,1)
end
updateHudScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateHudScale)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.defer(updateHudScale)
    if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateHudScale) end
end)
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
local droneToggle=button(gui,"DroneControl","DRONE",UDim2.fromOffset(82,42),UDim2.new(0,12,1,-108),Color3.fromRGB(45,135,105))
local dronePanel=Instance.new("Frame"); dronePanel.Name="DronePanel"; dronePanel.Size=UDim2.fromOffset(320,390); dronePanel.Position=UDim2.new(0.5,-160,0.5,-195); dronePanel.BackgroundColor3=Color3.fromRGB(22,30,31); dronePanel.Visible=false; dronePanel.Parent=gui; rounded(dronePanel,14)
local droneTitle=Instance.new("TextLabel"); droneTitle.Size=UDim2.new(1,-20,0,30); droneTitle.Position=UDim2.fromOffset(10,4); droneTitle.BackgroundTransparency=1; droneTitle.Text="HORDE SUPPLY STATION"; droneTitle.TextColor3=Color3.new(1,1,1); droneTitle.Font=Enum.Font.GothamBlack; droneTitle.TextScaled=true; droneTitle.Parent=dronePanel
local droneInfo=Instance.new("TextLabel"); droneInfo.Size=UDim2.new(1,-20,0,26); droneInfo.Position=UDim2.fromOffset(10,36); droneInfo.BackgroundTransparency=1; droneInfo.TextColor3=Color3.new(1,1,1); droneInfo.Text="Charges: 2 | Ammo: 20"; droneInfo.Font=Enum.Font.GothamBold; droneInfo.TextScaled=true; droneInfo.Parent=dronePanel
local droneDeploy=button(dronePanel,"DroneDeploy","DEPLOY DEFENSE DRONE",UDim2.new(1,-20,0,34),UDim2.fromOffset(10,66),Color3.fromRGB(45,135,105))
local dronePerk=button(dronePanel,"DronePerk","AUTO-RECHARGE (40 SUPPLIES)",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,104),Color3.fromRGB(95,85,145))
local droneBuy=button(dronePanel,"DroneBuy","BUY DRONE CHARGE (10)",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,140),Color3.fromRGB(65,105,85))
local supplyAmmo=button(dronePanel,"SupplyAmmo","RESTOCK AMMO (5 SUPPLIES)",UDim2.new(1,-20,0,30),UDim2.fromOffset(10,178),Color3.fromRGB(65,100,125))
local supplyHeal=button(dronePanel,"SupplyHeal","MEDICAL KIT +50 HP (10)",UDim2.new(1,-20,0,30),UDim2.fromOffset(10,214),Color3.fromRGB(105,75,75))
local droneTargetTitle=Instance.new("TextLabel"); droneTargetTitle.Size=UDim2.new(1,-20,0,22); droneTargetTitle.Position=UDim2.fromOffset(10,270); droneTargetTitle.BackgroundTransparency=1; droneTargetTitle.Text="ASSIGN TO TEAMMATE"; droneTargetTitle.TextColor3=Color3.new(1,1,1); droneTargetTitle.Font=Enum.Font.GothamBold; droneTargetTitle.TextScaled=true; droneTargetTitle.Parent=dronePanel
local droneTargetList=Instance.new("ScrollingFrame"); droneTargetList.Size=UDim2.new(1,-20,0,42); droneTargetList.Position=UDim2.fromOffset(10,292); droneTargetList.BackgroundTransparency=1; droneTargetList.BorderSizePixel=0; droneTargetList.ScrollBarThickness=4; droneTargetList.Visible=false; droneTargetTitle.Visible=false; droneTargetList.Parent=dronePanel
local droneTargetLayout=Instance.new("UIListLayout"); droneTargetLayout.FillDirection=Enum.FillDirection.Horizontal; droneTargetLayout.Padding=UDim.new(0,5); droneTargetLayout.Parent=droneTargetList
local droneClose=button(dronePanel,"DroneClose","CLOSE",UDim2.new(1,-20,0,26),UDim2.fromOffset(10,344),Color3.fromRGB(95,55,55))
local function refreshDroneTargets()
    for _,child in ipairs(droneTargetList:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    for _,target in ipairs(Players:GetPlayers()) do
        local b=button(droneTargetList,"Target"..target.UserId,target==player and "ME" or string.sub(target.DisplayName,1,12),UDim2.fromOffset(90,36),UDim2.new(),Color3.fromRGB(55,90,105))
        b.Activated:Connect(function() DroneRemote:FireServer("Target",target.UserId) end)
    end
    task.defer(function() droneTargetList.CanvasSize=UDim2.fromOffset(droneTargetLayout.AbsoluteContentSize.X+8,0) end)
end
droneToggle.Activated:Connect(function() dronePanel.Visible=not dronePanel.Visible; if dronePanel.Visible then refreshDroneTargets() end end)
droneDeploy.Activated:Connect(function() DroneRemote:FireServer("Activate") end)
dronePerk.Activated:Connect(function() DroneRemote:FireServer("BuyPerk") end)
droneBuy.Activated:Connect(function() DroneRemote:FireServer("BuyCharge") end)
supplyAmmo.Activated:Connect(function() DroneRemote:FireServer("BuyAmmo") end)
supplyHeal.Activated:Connect(function() DroneRemote:FireServer("BuyHeal") end)
droneClose.Activated:Connect(function() dronePanel.Visible=false end)
local difficultyToggle=button(gui,"DifficultyToggle","MODE",UDim2.fromOffset(82,42),UDim2.new(0,204,1,-58),Color3.fromRGB(115,75,45))
local botToggle=button(gui,"BotToggle","BOTS",UDim2.fromOffset(82,42),UDim2.new(0,300,1,-58),Color3.fromRGB(75,105,75))
local botPanel=Instance.new("Frame"); botPanel.Name="BotTeamPanel"; botPanel.Size=UDim2.fromOffset(260,220)
botPanel.Position=UDim2.new(0.5,-130,0.5,-110); botPanel.BackgroundColor3=Color3.fromRGB(22,27,31)
botPanel.Visible=false; botPanel.Parent=gui; rounded(botPanel,16)
local botTitle=Instance.new("TextLabel"); botTitle.Size=UDim2.new(1,-16,0,38); botTitle.Position=UDim2.fromOffset(8,8)
botTitle.BackgroundTransparency=1; botTitle.Text="SOLO SUPPORT TEAM (MAX 6 TOTAL)"; botTitle.TextColor3=Color3.new(1,1,1)
botTitle.Font=Enum.Font.GothamBlack; botTitle.TextScaled=true; botTitle.Parent=botPanel
local botStatus=Instance.new("TextLabel"); botStatus.Size=UDim2.new(1,-16,0,28); botStatus.Position=UDim2.fromOffset(8,48)
botStatus.BackgroundTransparency=1; botStatus.Text="Choose 0-5 bots"; botStatus.TextColor3=Color3.new(1,1,1)
botStatus.Font=Enum.Font.GothamBold; botStatus.TextScaled=true; botStatus.Parent=botPanel
local botButtons={}
for n=0,5 do
    local col=n%3; local row=math.floor(n/3)
    local b=button(botPanel,"Bots"..n,tostring(n).." BOT"..(n==1 and "" or "S"),UDim2.new(0,74,0,42),UDim2.fromOffset(10+col*82,88+row*50),Color3.fromRGB(55,85,75))
    b.Activated:Connect(function() BotRemote:FireServer(n) end)
    botButtons[n]=b
end
local botClose=button(botPanel,"BotClose","CLOSE",UDim2.new(1,-20,0,30),UDim2.fromOffset(10,188),Color3.fromRGB(95,55,55))
botToggle.Activated:Connect(function() botPanel.Visible=not botPanel.Visible end)
botClose.Activated:Connect(function() botPanel.Visible=false end)
local function updateBotAvailability()
    local solo = #Players:GetPlayers() == 1
    botToggle.Visible = solo
    if not solo then botPanel.Visible = false end
end
Players.PlayerAdded:Connect(function() task.defer(updateBotAvailability) end)
Players.PlayerRemoving:Connect(function() task.defer(updateBotAvailability) end)
updateBotAvailability()

local settingsToggle=button(gui,"SettingsToggle","SETTINGS",UDim2.fromOffset(96,42),UDim2.new(1,-108,0,12),Color3.fromRGB(75,85,95))
local settingsPanel=Instance.new("Frame"); settingsPanel.Name="PerformanceSettings"; settingsPanel.Size=UDim2.fromOffset(320,340)
settingsPanel.Position=UDim2.new(0.5,-160,0.5,-170); settingsPanel.BackgroundColor3=Color3.fromRGB(22,27,31)
settingsPanel.Visible=false; settingsPanel.Parent=gui; rounded(settingsPanel,16)
local settingsTitle=Instance.new("TextLabel"); settingsTitle.Size=UDim2.new(1,-20,0,34); settingsTitle.Position=UDim2.fromOffset(10,8)
settingsTitle.BackgroundTransparency=1; settingsTitle.Text="GRAPHICS & PERFORMANCE"; settingsTitle.TextColor3=Color3.new(1,1,1)
settingsTitle.Font=Enum.Font.GothamBlack; settingsTitle.TextScaled=true; settingsTitle.Parent=settingsPanel
local qualityLabel=Instance.new("TextLabel"); qualityLabel.Size=UDim2.new(1,-20,0,24); qualityLabel.Position=UDim2.fromOffset(10,45)
qualityLabel.BackgroundTransparency=1; qualityLabel.Text="QUALITY: MEDIUM (DEFAULT)"; qualityLabel.TextColor3=Color3.new(1,1,1)
qualityLabel.Font=Enum.Font.GothamBold; qualityLabel.TextScaled=true; qualityLabel.Parent=settingsPanel
local superLowQuality=button(settingsPanel,"SuperLowQuality","SUPER LOW",UDim2.new(0.31,0,0,36),UDim2.fromOffset(8,74),Color3.fromRGB(125,65,45))
local lowQuality=button(settingsPanel,"LowQuality","LOW",UDim2.new(0.20,0,0,36),UDim2.fromOffset(108,74),Color3.fromRGB(65,90,65))
local mediumQuality=button(settingsPanel,"MediumQuality","MEDIUM",UDim2.new(0.23,0,0,36),UDim2.fromOffset(174,74),Color3.fromRGB(65,85,115))
local highQuality=button(settingsPanel,"HighQuality","HIGH",UDim2.new(0.20,0,0,36),UDim2.fromOffset(249,74),Color3.fromRGB(120,85,55))
local bulletToggle=button(settingsPanel,"BulletEffects","BULLET FX: OFF",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,118),Color3.fromRGB(55,70,80))
local bloodToggle=button(settingsPanel,"BloodEffects","BLOOD FX: OFF",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,156),Color3.fromRGB(80,55,55))
local shadowToggle=button(settingsPanel,"Shadows","SHADOWS: OFF",UDim2.new(1,-20,0,32),UDim2.fromOffset(10,194),Color3.fromRGB(65,70,80))
local closeSettings=button(settingsPanel,"CloseSettings","CLOSE",UDim2.new(1,-20,0,30),UDim2.fromOffset(10,300),Color3.fromRGB(95,55,55))
local graphics={quality="Medium",bullet=false,blood=false,shadows=false}
local bandageLabel=label("Bandages","BANDAGES: 6",UDim2.fromOffset(130,30),UDim2.fromOffset(12,86))

local graphicsControl = player:WaitForChild("PlayerGui"):FindFirstChild("ZombieGraphicsControl")
if not graphicsControl then
    graphicsControl = Instance.new("BindableEvent")
    graphicsControl.Name = "ZombieGraphicsControl"
    graphicsControl.Parent = player:WaitForChild("PlayerGui")
end

local function originalEnabled(object)
    local saved = object:GetAttribute("ZS_OriginalEnabled")
    if saved == nil then
        saved = object.Enabled
        object:SetAttribute("ZS_OriginalEnabled", saved)
    end
    return saved
end

local function applyVisualObject(object)
    local low=graphics.quality=="Low"
    local high=graphics.quality=="High"
    local superLow=graphics.quality=="SuperLow"
    if object:IsA("Decal") or object:IsA("Texture") then
        local savedTransparency=object:GetAttribute("ZS_OriginalTransparency")
        if savedTransparency==nil then
            savedTransparency=object.Transparency
            object:SetAttribute("ZS_OriginalTransparency",savedTransparency)
        end
        object.Transparency=superLow and 1 or savedTransparency
    elseif object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam")
        or object:IsA("Smoke") or object:IsA("Fire") or object:IsA("Sparkles") then
        local enabled = originalEnabled(object)
        local isBlood = object.Name:lower():find("blood") ~= nil
        object.Enabled = enabled and not low and not superLow
            and (isBlood and graphics.blood or (not isBlood and graphics.bullet))
        if object:IsA("ParticleEmitter") then
            local baseRate = object:GetAttribute("ZS_OriginalRate")
            if baseRate == nil then
                baseRate = object.Rate
                object:SetAttribute("ZS_OriginalRate", baseRate)
            end
            local rateScale = high and 1 or (graphics.quality=="Medium" and 0.55 or 0)
            object.Rate = baseRate * rateScale
        end
    elseif object:IsA("PointLight") or object:IsA("SpotLight") or object:IsA("SurfaceLight") then
        object.Enabled = originalEnabled(object) and high
    elseif object:IsA("BloomEffect") or object:IsA("BlurEffect")
        or object:IsA("ColorCorrectionEffect") or object:IsA("DepthOfFieldEffect")
        or object:IsA("SunRaysEffect") then
        object.Enabled = originalEnabled(object) and high
    elseif object:IsA("BasePart") then
        local saved = object:GetAttribute("ZS_OriginalCastShadow")
        if saved == nil then
            saved = object.CastShadow
            object:SetAttribute("ZS_OriginalCastShadow", saved)
        end
        object.CastShadow = saved and graphics.shadows and not low and not superLow

        local originalMaterial=object:GetAttribute("ZS_OriginalMaterial")
        if originalMaterial==nil then
            originalMaterial=object.Material.Name
            object:SetAttribute("ZS_OriginalMaterial",originalMaterial)
        end
        if superLow then
            object.Material=Enum.Material.SmoothPlastic
        else
            local restoreMaterial=Enum.Material[originalMaterial]
            if restoreMaterial then object.Material=restoreMaterial end
        end
    end
end

local function applyGraphics()
    local low=graphics.quality=="Low"
    local superLow=graphics.quality=="SuperLow"
    local lighting=game:GetService("Lighting")
    lighting.GlobalShadows=graphics.shadows and not low and not superLow
    for _,object in ipairs(workspace:GetDescendants()) do applyVisualObject(object) end
    for _,object in ipairs(lighting:GetDescendants()) do applyVisualObject(object) end
    qualityLabel.Text="QUALITY: "..(superLow and "SUPER LOW" or string.upper(graphics.quality))
        .. (graphics.quality=="Medium" and " (DEFAULT)" or "")
    bulletToggle.Text="BULLET FX: "..(graphics.bullet and "ON" or "OFF")
    bloodToggle.Text="BLOOD FX: "..(graphics.blood and "ON" or "OFF")
    shadowToggle.Text="SHADOWS: "..(graphics.shadows and "ON" or "OFF")
end

local graphicsSaveGeneration=0
local function queueGraphicsSave()
    graphicsSaveGeneration+=1
    local generation=graphicsSaveGeneration
    task.delay(0.75,function()
        if generation~=graphicsSaveGeneration then return end
        SettingsRemote:FireServer("SaveGraphicsSettings",{
            quality=graphics.quality,bullet=graphics.bullet,blood=graphics.blood,shadows=graphics.shadows
        })
    end)
end

local function setQuality(name,skipSave)
    graphics.quality=name
    if name=="High" then
        graphics.bullet=true; graphics.blood=true; graphics.shadows=true
    elseif name=="Medium" then
        graphics.bullet=true; graphics.blood=false; graphics.shadows=false
    elseif name=="Low" or name=="SuperLow" then
        graphics.bullet=false; graphics.blood=false; graphics.shadows=false
    else
        graphics.quality="Medium"
        graphics.bullet=true; graphics.blood=false; graphics.shadows=false
    end
    applyGraphics()
    if not skipSave then queueGraphicsSave() end
end

local function applySavedGraphics(settings)
    if type(settings)~="table" then return end
    local quality=settings.quality
    if quality~="SuperLow" and quality~="Low" and quality~="Medium" and quality~="High" then return end
    setQuality(quality,true)
    if type(settings.bullet)=="boolean" then graphics.bullet=settings.bullet end
    if type(settings.blood)=="boolean" then graphics.blood=settings.blood end
    if type(settings.shadows)=="boolean" then graphics.shadows=settings.shadows end
    applyGraphics()
end

SettingsRemote.OnClientEvent:Connect(function(data)
    if type(data)=="table" then
        player:SetAttribute("GraphicsSettingsLoaded",true)
        if type(data.graphicsSettings)=="table" then
            applySavedGraphics(data.graphicsSettings)
        end
    end
end)

graphicsControl.Event:Connect(function(action, value)
    if action == "Quality" and (value == "SuperLow" or value == "Low" or value == "Medium" or value == "High") then
        setQuality(value)
    elseif action == "BulletEffects" then
        graphics.bullet = value == true; applyGraphics(); queueGraphicsSave()
    elseif action == "BloodEffects" then
        graphics.blood = value == true; applyGraphics(); queueGraphicsSave()
    elseif action == "Shadows" then
        graphics.shadows = value == true; applyGraphics(); queueGraphicsSave()
    end
end)

settingsToggle.Activated:Connect(function() settingsPanel.Visible=not settingsPanel.Visible end)
closeSettings.Activated:Connect(function() settingsPanel.Visible=false end)
superLowQuality.Activated:Connect(function() setQuality("SuperLow") end)
lowQuality.Activated:Connect(function() setQuality("Low") end)
mediumQuality.Activated:Connect(function() setQuality("Medium") end)
highQuality.Activated:Connect(function() setQuality("High") end)
bulletToggle.Activated:Connect(function() graphics.bullet=not graphics.bullet; applyGraphics(); queueGraphicsSave() end)
bloodToggle.Activated:Connect(function() graphics.blood=not graphics.blood; applyGraphics(); queueGraphicsSave() end)
shadowToggle.Activated:Connect(function() graphics.shadows=not graphics.shadows; applyGraphics(); queueGraphicsSave() end)
workspace.DescendantAdded:Connect(function(object) applyVisualObject(object) end)
game:GetService("Lighting").DescendantAdded:Connect(function(object) applyVisualObject(object) end)
local mobileProfile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
setQuality(mobileProfile and "Low" or "Medium",true)
SettingsRemote:FireServer("GetGraphics")

-- Client-only tracer pool: no more than 20 Parts are ever allocated for bullet streaks.
local tracerPool={}
local MAX_ACTIVE_TRACERS=20
local function acquireTracer()
    for _,entry in ipairs(tracerPool) do
        if not entry.busy then
            entry.busy=true
            entry.generation+=1
            return entry,entry.generation
        end
    end
    if #tracerPool>=MAX_ACTIVE_TRACERS then return nil end
    local beamPart=Instance.new("Part")
    beamPart.Name="LocalBulletTracer"
    beamPart.Anchored=true; beamPart.CanCollide=false; beamPart.CanQuery=false; beamPart.CanTouch=false
    beamPart.CastShadow=false; beamPart.Material=Enum.Material.Neon
    beamPart.Color=Color3.fromRGB(255,220,125); beamPart.Transparency=1
    beamPart.Parent=workspace
    local entry={part=beamPart,busy=true,generation=1}
    table.insert(tracerPool,entry)
    return entry,entry.generation
end

local function drawTracer(fromPosition,toPosition)
    if not graphics.bullet then return end
    local direction=toPosition-fromPosition
    local distance=direction.Magnitude
    if distance<0.01 then return end
    local entry,generation=acquireTracer()
    if not entry then return end
    local beamPart=entry.part
    beamPart.Size=Vector3.new(0.07,0.07,distance)
    beamPart.CFrame=CFrame.lookAt((fromPosition+toPosition)/2,toPosition)
    beamPart.Transparency=0
    task.delay(0.055,function()
        if entry.generation~=generation then return end
        if beamPart.Parent then beamPart.Transparency=1 end
        entry.busy=false
    end)
end
local function drawBlood(position)
    if not graphics.blood then return end
    local anchor=Instance.new("Part")
    anchor.Name="BloodEffectAnchor"; anchor.Size=Vector3.new(0.2,0.2,0.2)
    anchor.Transparency=1; anchor.Anchored=true; anchor.CanCollide=false
    anchor.CanQuery=false; anchor.CanTouch=false; anchor.Position=position; anchor.Parent=workspace
    local emitter=Instance.new("ParticleEmitter")
    emitter.Name="BloodEffect"; emitter.Texture="rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color=ColorSequence.new(Color3.fromRGB(150,20,20))
    emitter.Lifetime=NumberRange.new(0.12,0.22); emitter.Speed=NumberRange.new(2,5)
    emitter.SpreadAngle=Vector2.new(70,70); emitter.Rate=0
    emitter.Parent=anchor
    emitter:Emit(5)
    game:GetService("Debris"):AddItem(anchor,0.35)
end
EffectsRemote.OnClientEvent:Connect(function(data)
    if type(data)~="table" then return end
    if data.kind=="bullet" and typeof(data.from)=="Vector3" and typeof(data.to)=="Vector3" then
        drawTracer(data.from,data.to)
    elseif data.kind=="blood" and typeof(data.position)=="Vector3" then
        drawBlood(data.position)
    end
end)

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
local classPanel=Instance.new("Frame"); classPanel.Name="ClassPanel"; classPanel.Size=UDim2.fromOffset(310,390)
classPanel.Position=UDim2.new(0.5,-155,0.5,-195); classPanel.BackgroundColor3=Color3.fromRGB(25,30,34)
classPanel.Visible=false; classPanel.Parent=gui; rounded(classPanel,16)
local classTitle=Instance.new("TextLabel"); classTitle.Size=UDim2.new(1,-16,0,34); classTitle.Position=UDim2.fromOffset(8,6)
classTitle.BackgroundTransparency=1; classTitle.Text="CHOOSE SURVIVOR CLASS"; classTitle.TextColor3=Color3.new(1,1,1)
classTitle.Font=Enum.Font.GothamBlack; classTitle.TextScaled=true; classTitle.Parent=classPanel
local classList=Instance.new("ScrollingFrame"); classList.Name="ClassList"; classList.Size=UDim2.new(1,-16,1,-82); classList.Position=UDim2.fromOffset(8,42); classList.BackgroundTransparency=1; classList.BorderSizePixel=0; classList.ScrollBarThickness=6; classList.Parent=classPanel
local classLayout=Instance.new("UIListLayout"); classLayout.Padding=UDim.new(0,5); classLayout.Parent=classList
classLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() classList.CanvasSize=UDim2.new(0,0,0,classLayout.AbsoluteContentSize.Y+6) end)
local classNames={"Gunslinger","Hellraiser","Slasher","Medic","Fixer","Exterminator","Dronemaster","Vanguard","Scout","Engineer","Assault","Commando"}
local classDescriptions={Gunslinger="GUNSLINGER - QUICK DRAW",Hellraiser="HELLRAISER - EXPLOSIVE CHARGE",Slasher="SLASHER - ADRENALINE",Medic="MEDIC - FIELD HEAL",Fixer="FIXER - FIELD SUPPLY",Exterminator="EXTERMINATOR - FIRESTORM",Dronemaster="DRONEMASTER - DEFENSE DRONE",Vanguard="VANGUARD - SHIELD",Scout="SCOUT - SPRINT",Engineer="ENGINEER - AMMO",Assault="ASSAULT - DAMAGE +10%",Commando="COMMANDO - OVERDRIVE"}
for _,n in ipairs(classNames) do local b=button(classList,n.."Class",classDescriptions[n],UDim2.new(1,-8,0,36),UDim2.new(),Color3.fromRGB(55,75,90)); b.Activated:Connect(function() ClassRemote:FireServer("Select",n) end) end
local classClose=button(classPanel,"ClassClose","CLOSE",UDim2.new(1,-20,0,30),UDim2.new(0,10,1,-36),Color3.fromRGB(95,55,55))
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
skillButton.Activated:Connect(function() ClassRemote:FireServer("Skill") end)
shopToggle.Activated:Connect(function() shop.Visible=not shop.Visible; if shop.Visible then request("Get") end end)
closeBtn.Activated:Connect(function() shop.Visible=false end)
rifleBtn.Activated:Connect(function() request("Equip","Rifle") end)
shotgunBtn.Activated:Connect(function() request(owns("Shotgun") and "Equip" or "Buy","Shotgun") end)
smgBtn.Activated:Connect(function() request(owns("SMG") and "Equip" or "Buy","SMG") end)
upgradeBtn.Activated:Connect(function() request("UpgradeDamage") end)
local pcMode = UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
local utilityRemote = remotes:WaitForChild("Utility")
local keybinds = {
    Aim=Enum.UserInputType.MouseButton2, Fire=Enum.UserInputType.MouseButton1, Reload=Enum.KeyCode.R,
    Melee=Enum.KeyCode.V, Skill=Enum.KeyCode.F, Grenade=Enum.KeyCode.G,
    Flashlight=Enum.KeyCode.T, Slot1=Enum.KeyCode.One, Slot2=Enum.KeyCode.Two, Slot3=Enum.KeyCode.Three,
}
local function shoot()
    local camera=workspace.CurrentCamera
    if camera then FireRemote:FireServer(camera.CFrame.LookVector) end
end
local firing=false
local function startFire()
    if firing then return end
    firing=true
    task.spawn(function()
        while firing do
            shoot()
            task.wait(0.035)
        end
    end)
end
local function stopFire() firing=false end
fire.Activated:Connect(shoot)
reload.Activated:Connect(function() ReloadRemote:FireServer() end)

-- PC-only compact keybind panel; selecting a row waits for the next keyboard key.
local keyPanel
if pcMode then
    fire.Visible=false; reload.Visible=false; skillButton.Visible=false
    shopToggle.Visible=false; classToggle.Visible=false; droneToggle.Visible=false
    UserInputService.MouseIconEnabled=false
    local function setCombatMouse(enabled)
        UserInputService.MouseBehavior=enabled and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled=not enabled
    end
    local combatActive=player:GetAttribute("InLobby")~=true
    setCombatMouse(combatActive)
    player:GetAttributeChangedSignal("InLobby"):Connect(function()
        combatActive=player:GetAttribute("InLobby")~=true
        setCombatMouse(combatActive)
    end)
    keyPanel=Instance.new("Frame")
    keyPanel.Name="PCKeybindSettings"; keyPanel.Size=UDim2.fromOffset(270,330)
    keyPanel.Position=UDim2.new(1,-286,0,90); keyPanel.BackgroundColor3=Color3.fromRGB(25,30,28)
    keyPanel.Visible=false; keyPanel.Parent=gui; rounded(keyPanel,8)
    local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-16,0,30); title.Position=UDim2.fromOffset(8,5)
    title.BackgroundTransparency=1; title.Text="PC CONTROLS"; title.TextColor3=Color3.new(1,1,1)
    title.Font=Enum.Font.GothamBold; title.TextSize=17; title.Parent=keyPanel
    local waitingFor
    local rows={}
    local order={"Aim","Reload","Melee","Skill","Grenade","Flashlight","Slot1","Slot2","Slot3"}
    local names={Aim="Aim (Right Mouse)",Reload="Reload",Melee="Melee shove",Skill="Class skill",Grenade="Throw equipment",Flashlight="Flashlight",Slot1="Weapon slot 1",Slot2="Weapon slot 2",Slot3="Weapon slot 3"}
    local function keyText(action)
        local value=keybinds[action]
        return value==Enum.UserInputType.MouseButton2 and "RMB" or value.Name
    end
    for i,action in ipairs(order) do
        local row=Instance.new("TextButton"); row.Size=UDim2.new(1,-16,0,27); row.Position=UDim2.fromOffset(8,38+(i-1)*30)
        row.BackgroundColor3=Color3.fromRGB(49,57,49); row.TextColor3=Color3.new(1,1,1); row.Font=Enum.Font.Gotham
        row.TextSize=13; row.TextXAlignment=Enum.TextXAlignment.Left; row.Parent=keyPanel
        rows[action]=row
        row.Activated:Connect(function() waitingFor=action; row.Text=names[action]..": PRESS KEY..." end)
    end
    local function refreshRows()
        for action,row in pairs(rows) do row.Text=names[action]..": "..keyText(action) end
    end
    local function persistKeybinds()
        local payload={}
        for action,value in pairs(keybinds) do
            if typeof(value)=="EnumItem" and value.EnumType==Enum.KeyCode then payload[action]=value.Name end
        end
        SettingsRemote:FireServer("SavePCKeybinds",payload)
    end
    SettingsRemote.OnClientEvent:Connect(function(data)
        if type(data)~="table" or type(data.pcKeybinds)~="table" then return end
        for action,keyName in pairs(data.pcKeybinds) do
            if keybinds[action]~=nil and type(keyName)=="string" then
                local ok,key=pcall(function() return Enum.KeyCode[keyName] end)
                if ok and key and key~=Enum.KeyCode.Unknown then keybinds[action]=key end
            end
        end
        refreshRows()
    end)
    SettingsRemote:FireServer("GetPCKeybinds")
    refreshRows()
    local settingsButton=button(gui,"PCSettings","KEYS",UDim2.fromOffset(76,32),UDim2.new(1,-90,0,12),Color3.fromRGB(60,70,60))
    settingsButton.Activated:Connect(function() keyPanel.Visible=not keyPanel.Visible end)
    local aiming=false
    local function setAim(value)
        aiming=value
        UserInputService.MouseBehavior=value and Enum.MouseBehavior.LockCenter or (combatActive and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default)
        local camera=workspace.CurrentCamera
        if camera then camera.FieldOfView=value and 58 or 70 end
    end
    UserInputService.InputBegan:Connect(function(input,processed)
        if waitingFor and input.UserInputType==Enum.UserInputType.Keyboard then
            local duplicate=false
            for action,value in pairs(keybinds) do
                if action~=waitingFor and value==input.KeyCode then duplicate=true break end
            end
            if not duplicate and input.KeyCode~=Enum.KeyCode.Escape and input.KeyCode~=Enum.KeyCode.Backspace then
                keybinds[waitingFor]=input.KeyCode
                persistKeybinds()
            end
            waitingFor=nil; refreshRows(); return
        end
        if processed or not combatActive then return end
        if input.UserInputType==Enum.UserInputType.MouseButton1 then startFire()
        elseif input.UserInputType==keybinds.Aim or input.KeyCode==keybinds.Aim then setAim(true)
        elseif input.KeyCode==keybinds.Reload then ReloadRemote:FireServer()
        elseif input.KeyCode==keybinds.Melee then utilityRemote:FireServer("Melee")
        elseif input.KeyCode==keybinds.Skill then ClassRemote:FireServer("Skill")
        elseif input.KeyCode==keybinds.Grenade then utilityRemote:FireServer("Grenade")
        elseif input.KeyCode==keybinds.Flashlight then
            local character=player.Character; local tool=character and character:FindFirstChild("EquippedWeaponVisual")
            local barrel=tool and (tool:FindFirstChild("Barrel") or tool.PrimaryPart)
            local light=barrel and barrel:FindFirstChild("PCWeaponFlashlight")
            if light then light.Enabled=not light.Enabled end
        elseif input.KeyCode==keybinds.Slot1 then request("Equip","Rifle")
        elseif input.KeyCode==keybinds.Slot2 then request("Equip","Shotgun")
        elseif input.KeyCode==keybinds.Slot3 then request("Equip","SMG") end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 then stopFire()
        elseif input.UserInputType==keybinds.Aim or input.KeyCode==keybinds.Aim then setAim(false) end
    end)
else
    UserInputService.InputBegan:Connect(function(input,processed)
        if processed then return end
        if input.KeyCode==Enum.KeyCode.R then ReloadRemote:FireServer()
        elseif input.KeyCode==Enum.KeyCode.M then difficultyPanel.Visible=not difficultyPanel.Visible
        elseif input.KeyCode==Enum.KeyCode.P then settingsPanel.Visible=not settingsPanel.Visible
        elseif input.KeyCode==Enum.KeyCode.O then botPanel.Visible=not botPanel.Visible end
    end)
end
StateRemote.OnClientEvent:Connect(function(data)
    if data.bandages~=nil then bandageLabel.Text="BANDAGES: "..tostring(data.bandages) end
    if data.droneCharges~=nil then droneInfo.Text="Charges: "..tostring(data.droneCharges).." | Ammo: "..tostring(data.droneAmmo or 20) end
    if data.supplies~=nil then droneInfo.Text="Supplies: "..tostring(data.supplies).." | Charges: "..tostring(data.droneCharges or 0) end
    if data.droneAmmo~=nil then droneInfo.Text="Charges: "..tostring(player:GetAttribute("DroneCharges") or 0).." | Ammo: "..tostring(data.droneAmmo) end
    if data.supplies~=nil then dronePerk.Text="AUTO-RECHARGE ("..tostring(data.supplies).." SUPPLIES)" end
    if data.dronePerk then dronePerk.Text="AUTO-RECHARGE UNLOCKED" end
    if data.droneTarget~=nil then local target=Players:GetPlayerByUserId(data.droneTarget); if target then droneTargetTitle.Text="DRONE GUARDING: "..target.DisplayName end end
    if data.openHordeShop then dronePanel.Visible=true; refreshDroneTargets(); local isDrone=data.droneClass==true; droneDeploy.Visible=isDrone; dronePerk.Visible=isDrone; droneBuy.Visible=isDrone; droneTargetTitle.Visible=isDrone; droneTargetList.Visible=isDrone; droneTitle.Text="HORDE SUPPLY STATION" end
    if data.breachingCharges~=nil then hint.Text="BREACHING CHARGES: "..tostring(data.breachingCharges) end
    if data.wave then wave.Text="WAVE "..tostring(data.wave) end
    if data.botCount~=nil then botStatus.Text="YOUR TEAM: "..tostring(data.botCount+1).."/6" end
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
    droneToggle.Visible=(data.class=="Dronemaster")
    local isDroneClass=(data.class=="Dronemaster")
    droneDeploy.Visible=isDroneClass; dronePerk.Visible=isDroneClass; droneBuy.Visible=isDroneClass
    droneTargetTitle.Visible=isDroneClass; droneTargetList.Visible=isDroneClass
    if data.droneRechargePerk then dronePerk.Text="AUTO-RECHARGE UNLOCKED" end
    local isDrone=(data.class=="Dronemaster")
    droneDeploy.Visible=isDrone; dronePerk.Visible=isDrone; droneBuy.Visible=isDrone; droneTargetTitle.Visible=isDrone; droneTargetList.Visible=isDrone
    if data.message and data.message~="" then hint.Text=data.message; task.delay(2,function() if hint.Parent then hint.Text="" end end) end
end)
request("Get")
