-- CampaignCutscene.client.lua
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("ZombieRemotes"):WaitForChild("CampaignScene")
local chapters={
 [1]={title="DEAD CITY",subtitle="The First Signal",line="A faint emergency signal is coming from the ruins."},
 [2]={title="LAST CHECKPOINT",subtitle="Hold the Line",line="The military perimeter is falling. Secure the gate."},
 [3]={title="SILENT HOSPITAL",subtitle="No One Left Behind",line="Search the silent wards for survivors and supplies."},
 [4]={title="FINAL EXTRACTION",subtitle="Last Flight Out",line="The evacuation window is closing. Hold the landing zone."},
}
local busy=false
local function play(chapter)
 if busy then return end
 busy=true
 local info=chapters[math.clamp(tonumber(chapter) or 1,1,4)]
 local camera=workspace.CurrentCamera
 if not camera then busy=false return end
 local oldType,oldSubject=camera.CameraType,camera.CameraSubject
 local blur=Instance.new("BlurEffect"); blur.Size=0; blur.Parent=Lighting
 local gui=Instance.new("ScreenGui"); gui.Name="CampaignCinematic"; gui.IgnoreGuiInset=true; gui.DisplayOrder=10000; gui.Parent=player:WaitForChild("PlayerGui")
 local shade=Instance.new("Frame"); shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.new(0,0,0); shade.BackgroundTransparency=0.12; shade.Parent=gui
 local title=Instance.new("TextLabel"); title.BackgroundTransparency=1; title.Size=UDim2.new(1,-40,0,54); title.Position=UDim2.new(0,20,0.34,0); title.Font=Enum.Font.Garamond; title.Text=info.title; title.TextColor3=Color3.fromRGB(224,207,164); title.TextScaled=true; title.Parent=shade
 local subtitle=Instance.new("TextLabel"); subtitle.BackgroundTransparency=1; subtitle.Size=UDim2.new(1,-40,0,34); subtitle.Position=UDim2.new(0,20,0.47,0); subtitle.Font=Enum.Font.Garamond; subtitle.Text=info.subtitle; subtitle.TextColor3=Color3.fromRGB(220,220,205); subtitle.TextScaled=true; subtitle.Parent=shade
 local line=Instance.new("TextLabel"); line.BackgroundTransparency=1; line.Size=UDim2.new(1,-50,0,50); line.Position=UDim2.new(0,25,0.56,0); line.Font=Enum.Font.Gotham; line.Text=info.line; line.TextColor3=Color3.fromRGB(210,210,200); line.TextWrapped=true; line.TextSize=17; line.Parent=shade
 local skip=Instance.new("TextButton"); skip.Size=UDim2.fromOffset(100,34); skip.Position=UDim2.new(1,-116,1,-52); skip.BackgroundColor3=Color3.fromRGB(65,70,61); skip.TextColor3=Color3.new(1,1,1); skip.Text="SKIP  ›"; skip.Font=Enum.Font.GothamBold; skip.TextSize=14; skip.Parent=shade
 local done=false
 local function finish()
  if done then return end; done=true
  camera.CameraType=oldType; camera.CameraSubject=oldSubject
  if gui.Parent then gui:Destroy() end
  if blur.Parent then blur:Destroy() end
  busy=false
 end
 skip.Activated:Connect(finish)
 TweenService:Create(blur,TweenInfo.new(0.35),{Size=8}):Play()
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if root then
  camera.CameraType=Enum.CameraType.Scriptable
  local from=root.CFrame*CFrame.new(0,5,15)
  local to=root.CFrame*CFrame.new(10,7,9)
  camera.CFrame=from
  TweenService:Create(camera,TweenInfo.new(3.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=to}):Play()
 end
 task.wait(3.7)
 if not done then finish() end
end
remote.OnClientEvent:Connect(function(payload)
 if type(payload)=="table" and payload.phase=="intro" then task.spawn(play,payload.chapter) end
end)
