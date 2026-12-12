-- CampaignMapService.lua
-- Original large-scale chapter districts and multi-stage evacuation objectives.
-- All geometry is generated from project-owned Roblox blockout primitives.
local CampaignMapService = {}

local COLORS = {
    road=Color3.fromRGB(43,46,49), asphalt=Color3.fromRGB(48,51,53),
    concrete=Color3.fromRGB(112,113,105), curb=Color3.fromRGB(139,137,123),
    glass=Color3.fromRGB(67,104,116), metal=Color3.fromRGB(72,82,84),
    dark=Color3.fromRGB(42,49,51), warning=Color3.fromRGB(225,165,63),
    green=Color3.fromRGB(73,113,82), brick=Color3.fromRGB(116,83,70),
}

local function block(parent,name,size,position,color,material)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.Position=position; p.Color=color
    p.Material=material or Enum.Material.Concrete
    p.Anchored=true; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end

local function prompt(parent,name,action,object,hold,distance,enabled)
    local p=Instance.new("ProximityPrompt")
    p.Name=name; p.ActionText=action; p.ObjectText=object
    p.KeyboardKeyCode=Enum.KeyCode.E; p.HoldDuration=hold or 3
    p.MaxActivationDistance=distance or 11; p.RequiresLineOfSight=false
    p.Enabled=enabled~=false; p.Parent=parent
    return p
end

local function lamp(part,color,brightness,range)
    local light=Instance.new("PointLight")
    light.Color=color; light.Brightness=brightness or 1; light.Range=range or 18
    light.Shadows=false; light.Parent=part
end

local function addRoad(parent,name,size,pos)
    local road=block(parent,name,size,pos,COLORS.road,Enum.Material.Asphalt)
    road.CanCollide=true
    local stripeSize=size.X>size.Z and Vector3.new(size.X-18,0.12,1.2) or Vector3.new(1.2,0.12,size.Z-18)
    local stripe=block(parent,name.."CenterLine",stripeSize,pos+Vector3.new(0,0.62,0),Color3.fromRGB(205,190,145),Enum.Material.Neon)
    stripe.CanCollide=false
end

local function addBuilding(parent,name,center,width,depth,height,color,seed)
    local shell=block(parent,name,Vector3.new(width,height,depth),center+Vector3.new(0,height/2,0),color,Enum.Material.Concrete)
    shell:SetAttribute("DistrictBuilding",true)
    block(parent,name.."_Roof",Vector3.new(width+2,1.5,depth+2),center+Vector3.new(0,height+0.75,0),Color3.fromRGB(54,59,60),Enum.Material.Metal)
    local windowColor=Color3.fromRGB(47,74,83)
    for side=-1,1,2 do
        for row=1,math.max(1,math.floor(height/12)) do
            for col=1,2 do
                local x=center.X+(col==1 and -width*0.27 or width*0.27)
                local y=center.Y+row*math.min(9,height/(math.max(1,math.floor(height/12))+1))
                local z=center.Z+side*(depth/2+0.08)
                local w=block(parent,name.."_Window",Vector3.new(math.max(3,width*0.13),3,0.2),Vector3.new(x,y,z),windowColor,Enum.Material.Glass)
                w.Transparency=0.28; w.CanCollide=false
            end
        end
    end
    local sign=block(parent,name.."_Sign",Vector3.new(math.min(width*0.6,18),2,0.7),center+Vector3.new(0,height*0.62,-depth/2-0.45),COLORS.dark,Enum.Material.Metal)
    sign.CanCollide=false
    return shell
end

local function buildExpandedDistrict(base,chapterId)
    local old=base:FindFirstChild("ExpandedCampaignDistrict")
    if old then old:Destroy() end
    local folder=Instance.new("Folder"); folder.Name="ExpandedCampaignDistrict"; folder.Parent=base
    folder:SetAttribute("CampaignChapter",chapterId)

    local ground=block(folder,"OuterDistrictGround",Vector3.new(940,1,940),Vector3.new(0,-0.55,0),Color3.fromRGB(74,79,70),Enum.Material.Ground)
    ground:SetAttribute("ExpandedPlayableArea",true)
    -- Broad roads connect the existing 480-stud core to four distant districts.
    addRoad(folder,"NorthSouthBoulevard",Vector3.new(28,0.25,900),Vector3.new(0,0.12,0))
    addRoad(folder,"EastWestBoulevard",Vector3.new(900,0.25,28),Vector3.new(0,0.13,0))
    addRoad(folder,"NorthOuterRoad",Vector3.new(900,0.25,22),Vector3.new(0,0.14,-340))
    addRoad(folder,"SouthOuterRoad",Vector3.new(900,0.25,22),Vector3.new(0,0.14,340))
    addRoad(folder,"WestOuterRoad",Vector3.new(22,0.25,900),Vector3.new(-340,0.14,0))
    addRoad(folder,"EastOuterRoad",Vector3.new(22,0.25,900),Vector3.new(340,0.14,0))

    local palettes={
        [1]={Color3.fromRGB(111,91,78),Color3.fromRGB(94,102,100),Color3.fromRGB(125,111,91),Color3.fromRGB(75,87,86)},
        [2]={Color3.fromRGB(83,94,82),Color3.fromRGB(99,104,94),Color3.fromRGB(75,83,87),Color3.fromRGB(115,105,83)},
        [3]={Color3.fromRGB(154,157,145),Color3.fromRGB(132,143,143),Color3.fromRGB(174,169,151),Color3.fromRGB(110,125,128)},
        [4]={Color3.fromRGB(106,111,110),Color3.fromRGB(123,119,104),Color3.fromRGB(85,99,103),Color3.fromRGB(143,139,124)},
    }
    local palette=palettes[chapterId]
    local sites={
        {-320,-230,42,48,34},{-170,-330,36,42,28},{160,-330,48,38,42},{320,-220,42,52,36},
        {-330,160,46,42,38},{-170,330,38,46,32},{170,330,48,40,44},{330,160,42,48,36},
        {-320,0,34,40,26},{320,0,38,42,30},{0,-340,52,38,40},{0,340,48,40,34},
    }
    for i,s in ipairs(sites) do
        local x,z,w,d,h=s[1],s[2],s[3],s[4],s[5]
        addBuilding(folder,"DistrictBlock_"..i,Vector3.new(x,0,z),w,d,h,palette[((i+chapterId-2)%#palette)+1],i)
    end
    -- Roadside cover, abandoned cars and small lane barriers break long sightlines.
    for i=1,16 do
        local x=((i%4)-1.5)*155
        local z=(i<=8 and -265 or 265)
        local car=block(folder,"AbandonedVehicle_"..i,Vector3.new(12,4,6),Vector3.new(x,2,z),i%2==0 and Color3.fromRGB(81,89,91) or Color3.fromRGB(105,72,61),Enum.Material.Metal)
        car.Orientation=Vector3.new(0,(i*37)%360,0)
        block(folder,"VehicleWindow_"..i,Vector3.new(5,1.4,5.8),car.Position+Vector3.new(0,2.1,0),Color3.fromRGB(44,67,74),Enum.Material.Glass).CanCollide=false
    end
    for i=1,12 do
        local x=((i%6)-2.5)*112
        local z=i<=6 and -300 or 300
        block(folder,"RoadBarrier_"..i,Vector3.new(12,2.5,3),Vector3.new(x,1.25,z),Color3.fromRGB(112,103,85),Enum.Material.Concrete)
    end
    -- Outer boundary is deliberately beyond all objective locations.
    for _,spec in ipairs({
        {Vector3.new(940,24,5),Vector3.new(0,12,-470)},
        {Vector3.new(940,24,5),Vector3.new(0,12,470)},
        {Vector3.new(5,24,940),Vector3.new(-470,12,0)},
        {Vector3.new(5,24,940),Vector3.new(470,12,0)},
    }) do block(folder,"OuterDistrictBoundary",spec[1],spec[2],Color3.fromRGB(65,72,68),Enum.Material.Rock) end

    -- Add concealed spawn anchors in the outer districts. Existing spawn markers remain intact.
    local spawnFolder=base:FindFirstChild("ZombieSpawnPoints")
    if not spawnFolder then spawnFolder=Instance.new("Folder"); spawnFolder.Name="ZombieSpawnPoints"; spawnFolder.Parent=base end
    for _,marker in ipairs(spawnFolder:GetChildren()) do
        if marker.Name:match("^CampaignSpawn_") then marker:Destroy() end
    end
    for i,position in ipairs({
        Vector3.new(-405,2,-390),Vector3.new(405,2,-390),Vector3.new(-405,2,390),Vector3.new(405,2,390),
        Vector3.new(-390,2,0),Vector3.new(390,2,0),Vector3.new(0,2,-405),Vector3.new(0,2,405),
    }) do
        local marker=Instance.new("Part"); marker.Name="CampaignSpawn_"..i
        marker.Size=Vector3.new(2,1,2); marker.Position=position; marker.Anchored=true
        marker.Transparency=1; marker.CanCollide=false; marker.CanTouch=false; marker.CanQuery=false
        marker.Parent=spawnFolder
    end
    return folder
end

local function makeObjective(folder,index,definition,onComplete)
    local site=block(folder,"RouteObjective_"..index,Vector3.new(7,5,7),definition.position,definition.color or COLORS.metal,Enum.Material.Metal)
    block(folder,"RouteObjectiveBase_"..index,Vector3.new(13,1,13),definition.position-Vector3.new(0,2.5,0),COLORS.concrete,Enum.Material.Concrete)
    local beacon=block(folder,"RouteObjectiveBeacon_"..index,Vector3.new(1,7,1),definition.position+Vector3.new(0,6,0),COLORS.warning,Enum.Material.Neon)
    beacon.CanCollide=false; lamp(beacon,COLORS.warning,0.8,14)
    local p=prompt(site,"RouteObjectivePrompt_"..index,definition.action,definition.name,4,11,true)
    p.Triggered:Connect(function(player)
        if not player or player:GetAttribute("InLobby")==true then return end
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health<=0 or not root or (root.Position-site.Position).Magnitude>16 then return end
        if p:GetAttribute("Completed")==true then return end
        p:SetAttribute("Completed",true); p.Enabled=false
        site.Color=Color3.fromRGB(70,145,100); beacon.Color=Color3.fromRGB(75,225,135)
        lamp(beacon,beacon.Color,1.3,20)
        onComplete(index,player)
    end)
    return p
end

local function makeVehicle(folder,chapterId,vehiclePosition)
    local vehicle
    if chapterId==1 then
        block(folder,"CanalWater",Vector3.new(150,1,110),vehiclePosition+Vector3.new(0,-1,12),Color3.fromRGB(42,91,105),Enum.Material.Water).CanCollide=false
        block(folder,"DockDeck",Vector3.new(92,2,16),vehiclePosition+Vector3.new(-12,0,-32),Color3.fromRGB(105,82,55),Enum.Material.WoodPlanks)
        block(folder,"DockWalkway",Vector3.new(16,2,52),vehiclePosition+Vector3.new(-50,0,4),Color3.fromRGB(105,82,55),Enum.Material.WoodPlanks)
        for i=1,7 do block(folder,"DockPost_"..i,Vector3.new(2,8,2),vehiclePosition+Vector3.new(-48+i*13,3,-38),Color3.fromRGB(70,58,45),Enum.Material.Wood) end
        block(folder,"HarborWarehouse",Vector3.new(38,20,30),vehiclePosition+Vector3.new(-95,10,-55),Color3.fromRGB(91,97,91),Enum.Material.Metal)
        vehicle=block(folder,"ExtractionVehicle",Vector3.new(24,3,10),vehiclePosition+Vector3.new(-48,2,28),Color3.fromRGB(49,67,69),Enum.Material.Metal)
        block(folder,"BoatCabin",Vector3.new(8,5,7),vehicle.Position+Vector3.new(0,4,0),Color3.fromRGB(190,180,145),Enum.Material.Metal)
        block(folder,"BoatBow",Vector3.new(8,2,9),vehicle.Position+Vector3.new(-12,0,0),Color3.fromRGB(55,75,78),Enum.Material.Metal)
    elseif chapterId==2 then
        block(folder,"RailYardBed",Vector3.new(210,1,92),vehiclePosition+Vector3.new(0,-1,0),Color3.fromRGB(90,83,70),Enum.Material.Ground)
        for z=-1,1,2 do block(folder,"RailTrack",Vector3.new(210,0.5,1.2),vehiclePosition+Vector3.new(0,0,z*5),Color3.fromRGB(65,68,70),Enum.Material.Metal) end
        for x=-100,100,12 do block(folder,"RailSleeper",Vector3.new(3,0.6,14),vehiclePosition+Vector3.new(x,-0.3,0),Color3.fromRGB(76,59,43),Enum.Material.Wood) end
        block(folder,"StationCanopy",Vector3.new(100,2,22),vehiclePosition+Vector3.new(-55,13,-24),Color3.fromRGB(63,72,75),Enum.Material.Metal)
        for x=-95,-15,40 do block(folder,"StationPillar",Vector3.new(2,12,2),vehiclePosition+Vector3.new(x,6,-24),Color3.fromRGB(65,70,72),Enum.Material.Metal) end
        vehicle=block(folder,"ExtractionVehicle",Vector3.new(28,7,11),vehiclePosition+Vector3.new(0,4,0),Color3.fromRGB(65,91,77),Enum.Material.Metal)
        block(folder,"TrainCab",Vector3.new(8,5,9),vehicle.Position+Vector3.new(10,6,0),Color3.fromRGB(80,115,122),Enum.Material.Glass)
        block(folder,"TrainFront",Vector3.new(3,4,8),vehicle.Position+Vector3.new(16,0,0),Color3.fromRGB(45,52,54),Enum.Material.Metal)
    elseif chapterId==3 then
        block(folder,"HospitalAmbulanceBay",Vector3.new(90,1,58),vehiclePosition+Vector3.new(0,-1,0),Color3.fromRGB(70,76,78),Enum.Material.Concrete)
        block(folder,"HospitalCanopy",Vector3.new(72,2,24),vehiclePosition+Vector3.new(0,13,-25),Color3.fromRGB(190,192,181),Enum.Material.Metal)
        for x=-30,30,30 do block(folder,"AmbulanceBayPillar",Vector3.new(2,12,2),vehiclePosition+Vector3.new(x,6,-25),Color3.fromRGB(150,155,150),Enum.Material.Metal) end
        block(folder,"EmergencyWing",Vector3.new(54,26,38),vehiclePosition+Vector3.new(88,12,-42),Color3.fromRGB(170,177,169),Enum.Material.Concrete)
        local cross=block(folder,"EmergencyCross",Vector3.new(4,12,1),vehiclePosition+Vector3.new(88,24,-62),Color3.fromRGB(175,52,48),Enum.Material.Neon); cross.CanCollide=false
        vehicle=block(folder,"ExtractionVehicle",Vector3.new(20,5,10),vehiclePosition+Vector3.new(0,3,0),Color3.fromRGB(205,205,190),Enum.Material.Metal)
        block(folder,"AmbulanceCab",Vector3.new(7,5,8),vehicle.Position+Vector3.new(11,3,0),Color3.fromRGB(125,174,177),Enum.Material.Glass)
        block(folder,"AmbulanceStripe",Vector3.new(1,0.8,10.1),vehicle.Position+Vector3.new(0,0.5,0),Color3.fromRGB(175,50,45),Enum.Material.Neon).CanCollide=false
    else
        addRoad(folder,"RunwayExtension",Vector3.new(112,0.5,180),vehiclePosition+Vector3.new(0,0.12,0))
        for z=-65,65,22 do
            local stripe=block(folder,"RunwayCenterMark",Vector3.new(2,0.08,10),vehiclePosition+Vector3.new(0,0.75,z),Color3.fromRGB(225,220,195),Enum.Material.Neon); stripe.CanCollide=false
        end
        block(folder,"Hangar",Vector3.new(58,24,44),vehiclePosition+Vector3.new(-100,11,-15),Color3.fromRGB(91,100,101),Enum.Material.Metal)
        block(folder,"HangarDoor",Vector3.new(2,17,30),vehiclePosition+Vector3.new(-70,8,-15),Color3.fromRGB(58,66,69),Enum.Material.Metal)
        vehicle=block(folder,"ExtractionVehicle",Vector3.new(30,4,8),vehiclePosition+Vector3.new(0,3,0),Color3.fromRGB(195,195,180),Enum.Material.Metal)
        block(folder,"AircraftWing",Vector3.new(44,1,7),vehicle.Position+Vector3.new(0,1,0),Color3.fromRGB(80,100,105),Enum.Material.Metal)
        block(folder,"AircraftTail",Vector3.new(2,8,6),vehicle.Position+Vector3.new(14,4,0),Color3.fromRGB(80,100,105),Enum.Material.Metal)
        block(folder,"AircraftCockpit",Vector3.new(8,3,6),vehicle.Position+Vector3.new(-8,3,0),Color3.fromRGB(90,155,170),Enum.Material.Glass)
    end
    return vehicle
end

local ROUTES={
    [1]={
        id="DeadCity_DockEscape",transport="Boat",vehicle=Vector3.new(-350,0,350),
        objectives={
            {position=Vector3.new(-330,3,-300),name="Trạm vô tuyến",action="Khôi phục tín hiệu cứu hộ",color=Color3.fromRGB(65,105,125)},
            {position=Vector3.new(320,3,-300),name="Kho nhiên liệu",action="Lấy nhiên liệu cho thuyền",color=Color3.fromRGB(135,100,55)},
            {position=Vector3.new(-320,3,250),name="Cổng kênh đào",action="Mở khóa cổng nước",color=Color3.fromRGB(90,100,100)},
        },
        prep={name="Tời cầu cảng",action="Hạ cầu cảng"},
        exit={name="Thuyền cứu hộ",action="Lên thuyền và rời thành phố"},
    },
    [2]={
        id="LastCheckpoint_RailEscape",transport="Train",vehicle=Vector3.new(350,0,350),
        objectives={
            {position=Vector3.new(-330,3,-300),name="Trạm tín hiệu",action="Khôi phục tín hiệu đường ray",color=Color3.fromRGB(75,105,85)},
            {position=Vector3.new(320,3,-300),name="Bộ chuyển ray",action="Chuyển đường ray",color=Color3.fromRGB(125,95,55)},
            {position=Vector3.new(-320,3,250),name="Van khí phanh",action="Nạp khí phanh đoàn tàu",color=Color3.fromRGB(95,105,115)},
        },
        prep={name="Bảng điều khiển ga",action="Mở khóa đoàn tàu"},
        exit={name="Đoàn tàu sơ tán",action="Lên tàu và rời ga"},
    },
    [3]={
        id="SilentHospital_AmbulanceEscape",transport="Ambulance",vehicle=Vector3.new(350,0,-350),
        objectives={
            {position=Vector3.new(-330,3,-300),name="Máy phát điện",action="Khôi phục điện khu cấp cứu",color=Color3.fromRGB(75,105,85)},
            {position=Vector3.new(320,3,300),name="Kho dược phẩm",action="Lấy bộ cứu thương",color=Color3.fromRGB(145,75,70)},
            {position=Vector3.new(-320,3,250),name="Cửa cấp cứu",action="Mở lối ra xe cứu thương",color=Color3.fromRGB(105,115,115)},
        },
        prep={name="Trạm bình điện",action="Lắp bình điện xe cứu thương"},
        exit={name="Xe cứu thương",action="Lên xe và rời bệnh viện"},
    },
    [4]={
        id="FinalExtraction_Airfield",transport="Airplane",vehicle=Vector3.new(350,0,350),
        objectives={
            {position=Vector3.new(-330,3,-300),name="Kho nhiên liệu",action="Thu hồi nhiên liệu máy bay",color=Color3.fromRGB(145,105,55)},
            {position=Vector3.new(320,3,-300),name="Tháp không lưu",action="Khôi phục liên lạc đường băng",color=Color3.fromRGB(75,105,125)},
            {position=Vector3.new(-320,3,250),name="Đèn đường băng",action="Bật hệ thống đèn dẫn đường",color=Color3.fromRGB(125,125,90)},
        },
        prep={name="Bơm nhiên liệu",action="Nạp nhiên liệu và kiểm tra máy bay"},
        exit={name="Máy bay sơ tán",action="Lên máy bay và cất cánh"},
    },
}

function CampaignMapService.Apply(workspace,chapterId)
    chapterId=math.clamp(math.floor(tonumber(chapterId) or 1),1,4)
    local base=workspace:FindFirstChild("ZombieCityMap") or workspace:FindFirstChild("ZombieMilitaryMap")
    if not base then return false end
    local route=ROUTES[chapterId]
    local old=base:FindFirstChild("CampaignChapterLandmarks")
    if old and old:GetAttribute("CampaignChapter")==chapterId then return true end
    if old then old:Destroy() end

    if base.Name=="ZombieMilitaryMap" then
        -- Chapter missions leave the old training perimeter through several damaged gates.
        for _,item in ipairs(base:GetDescendants()) do
            if item:IsA("BasePart") and item.Name=="PerimeterWall" then
                item.CanCollide=false
                item.Transparency=0.42
            end
        end
    end
    local district=buildExpandedDistrict(base,chapterId)
    local folder=Instance.new("Folder"); folder.Name="CampaignChapterLandmarks"; folder.Parent=base
    folder:SetAttribute("CampaignChapter",chapterId)
    folder:SetAttribute("MapId",route.id); folder:SetAttribute("TransportType",route.transport)
    folder:SetAttribute("RouteObjectiveCount",#route.objectives)
    folder:SetAttribute("ObjectivesCompleted",0)
    folder:SetAttribute("RouteObjectivesComplete",false)
    folder:SetAttribute("EvacuationPrepared",false)

    local completed={}
    local prepObject=block(folder,"EvacuationPrepStation",Vector3.new(5,5,5),route.vehicle+Vector3.new(-24,3,16),COLORS.metal,Enum.Material.Metal)
    lamp(prepObject,COLORS.warning,0.7,14)
    local prepPrompt=prompt(prepObject,"EvacuationPrepPrompt",route.prep.action,route.prep.name,4,11,false)
    local vehicle=makeVehicle(folder,chapterId,route.vehicle)
    local exitPrompt=prompt(vehicle,"EvacuationPrompt",route.exit.action,route.exit.name,5,13,false)

    for index,definition in ipairs(route.objectives) do
        makeObjective(folder,index,definition,function(objectiveIndex,player)
            if completed[objectiveIndex] then return end
            completed[objectiveIndex]=true
            local count=0
            for _ in pairs(completed) do count+=1 end
            folder:SetAttribute("ObjectivesCompleted",count)
            if count>=#route.objectives then
                folder:SetAttribute("RouteObjectivesComplete",true)
                prepPrompt.Enabled=true
                prepPrompt.ActionText=route.prep.action
            else
                prepPrompt.ActionText="Còn "..(#route.objectives-count).." nhiệm vụ"
            end
        end)
    end

    prepPrompt.Triggered:Connect(function(player)
        if not player or player:GetAttribute("InLobby")==true or folder:GetAttribute("RouteObjectivesComplete")~=true then return end
        local character=player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health<=0 or not root or (root.Position-prepObject.Position).Magnitude>16 then return end
        if folder:GetAttribute("EvacuationPrepared")==true then return end
        folder:SetAttribute("EvacuationPrepared",true)
        prepPrompt.Enabled=false
        exitPrompt.Enabled=true
        prepObject.Color=Color3.fromRGB(70,145,100)
    end)

    local beacon=block(folder,"ExtractionBeacon",Vector3.new(2,12,2),vehicle.Position+Vector3.new(0,9,0),Color3.fromRGB(80,205,145),Enum.Material.Neon)
    beacon.CanCollide=false; lamp(beacon,beacon.Color,1.2,24)
    workspace:SetAttribute("CampaignMapId",route.id)
    workspace:SetAttribute("ExtractionTransport",route.transport)
    workspace:SetAttribute("CampaignMapRadius",470)
    return true
end

return CampaignMapService
