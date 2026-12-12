-- CampaignMapService.lua
-- Original, chapter-specific Roblox blockout layouts and evacuation mechanics.
-- Each chapter has its own route, landmark set, transport and two-step departure task.
local CampaignMapService = {}

local function block(parent,name,size,position,color,material)
    local p=Instance.new("Part")
    p.Name=name
    p.Size=size
    p.Position=position
    p.Color=color
    p.Material=material or Enum.Material.Concrete
    p.Anchored=true
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end

local function prompt(parent,name,action,object,hold,distance,enabled)
    local p=Instance.new("ProximityPrompt")
    p.Name=name
    p.ActionText=action
    p.ObjectText=object
    p.KeyboardKeyCode=Enum.KeyCode.E
    p.HoldDuration=hold or 2
    p.MaxActivationDistance=distance or 10
    p.RequiresLineOfSight=false
    p.Enabled=enabled~=false
    p.Parent=parent
    return p
end

local function light(part,color,brightness,range)
    local lamp=Instance.new("PointLight")
    lamp.Color=color
    lamp.Brightness=brightness or 1
    lamp.Range=range or 20
    lamp.Shadows=false
    lamp.Parent=part
end

local function buildBoatRoute(folder)
    local water=block(folder,"CanalWater",Vector3.new(120,1,76),Vector3.new(-175,0.05,205),Color3.fromRGB(42,91,105),Enum.Material.Water)
    water.Transparency=0.18
    water.CanCollide=false
    block(folder,"DockDeck",Vector3.new(82,2,12),Vector3.new(-174,1,164),Color3.fromRGB(105,82,55),Enum.Material.WoodPlanks)
    block(folder,"DockWalkway",Vector3.new(12,2,45),Vector3.new(-205,1,190),Color3.fromRGB(105,82,55),Enum.Material.WoodPlanks)
    for x=-210,-140,14 do
        block(folder,"DockPost",Vector3.new(2,8,2),Vector3.new(x,3,170),Color3.fromRGB(70,58,45),Enum.Material.Wood)
    end
    block(folder,"HarborWarehouse",Vector3.new(30,18,24),Vector3.new(-230,9,145),Color3.fromRGB(91,97,91),Enum.Material.Metal)
    local boat=block(folder,"ExtractionVehicle",Vector3.new(22,3,9),Vector3.new(-205,2,210),Color3.fromRGB(49,67,69),Enum.Material.Metal)
    boat.CanCollide=true
    block(folder,"BoatCabin",Vector3.new(8,5,7),Vector3.new(-205,5.8,210),Color3.fromRGB(190,180,145),Enum.Material.Metal)
    block(folder,"BoatBow",Vector3.new(8,2,9),Vector3.new(-216,2,210),Color3.fromRGB(55,75,78),Enum.Material.Metal)
    local winch=block(folder,"DockWinch",Vector3.new(4,5,4),Vector3.new(-174,3.5,164),Color3.fromRGB(82,83,77),Enum.Material.Metal)
    light(winch,Color3.fromRGB(240,180,90),0.8,12)
    return boat,winch,"Thuyền cứu hộ","Hạ cầu cảng","Khởi động thuyền"
end

local function buildTrainRoute(folder)
    block(folder,"RailYardBed",Vector3.new(250,1,48),Vector3.new(0,0.1,215),Color3.fromRGB(90,83,70),Enum.Material.Ground)
    for z=-1,1,2 do
        block(folder,"RailTrack",Vector3.new(245,0.5,1.2),Vector3.new(0,0.9,215+z*4),Color3.fromRGB(65,68,70),Enum.Material.Metal)
    end
    for x=-118,118,12 do
        block(folder,"RailSleeper",Vector3.new(3,0.6,12),Vector3.new(x,0.65,215),Color3.fromRGB(76,59,43),Enum.Material.Wood)
    end
    block(folder,"Platform",Vector3.new(190,1.5,14),Vector3.new(0,1,195),Color3.fromRGB(112,112,103),Enum.Material.Concrete)
    block(folder,"StationCanopy",Vector3.new(86,2,18),Vector3.new(-55,13,195),Color3.fromRGB(63,72,75),Enum.Material.Metal)
    for x=-95, -15, 40 do block(folder,"StationPillar",Vector3.new(2,12,2),Vector3.new(x,7,195),Color3.fromRGB(65,70,72),Enum.Material.Metal) end
    local train=block(folder,"ExtractionVehicle",Vector3.new(25,7,10),Vector3.new(0,4,215),Color3.fromRGB(65,91,77),Enum.Material.Metal)
    block(folder,"TrainCab",Vector3.new(8,5,9),Vector3.new(9,10,215),Color3.fromRGB(80,115,122),Enum.Material.Glass)
    block(folder,"TrainFront",Vector3.new(3,4,8),Vector3.new(14,4,215),Color3.fromRGB(45,52,54),Enum.Material.Metal)
    local lever=block(folder,"RailSwitchLever",Vector3.new(3,4,3),Vector3.new(28,2.5,195),Color3.fromRGB(135,85,52),Enum.Material.Metal)
    light(lever,Color3.fromRGB(240,175,75),0.7,10)
    return train,lever,"Đoàn tàu sơ tán","Chuyển đường ray","Lên tàu và rời ga"
end

local function buildHospitalRoute(folder)
    block(folder,"HospitalAmbulanceBay",Vector3.new(78,1,46),Vector3.new(125,0.1,-120),Color3.fromRGB(70,76,78),Enum.Material.Concrete)
    block(folder,"HospitalCanopy",Vector3.new(62,2,22),Vector3.new(125,13,-140),Color3.fromRGB(190,192,181),Enum.Material.Metal)
    for x=95,155,30 do block(folder,"AmbulanceBayPillar",Vector3.new(2,12,2),Vector3.new(x,6,-140),Color3.fromRGB(150,155,150),Enum.Material.Metal) end
    block(folder,"EmergencyWing",Vector3.new(46,24,34),Vector3.new(178,12,-166),Color3.fromRGB(170,177,169),Enum.Material.Concrete)
    local cross=block(folder,"EmergencyCross",Vector3.new(4,12,1),Vector3.new(178,23,-183),Color3.fromRGB(175,52,48),Enum.Material.Neon)
    cross.CanCollide=false
    local ambulance=block(folder,"ExtractionVehicle",Vector3.new(18,5,9),Vector3.new(125,3,-120),Color3.fromRGB(205,205,190),Enum.Material.Metal)
    block(folder,"AmbulanceCab",Vector3.new(7,5,8),Vector3.new(135,6,-120),Color3.fromRGB(125,174,177),Enum.Material.Glass)
    block(folder,"AmbulanceStripe",Vector3.new(1,0.8,9.1),Vector3.new(125,3.5,-120),Color3.fromRGB(175,50,45),Enum.Material.Neon).CanCollide=false
    local battery=block(folder,"AmbulanceBatteryStation",Vector3.new(4,4,4),Vector3.new(95,2.5,-120),Color3.fromRGB(75,95,75),Enum.Material.Metal)
    light(battery,Color3.fromRGB(100,220,155),0.8,12)
    return ambulance,battery,"Xe cứu thương","Lắp bình điện","Khởi động xe cứu thương"
end

local function buildPlaneRoute(folder)
    block(folder,"RunwayExtension",Vector3.new(96,0.5,145),Vector3.new(0,0.1,195),Color3.fromRGB(48,51,52),Enum.Material.Asphalt)
    for z=140,250,22 do
        local stripe=block(folder,"RunwayCenterMark",Vector3.new(2,0.08,10),Vector3.new(0,0.42,z),Color3.fromRGB(225,220,195),Enum.Material.Neon)
        stripe.CanCollide=false
    end
    block(folder,"Hangar",Vector3.new(54,22,40),Vector3.new(-92,11,180),Color3.fromRGB(91,100,101),Enum.Material.Metal)
    block(folder,"HangarDoor",Vector3.new(2,16,28),Vector3.new(-64,8,180),Color3.fromRGB(58,66,69),Enum.Material.Metal)
    local plane=block(folder,"ExtractionVehicle",Vector3.new(26,4,7),Vector3.new(0,4,195),Color3.fromRGB(195,195,180),Enum.Material.Metal)
    block(folder,"AircraftWing",Vector3.new(42,1,7),Vector3.new(0,5,195),Color3.fromRGB(80,100,105),Enum.Material.Metal)
    block(folder,"AircraftTail",Vector3.new(2,8,6),Vector3.new(12,8,195),Color3.fromRGB(80,100,105),Enum.Material.Metal)
    block(folder,"AircraftCockpit",Vector3.new(8,3,6),Vector3.new(-7,7,195),Color3.fromRGB(90,155,170),Enum.Material.Glass)
    local fuel=block(folder,"AircraftFuelPump",Vector3.new(4,5,4),Vector3.new(-28,3,175),Color3.fromRGB(75,85,80),Enum.Material.Metal)
    light(fuel,Color3.fromRGB(245,180,75),0.8,12)
    return plane,fuel,"Máy bay sơ tán","Bơm nhiên liệu","Lên máy bay và cất cánh"
end

local BUILDERS={
    [1]=buildBoatRoute,
    [2]=buildTrainRoute,
    [3]=buildHospitalRoute,
    [4]=buildPlaneRoute,
}

function CampaignMapService.Apply(workspace,chapterId)
    chapterId=math.clamp(math.floor(tonumber(chapterId) or 1),1,4)
    local base=workspace:FindFirstChild("ZombieCityMap") or workspace:FindFirstChild("ZombieMilitaryMap")
    if not base then return false end

    local old=workspace:FindFirstChild("CampaignChapterLandmarks",true)
    if old and old:GetAttribute("CampaignChapter")==chapterId then
        return true -- preserve a prepared vehicle when additional party members finish loading
    end
    if old then old:Destroy() end

    local folder=Instance.new("Folder")
    folder.Name="CampaignChapterLandmarks"
    folder.Parent=base
    folder:SetAttribute("CampaignChapter",chapterId)
    local names={"DeadCity_DockEscape","LastCheckpoint_RailEscape","SilentHospital_AmbulanceEscape","FinalExtraction_Airfield"}
    local transport={"Boat","Train","Ambulance","Airplane"}
    folder:SetAttribute("MapId",names[chapterId])
    folder:SetAttribute("TransportType",transport[chapterId])

    local vehicle,prep,objectName,prepAction,exitAction=BUILDERS[chapterId](folder)
    local prepPrompt=prompt(prep,"EvacuationPrepPrompt",prepAction,objectName,3,10,true)
    local exitPrompt=prompt(vehicle,"EvacuationPrompt",exitAction,objectName,3.5,12,false)
    prepPrompt.Triggered:Connect(function(player)
        if not player or player:GetAttribute("InLobby")==true then return end
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health<=0 or not root or (root.Position-prep.Position).Magnitude>14 then return end
        if folder:GetAttribute("EvacuationPrepared")==true then return end
        folder:SetAttribute("EvacuationPrepared",true)
        prepPrompt.Enabled=false
        exitPrompt.Enabled=true
    end)

    local beacon=block(folder,"ExtractionBeacon",Vector3.new(2,10,2),vehicle.Position+Vector3.new(0,7,0),Color3.fromRGB(80,205,145),Enum.Material.Neon)
    beacon.CanCollide=false
    light(beacon,beacon.Color,1.2,22)
    workspace:SetAttribute("CampaignMapId",names[chapterId])
    workspace:SetAttribute("ExtractionTransport",transport[chapterId])
    return true
end

return CampaignMapService
