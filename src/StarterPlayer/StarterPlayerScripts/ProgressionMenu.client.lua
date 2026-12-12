-- ProgressionMenu.client.lua
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("ZombieRemotes")
local Progression=remotes:WaitForChild("Progression")
local Effects=remotes:WaitForChild("Effects")
local gui=Instance.new("ScreenGui"); gui.Name="ProgressionFieldDesk"; gui.ResetOnSpawn=false; gui.DisplayOrder=900; gui.Parent=player:WaitForChild("PlayerGui")
local function make(class,parent,props) local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o end
local open=make("TextButton",gui,{Text="FIELD DESK",Size=UDim2.fromOffset(116,38),Position=UDim2.new(1,-128,0,58),BackgroundColor3=Color3.fromRGB(65,75,55),TextColor3=Color3.fromRGB(235,220,185),Font=Enum.Font.Garamond,TextSize=18})
local panel=make("Frame",gui,{Size=UDim2.fromOffset(350,420),Position=UDim2.new(0.5,-175,0.5,-210),BackgroundColor3=Color3.fromRGB(28,33,28),Visible=false})
make("UIStroke",panel,{Color=Color3.fromRGB(155,130,85),Thickness=2})
make("TextLabel",panel,{Size=UDim2.new(1,-48,0,34),Position=UDim2.fromOffset(10,5),BackgroundTransparency=1,Text="FIELD PROGRESSION DESK",TextColor3=Color3.fromRGB(225,210,175),Font=Enum.Font.Garamond,TextSize=23,TextXAlignment=Enum.TextXAlignment.Left})
local close=make("TextButton",panel,{Size=UDim2.fromOffset(30,28),Position=UDim2.new(1,-38,0,7),Text="X",BackgroundColor3=Color3.fromRGB(105,55,45),TextColor3=Color3.new(1,1,1)})
local balance=make("TextLabel",panel,{Size=UDim2.new(1,-20,0,22),Position=UDim2.fromOffset(10,40),BackgroundTransparency=1,Text="YELLOW 0 | BLUE 0",TextColor3=Color3.fromRGB(210,185,115),Font=Enum.Font.Garamond,TextSize=17,TextXAlignment=Enum.TextXAlignment.Left})
local tabs=make("Frame",panel,{Size=UDim2.new(1,-16,0,34),Position=UDim2.fromOffset(8,66),BackgroundTransparency=1})
local body=make("ScrollingFrame",panel,{Size=UDim2.new(1,-16,1,-138),Position=UDim2.fromOffset(8,104),BackgroundColor3=Color3.fromRGB(38,43,36),BorderSizePixel=0,ScrollBarThickness=6,CanvasSize=UDim2.new()})
local layout=make("UIListLayout",body,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() body.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+8) end)
local status=make("TextLabel",panel,{Size=UDim2.new(1,-20,0,24),Position=UDim2.new(0,10,1,-28),BackgroundTransparency=1,Text="",TextColor3=Color3.fromRGB(210,190,135),Font=Enum.Font.Garamond,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left})
local data=nil; local page="Perks"
local function clear() for _,v in ipairs(body:GetChildren()) do if v:IsA("GuiObject") and v~=layout then v:Destroy() end end end
local function row(text,action,height) local b=make("TextButton",body,{Size=UDim2.new(1,-8,0,height or 48),BackgroundColor3=Color3.fromRGB(57,66,51),TextColor3=Color3.fromRGB(235,222,190),Font=Enum.Font.Garamond,TextSize=16,TextWrapped=true,Text=text}); b.Activated:Connect(action) end
local function render()
 clear(); if not data then return end
 balance.Text="YELLOW "..tostring(data.coins or 0).." | BLUE "..tostring(data.blueCoins or 0).." | "..tostring(data.class or "Assault").." LV."..tostring(data.classLevel or 1)
 if page=="Perks" then
  for _,p in ipairs((data.catalogue.ClassPerks or {})[data.class] or {}) do local owned=data.classPerks and data.classPerks[data.class] and data.classPerks[data.class][p.Id]; row(p.Name.." • LV."..p.Level.."\n"..p.Description.." | "..(owned and "UNLOCKED" or "UNLOCK"),function() if not owned then Progression:FireServer("UnlockPerk",p.Id) end end) end
 elseif page=="Attachments" then
  local weapon=data.weapon or "Rifle"
  for id,a in pairs(data.catalogue.Attachments or {}) do local owned=data.attachments and data.attachments[weapon] and data.attachments[weapon][id]; local equipped=data.equippedAttachments and data.equippedAttachments[weapon] and data.equippedAttachments[weapon][id]; row(weapon.." • "..a.Name.." | "..(equipped and "EQUIPPED" or owned and "OWNED - TAP TO TOGGLE" or tostring(a.Cost).." COINS"),function() Progression:FireServer(owned and "EquipAttachment" or "BuyAttachment",weapon,id) end) end
 elseif page=="Upgrades" then
  local weapon=data.weapon or "Rifle"
  for id,u in pairs(data.catalogue.WeaponUpgrades or {}) do local level=data.weaponUpgrades and data.weaponUpgrades[weapon] and data.weaponUpgrades[weapon][id] or 0; row(weapon.." • "..u.Name.." LV."..level.."/"..u.Max.." | "..(level>=u.Max and "MAX" or tostring(u.BaseCost*(level+1)).." COINS"),function() if level<u.Max then Progression:FireServer("UpgradeWeapon",weapon,id) end end) end
 elseif page=="Skins" then
  for id,skin in pairs(data.catalogue.Skins or {}) do local owned=data.ownedSkins and data.ownedSkins[id]; row(skin.Name.." | "..(data.equippedSkin==id and "EQUIPPED" or owned and "EQUIP" or tostring(skin.Cost).." COINS"),function() Progression:FireServer(owned and "EquipSkin" or "BuySkin",id) end) end
 elseif page=="Challenges" then
  for id,c in pairs(data.catalogue.Challenges or {}) do row(c.Name.." • +"..c.Reward.." BLUE COINS\n"..c.Description.."\nSELECT CHALLENGE",function() Progression:FireServer("StartChallenge",id) end) end
 elseif page=="Campaign" then
  local campaign=data.campaign or {chapters={}}
  for _,chapter in ipairs(campaign.chapters or {}) do
   local state=chapter.Completed and "COMPLETED" or not chapter.Unlocked and "LOCKED" or chapter.Id==campaign.activeChapter and "ACTIVE" or "SELECT"
   local summary=chapter.Name.." • "..state.."\\n"..chapter.Subtitle.." | "..chapter.RecommendedMap
   local objective="KILLS "..tostring(chapter.ProgressKills).."/"..tostring(chapter.Kills).." • WAVES "..tostring(chapter.ProgressWaves).."/"..tostring(chapter.Waves).." • +"..tostring(chapter.Reward).." COINS"
   row(summary.."\\n"..chapter.Description.."\\n"..objective,function()
    if chapter.Unlocked and not chapter.Completed and chapter.Id~=campaign.activeChapter then
     Progression:FireServer("SelectCampaignChapter",chapter.Id)
    end
   end,92)
  end
 elseif page=="Companions" then
  local catalogue=data.catalogue.Companions or {}
  for id,c in pairs(catalogue) do
   local owned=data.ownedCompanions and data.ownedCompanions[id]==true
   local equipped=data.equippedCompanion==id
   local action=equipped and "EQUIPPED" or owned and "EQUIP" or ("UNLOCK • "..tostring(c.Cost).." COINS")
   row(c.Name.." • "..action.."\n"..c.Description,function()
    if equipped then return end
    Progression:FireServer(owned and "EquipCompanion" or "BuyCompanion",id)
   end)
  end
  if data.equippedCompanion then row("RETURN K9 TO KENNEL\nUnequip your active companion",function() Progression:FireServer("UnequipCompanion") end) end
 end
end
local tabNames={"Perks","Attachments","Upgrades","Skins","Challenges","Campaign","Companions"}
for i,name in ipairs(tabNames) do
 local b=make("TextButton",tabs,{Size=UDim2.new(1/#tabNames,-3,1,0),Position=UDim2.new((i-1)/#tabNames,0,0,0),BackgroundColor3=Color3.fromRGB(70,77,59),TextColor3=Color3.fromRGB(235,220,185),Font=Enum.Font.Garamond,TextSize=9,Text=(name=="Campaign" and "STORY" or name=="Companions" and "PETS" or name=="Attachments" and "ATTACH" or name=="Challenges" and "CHALL" or name=="Upgrades" and "UPGR" or name)})
 b.Activated:Connect(function() page=name; render() end)
end
open.Activated:Connect(function() panel.Visible=not panel.Visible; if panel.Visible then Progression:FireServer("Get") end end)
close.Activated:Connect(function() panel.Visible=false end)
Progression.OnClientEvent:Connect(function(p)
 if type(p)~="table" then return end
 if p.profile then data=p; render()
 elseif p.campaign and data then data.campaign=p.campaign; render() end
 if p.message then status.Text=p.message end
end)
Effects.OnClientEvent:Connect(function(p) if type(p)~="table" or p.kind~="hitmarker" then return end; local m=make("TextLabel",gui,{BackgroundTransparency=1,Size=UDim2.fromOffset(42,42),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Text=p.killed and "X" or p.headshot and "+" or "x",TextColor3=p.killed and Color3.fromRGB(235,90,65) or Color3.fromRGB(245,235,205),Font=Enum.Font.GothamBlack,TextSize=28}); task.delay(0.16,function() if m.Parent then m:Destroy() end end) end)
