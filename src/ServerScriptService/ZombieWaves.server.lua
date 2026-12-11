-- Lightweight server-owned blocky zombie wave AI.
local Players=game:GetService("Players"); local W=workspace
local folder=W:FindFirstChild("Zombies") or Instance.new("Folder"); folder.Name="Zombies"; folder.Parent=W
local function makeZombie(pos,wave)
 local m=Instance.new("Model"); m.Name="Walker"; m:SetAttribute("IsZombie",true)
 local root=Instance.new("Part"); root.Name="HumanoidRootPart"; root.Size=Vector3.new(2,2,1); root.Transparency=1; root.CanCollide=false; root.CFrame=CFrame.new(pos+Vector3.new(0,3,0)); root.Parent=m
 local torso=Instance.new("Part"); torso.Name="Torso"; torso.Size=Vector3.new(2,2,1); torso.Color=Color3.fromRGB(74,105,70); torso.CFrame=root.CFrame; torso.Parent=m
 local rw=Instance.new("WeldConstraint"); rw.Part0=root; rw.Part1=torso; rw.Parent=root
 local function limb(n,size,offset,color) local p=Instance.new("Part"); p.Name=n; p.Size=size; p.Color=color or torso.Color; p.CanCollide=false; p.CFrame=torso.CFrame*CFrame.new(offset); p.Parent=m; local w=Instance.new("WeldConstraint"); w.Part0=torso; w.Part1=p; w.Parent=p end
 limb("Head",Vector3.new(1.25,1.25,1.25),Vector3.new(0,1.65,0),Color3.fromRGB(103,132,82))
 limb("LeftArm",Vector3.new(.7,2,.7),Vector3.new(-1.35,0,0)); limb("RightArm",Vector3.new(.7,2,.7),Vector3.new(1.35,0,0))
 limb("LeftLeg",Vector3.new(.8,1.7,.8),Vector3.new(-.5,-1.75,0),Color3.fromRGB(52,60,49)); limb("RightLeg",Vector3.new(.8,1.7,.8),Vector3.new(.5,-1.75,0),Color3.fromRGB(52,60,49))
 local hum=Instance.new("Humanoid"); hum.MaxHealth=70+wave*12; hum.Health=hum.MaxHealth; hum.WalkSpeed=math.min(10+wave*.45,17); hum.DisplayName="Zombie"; hum.BreakJointsOnDeath=false; hum.Parent=m
 m.PrimaryPart=root; m.Parent=folder; pcall(function() root:SetNetworkOwner(nil) end)
 hum.Died:Connect(function() task.delay(2,function() if m.Parent then m:Destroy() end end) end)
 return m,hum
end
local function nearest(pos)
 local best,dist
 for _,p in ipairs(Players:GetPlayers()) do local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart"); if h and r and h.Health>0 then local d=(r.Position-pos).Magnitude; if not dist or d<dist then best={hum=h,root=r}; dist=d end end end
 return best,dist
end
local function runAI(m,h)
 task.spawn(function() local last=0; while m.Parent and h.Health>0 do local root=m.PrimaryPart; local t,d=root and nearest(root.Position); if t then h:MoveTo(t.root.Position); if d and d<4.5 and os.clock()-last>1.2 then last=os.clock(); t.hum:TakeDamage(12) end end; task.wait(.65) end end)
end
local waveValue=W:FindFirstChild("CurrentWave") or Instance.new("IntValue"); waveValue.Name="CurrentWave"; waveValue.Parent=W
task.wait(5); local wave=0
while true do
 wave+=1; waveValue.Value=wave
 local map=W:FindFirstChild("ZombieCity"); local sp=map and map:FindFirstChild("ZombieSpawnPoints"); local points=sp and sp:GetChildren() or {}; local count=math.min(4+wave*2,22)
 for i=1,count do
  local pos=#points>0 and points[(i-1)%#points+1].Position or Vector3.new(math.random(-100,100),2,math.random(-100,100))
  local m,h=makeZombie(pos,wave); runAI(m,h); task.wait(.35)
 end
 repeat task.wait(1) until #folder:GetChildren()==0
 task.wait(8)
end
