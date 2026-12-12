-- CampaignMapService.lua
-- Adds chapter-specific landmarks to the shared Roblox-style map foundation.
local CampaignMapService = {}
local function block(parent,name,size,position,color,material)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.Position=position; p.Color=color
    p.Material=material or Enum.Material.Concrete
    p.Anchored=true; p.CanCollide=true; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
function CampaignMapService.Apply(workspace,chapterId)
    chapterId=math.clamp(math.floor(tonumber(chapterId) or 1),1,4)
    local base=workspace:FindFirstChild("ZombieCityMap") or workspace:FindFirstChild("ZombieMilitaryMap")
    if not base then return false end
    local old=workspace:FindFirstChild("CampaignChapterLandmarks")
    if old then old:Destroy() end
    local folder=Instance.new("Folder"); folder.Name="CampaignChapterLandmarks"; folder.Parent=base
    local metal=Enum.Material.Metal
    if chapterId==1 then
        block(folder,"EmergencyRadioTower",Vector3.new(5,34,5),Vector3.new(-185,17,-175),Color3.fromRGB(65,75,65),metal)
        block(folder,"SignalBeacon",Vector3.new(13,2,13),Vector3.new(-185,35,-175),Color3.fromRGB(80,190,220),Enum.Material.Neon)
        block(folder,"RadioShelter",Vector3.new(24,12,18),Vector3.new(-150,6,-175),Color3.fromRGB(95,83,66))
    elseif chapterId==2 then
        block(folder,"CheckpointGateLeft",Vector3.new(7,18,7),Vector3.new(-24,9,215),Color3.fromRGB(70,82,67),metal)
        block(folder,"CheckpointGateRight",Vector3.new(7,18,7),Vector3.new(24,9,215),Color3.fromRGB(70,82,67),metal)
        block(folder,"CheckpointLintel",Vector3.new(56,4,8),Vector3.new(0,18,215),Color3.fromRGB(95,105,83),metal)
        block(folder,"RoadBarrier",Vector3.new(52,3,5),Vector3.new(0,1.5,185),Color3.fromRGB(170,125,55))
    elseif chapterId==3 then
        block(folder,"HospitalMainWing",Vector3.new(54,28,42),Vector3.new(170,14,-155),Color3.fromRGB(170,174,160))
        block(folder,"HospitalRedCross",Vector3.new(3,12,1),Vector3.new(170,24,-176),Color3.fromRGB(160,48,45),Enum.Material.Neon)
        block(folder,"AmbulanceBay",Vector3.new(28,8,20),Vector3.new(125,4,-155),Color3.fromRGB(80,105,112),metal)
    else
        block(folder,"ExtractionPad",Vector3.new(74,1,74),Vector3.new(0,0.7,195),Color3.fromRGB(62,67,65),Enum.Material.Asphalt)
        for _,x in ipairs({-27,27}) do
            for _,z in ipairs({-27,27}) do
                local beacon=block(folder,"ExtractionBeacon",Vector3.new(2,16,2),Vector3.new(x,9,195+z),Color3.fromRGB(85,205,150),metal)
                local light=Instance.new("PointLight"); light.Color=beacon.Color; light.Brightness=1.4; light.Range=22; light.Parent=beacon
            end
        end
        block(folder,"EvacuationMarker",Vector3.new(26,1,3),Vector3.new(0,1.4,195),Color3.fromRGB(220,205,150),Enum.Material.Neon)
    end

    -- Every chapter gets an evacuation vehicle; the match objective is to leave the city.
    local exitPositions = {
        [1]=Vector3.new(-205,2,210),
        [2]=Vector3.new(0,2,225),
        [3]=Vector3.new(125,2,-120),
        [4]=Vector3.new(0,2,195),
    }
    local vehicle=block(folder,"ExtractionVehicle",Vector3.new(18,4,8),exitPositions[chapterId],Color3.fromRGB(72,86,72),metal)
    vehicle.CanCollide=false
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="EvacuationPrompt"
    prompt.ActionText="Rời thành phố"
    prompt.ObjectText="Xe sơ tán • Sang thành phố tiếp theo"
    prompt.HoldDuration=2.5
    prompt.MaxActivationDistance=12
    prompt.RequiresLineOfSight=false
    prompt.Parent=vehicle
    local beacon=block(folder,"ExtractionBeacon",Vector3.new(2,9,2),exitPositions[chapterId]+Vector3.new(0,6,0),Color3.fromRGB(80,205,145),Enum.Material.Neon)
    beacon.CanCollide=false
    local light=Instance.new("PointLight")
    light.Color=beacon.Color
    light.Brightness=1.5
    light.Range=24
    light.Parent=beacon
    folder:SetAttribute("CampaignChapter",chapterId)
    return true
end
return CampaignMapService
