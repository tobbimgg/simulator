-- Server validates fire rate, ammo, origin, and hit damage.
local Players=game:GetService("Players"); local RS=game:GetService("ReplicatedStorage"); local Debris=game:GetService("Debris")
local function getRemote(n) local r=RS:FindFirstChild(n); if not r then r=Instance.new("RemoteEvent"); r.Name=n; r.Parent=RS end; return r end
local fire=getRemote("CombatFire"); local reload=getRemote("CombatReload"); local update=getRemote("CombatUpdate")
local MAG,RESERVE,DAMAGE,RANGE,DELAY,RELOAD=12,72,34,260,.24,1.65
local states={}
local function send(p,msg) local s=states[p]; if s then update:FireClient(p,s.ammo,s.reserve,msg or "") end end
Players.PlayerAdded:Connect(function(p) states[p]={ammo=MAG,reserve=RESERVE,last=0,reloading=false}; p:SetAttribute("Kills",0); task.defer(send,p,"Ready") end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
reload.OnServerEvent:Connect(function(p)
 local s=states[p]; if not s or s.reloading or s.ammo>=MAG or s.reserve<=0 then return end
 s.reloading=true; send(p,"Reloading")
 task.delay(RELOAD,function() if not p.Parent or states[p]~=s then return end; local n=math.min(MAG-s.ammo,s.reserve); s.ammo+=n; s.reserve-=n; s.reloading=false; send(p,"Loaded") end)
end)
fire.OnServerEvent:Connect(function(p,dir)
 local s=states[p]; if not s or s.reloading or typeof(dir)~="Vector3" or dir.Magnitude<.9 then return end
 local now=os.clock(); if now-s.last<DELAY or s.ammo<=0 then if s.ammo<=0 then send(p,"Press reload") end; return end
 local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local head=c and c:FindFirstChild("Head"); if not h or h.Health<=0 or not head then return end
 s.last=now; s.ammo-=1; send(p)
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={c}; params.IgnoreWater=true
 local origin=head.Position; local result=workspace:Raycast(origin,dir.Unit*RANGE,params); local hit=origin+dir.Unit*RANGE
 if result then
  hit=result.Position; local model=result.Instance:FindFirstAncestorOfClass("Model"); local target=model and model:FindFirstChildOfClass("Humanoid")
  if target and model:GetAttribute("IsZombie")==true and target.Health>0 then
   local before=target.Health; target:TakeDamage(DAMAGE)
   if before>0 and target.Health<=0 then local st=p:FindFirstChild("leaderstats"); if st then st.Kills.Value+=1; st.Coins.Value+=10 end end
  end
 end
 local d=(hit-origin).Magnitude; local tracer=Instance.new("Part"); tracer.Name="Tracer"; tracer.Anchored=true; tracer.CanCollide=false; tracer.Material=Enum.Material.Neon; tracer.Color=Color3.fromRGB(255,220,120); tracer.Size=Vector3.new(.05,.05,d); tracer.CFrame=CFrame.lookAt(origin,hit)*CFrame.new(0,0,-d/2); tracer.Parent=workspace; Debris:AddItem(tracer,.055)
end)
