-- Procedural low-poly city blockout for Zombie Survival.
local W=workspace
local old=W:FindFirstChild("ZombieCity"); if old then old:Destroy() end
local map=Instance.new("Folder"); map.Name="ZombieCity"; map.Parent=W
local function part(n,s,cf,c,m,parent)
 local p=Instance.new("Part"); p.Name=n; p.Size=s; p.CFrame=cf; p.Anchored=true; p.Color=c; p.Material=m or Enum.Material.Concrete; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent or map; return p
end
part("Ground",Vector3.new(360,2,360),CFrame.new(0,-1,0),Color3.fromRGB(65,68,65),Enum.Material.Asphalt)
part("Road",Vector3.new(34,.15,360),CFrame.new(0,.08,0),Color3.fromRGB(35,37,38),Enum.Material.Asphalt)
for z=-150,150,30 do part("LaneMark",Vector3.new(1,.2,13),CFrame.new(0,.18,z),Color3.fromRGB(220,205,140),Enum.Material.SmoothPlastic) end
local buildings={{-65,-65,48,34,48},{65,-65,48,44,48},{-65,65,48,38,48},{65,65,48,30,48},{-125,0,38,26,58},{125,0,38,36,58}}
for i,v in ipairs(buildings) do
 local x,z,sx,sy,sz=table.unpack(v); part("AbandonedBuilding"..i,Vector3.new(sx,sy,sz),CFrame.new(x,sy/2,z),Color3.fromRGB(85,82,78))
 for y=7,sy-4,9 do for wx=-sx/2+6,sx/2-5,12 do part("DarkWindow",Vector3.new(5,4,.25),CFrame.new(x+wx,y,z-sz/2-.14),Color3.fromRGB(24,31,35),Enum.Material.Glass) end end
end
for i=1,12 do local x=i%2==0 and -25 or 25; part("Barricade",Vector3.new(8,3,3),CFrame.new(x,1.5,-150+i*25),Color3.fromRGB(112,75,48),Enum.Material.Wood) end
local sp=Instance.new("Folder"); sp.Name="ZombieSpawnPoints"; sp.Parent=map
for i=1,8 do local a=math.rad((i-1)*45); local p=part("Spawn"..i,Vector3.new(2,1,2),CFrame.new(math.cos(a)*145,.5,math.sin(a)*145),Color3.new(1,0,0),Enum.Material.Neon,sp); p.Transparency=1; p.CanCollide=false end
local spawn=Instance.new("SpawnLocation"); spawn.Name="SurvivorSpawn"; spawn.Size=Vector3.new(12,1,12); spawn.CFrame=CFrame.new(0,1,0); spawn.Anchored=true; spawn.Neutral=true; spawn.Color=Color3.fromRGB(60,150,110); spawn.Parent=map
print("Zombie Survival city generated")
