local Players=game:GetService("Players")
Players.PlayerAdded:Connect(function(p)
 local stats=Instance.new("Folder"); stats.Name="leaderstats"; stats.Parent=p
 for _,n in ipairs({"Coins","Kills"}) do local v=Instance.new("IntValue"); v.Name=n; v.Value=0; v.Parent=stats end
 p.CharacterAdded:Connect(function(c) local h=c:WaitForChild("Humanoid",10); if h then h.MaxHealth=100; h.Health=100 end end)
end)
