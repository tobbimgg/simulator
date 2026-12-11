-- Mobile HUD; Roblox default camera and movement provide third-person controls.
local Players=game:GetService("Players"); local RS=game:GetService("ReplicatedStorage"); local UIS=game:GetService("UserInputService"); local W=workspace
local player=Players.LocalPlayer; local fire=RS:WaitForChild("CombatFire"); local reload=RS:WaitForChild("CombatReload"); local update=RS:WaitForChild("CombatUpdate")
local gui=Instance.new("ScreenGui"); gui.Name="ZombieCombatHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function label(n,t,size,pos)
 local x=Instance.new("TextLabel"); x.Name=n; x.Text=t; x.Size=size; x.Position=pos; x.BackgroundColor3=Color3.fromRGB(18,23,28); x.BackgroundTransparency=.2; x.TextColor3=Color3.new(1,1,1); x.Font=Enum.Font.GothamBold; x.TextScaled=true; x.Parent=gui; local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=x; return x
end
local function button(n,t,size,pos,color)
 local x=Instance.new("TextButton"); x.Name=n; x.Text=t; x.Size=size; x.Position=pos; x.BackgroundColor3=color; x.TextColor3=Color3.new(1,1,1); x.Font=Enum.Font.GothamBlack; x.TextScaled=true; x.Parent=gui; local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,18); c.Parent=x; return x
end
local ammo=label("Ammo","12 / 72",UDim2.fromOffset(150,42),UDim2.new(1,-165,1,-62))
local wave=label("Wave","WAVE 1",UDim2.fromOffset(130,38),UDim2.new(0,14,0,14))
local hint=label("Hint","SURVIVE THE HORDE",UDim2.fromOffset(220,32),UDim2.new(.5,-110,0,14))
local shoot=button("FireButton","FIRE",UDim2.fromOffset(104,104),UDim2.new(1,-125,1,-190),Color3.fromRGB(180,55,48))
local reloadBtn=button("ReloadButton","RELOAD",UDim2.fromOffset(92,48),UDim2.new(1,-115,1,-78),Color3.fromRGB(55,105,155))
local cross=label("Crosshair","+",UDim2.fromOffset(32,32),UDim2.new(.5,-16,.5,-16)); cross.BackgroundTransparency=1
local function fireNow() local cam=W.CurrentCamera; if cam then local v=cam.ViewportSize; fire:FireServer(cam:ViewportPointToRay(v.X/2,v.Y/2).Direction) end end
shoot.Activated:Connect(fireNow); reloadBtn.Activated:Connect(function() reload:FireServer() end)
UIS.InputBegan:Connect(function(input,processed) if processed then return end; if input.UserInputType==Enum.UserInputType.MouseButton1 then fireNow() elseif input.KeyCode==Enum.KeyCode.R then reload:FireServer() end end)
update.OnClientEvent:Connect(function(a,r,msg) ammo.Text=tostring(a).." / "..tostring(r); if msg and msg~="" then hint.Text=string.upper(msg); task.delay(1.8,function() if hint.Parent then hint.Text="SURVIVE THE HORDE" end end) end end)
local current=W:WaitForChild("CurrentWave",30); if current then local function refresh() wave.Text="WAVE "..current.Value end; refresh(); current:GetPropertyChangedSignal("Value"):Connect(refresh) end
