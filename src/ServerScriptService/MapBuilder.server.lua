-- Zombie Survival: lightweight procedural city blockout.
local Workspace = game:GetService("Workspace")
local old = Workspace:FindFirstChild("ZombieCity")
if old then old:Destroy() end

local map = Instance.new("Folder")
map.Name = "ZombieCity"
map.Parent = Workspace

local function makePart(name, size, cf, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.Concrete
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or map
    return p
end

makePart("Ground", Vector3.new(360, 2, 360), CFrame.new(0, -1, 0), Color3.fromRGB(62, 66, 63), Enum.Material.Asphalt)
makePart("MainRoad", Vector3.new(34, 0.15, 360), CFrame.new(0, 0.08, 0), Color3.fromRGB(35, 37, 38), Enum.Material.Asphalt)
for z = -150, 150, 30 do
    makePart("RoadMarking", Vector3.new(1, 0.2, 13), CFrame.new(0, 0.18, z), Color3.fromRGB(220, 205, 140), Enum.Material.SmoothPlastic)
end

local buildings = {
    {Vector3.new(-65, 0, -65), Vector3.new(48, 34, 48)},
    {Vector3.new(65, 0, -65), Vector3.new(48, 44, 48)},
    {Vector3.new(-65, 0, 65), Vector3.new(48, 38, 48)},
    {Vector3.new(65, 0, 65), Vector3.new(48, 30, 48)},
    {Vector3.new(-125, 0, 0), Vector3.new(38, 26, 58)},
    {Vector3.new(125, 0, 0), Vector3.new(38, 36, 58)},
}
for i, item in ipairs(buildings) do
    local pos, size = item[1], item[2]
    makePart("AbandonedBuilding_" .. i, size, CFrame.new(pos.X, size.Y/2, pos.Z), Color3.fromRGB(83 + (i%3)*8, 82, 78), Enum.Material.Concrete)
    for y = 7, size.Y - 4, 9 do
        for x = -size.X/2 + 6, size.X/2 - 5, 12 do
            makePart("DarkWindow", Vector3.new(5, 4, 0.25), CFrame.new(pos.X+x, y, pos.Z-size.Z/2-0.14), Color3.fromRGB(24, 31, 35), Enum.Material.Glass)
        end
    end
end

for i = 1, 12 do
    local x = (i % 2 == 0) and -25 or 25
    local z = -150 + i * 25
    makePart("RoadBarricade", Vector3.new(8, 3, 3), CFrame.new(x, 1.5, z), Color3.fromRGB(112, 75, 48), Enum.Material.Wood)
end

local spawnFolder = Instance.new("Folder")
spawnFolder.Name = "ZombieSpawnPoints"
spawnFolder.Parent = map
for i = 1, 8 do
    local angle = math.rad((i-1) * 45)
    local marker = makePart("Spawn_" .. i, Vector3.new(2, 1, 2), CFrame.new(math.cos(angle)*145, 0.5, math.sin(angle)*145), Color3.fromRGB(255, 0, 0), Enum.Material.Neon, spawnFolder)
    marker.Transparency = 1
    marker.CanCollide = false
end

local playerSpawn = Instance.new("SpawnLocation")
playerSpawn.Name = "SurvivorSpawn"
playerSpawn.Size = Vector3.new(12, 1, 12)
playerSpawn.CFrame = CFrame.new(0, 1, 0)
playerSpawn.Anchored = true
playerSpawn.Neutral = true
playerSpawn.Transparency = 0.35
playerSpawn.Color = Color3.fromRGB(60, 150, 110)
playerSpawn.Parent = map

print("Zombie Survival city blockout generated.")
