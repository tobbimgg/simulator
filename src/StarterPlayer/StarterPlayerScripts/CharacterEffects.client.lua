-- CharacterEffects.client.lua
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local function attach(character)
 local humanoid=character:WaitForChild("Humanoid",10)
 local root=character:WaitForChild("HumanoidRootPart",10)
 if not humanoid or not root then return end
 local aura=Instance.new("Highlight"); aura.Name="SurvivorDamageFlash"; aura.FillColor=Color3.fromRGB(180,65,48); aura.OutlineColor=Color3.fromRGB(235,170,120); aura.FillTransparency=1; aura.OutlineTransparency=1; aura.Parent=character
 local lastHealth=humanoid.Health
 humanoid.HealthChanged:Connect(function(health)
  if health<lastHealth then
   aura.FillTransparency=0.68; aura.OutlineTransparency=0.12
   TweenService:Create(aura,TweenInfo.new(0.42),{FillTransparency=1,OutlineTransparency=1}):Play()
  elseif health>lastHealth then
   local pulse=Instance.new("Highlight"); pulse.Name="HealPulse"; pulse.FillColor=Color3.fromRGB(75,205,130); pulse.OutlineColor=pulse.FillColor; pulse.FillTransparency=0.78; pulse.OutlineTransparency=0.25; pulse.Parent=character
   task.delay(0.55,function() if pulse.Parent then pulse:Destroy() end end)
  end
  lastHealth=health
 end)
 local attachment=Instance.new("Attachment"); attachment.Name="SprintTrailAttachment"; attachment.Position=Vector3.new(0,-1.2,0); attachment.Parent=root
 local emitter=Instance.new("ParticleEmitter"); emitter.Name="SprintDust"; emitter.Texture="rbxasset://textures/particles/smoke_main.dds"; emitter.Rate=0; emitter.Lifetime=NumberRange.new(0.18,0.32); emitter.Speed=NumberRange.new(1,2); emitter.SpreadAngle=Vector2.new(25,25); emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),NumberSequenceKeypoint.new(1,0)}); emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(1,1)}); emitter.Parent=attachment
 humanoid.Running:Connect(function(speed)
  emitter.Rate=speed>18 and 7 or 0
 end)
end
if player.Character then task.spawn(attach,player.Character) end
player.CharacterAdded:Connect(attach)
