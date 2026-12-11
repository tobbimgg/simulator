-- ZombieAIService.lua
-- Server-side zombie targeting, movement and attack behavior.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ZombieAIService = {}

function ZombieAIService.Start(model, humanoid, root, zombieType, variant, config, botsFolder, getDifficulty, onScream)
    local generation=model:GetAttribute("PoolGeneration") or 0
    task.spawn(function()
        local lastAttack = 0
        local lastMoveCommand = 0
        -- Each zombie gets a stable lateral lane offset so a horde fans out
        -- instead of stacking into one straight line behind the target.
        local lateralJitter = math.random(-45,45) / 10
        local forwardJitter = math.random(-20,20) / 10
        while model.Parent and humanoid.Health > 0 and model:GetAttribute("PoolGeneration")==generation do
            local nearest, nearestDistance

            for _, player in ipairs(Players:GetPlayers()) do
                if player:GetAttribute("InLobby") ~= true then
                    local character = player.Character
                    local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                    local targetHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                        local distance = (targetRoot.Position - root.Position).Magnitude
                        if not nearestDistance or distance < nearestDistance then
                            nearest, nearestDistance = player, distance
                        end
                    end
                end
            end

            for _, bot in ipairs(botsFolder:GetChildren()) do
                local targetRoot = bot:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = bot:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                    local distance = (targetRoot.Position - root.Position).Magnitude
                    if not nearestDistance or distance < nearestDistance then
                        nearest, nearestDistance = bot, distance
                    end
                end
            end

            if nearest then
                local targetCharacter = nearest:IsA("Player") and nearest.Character or nearest
                local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid then
                    local now = os.clock()
                    local difficulty = getDifficulty()
                    local distance = nearestDistance or math.huge
                    local attackDistance = (zombieType == "Exploder" or zombieType == "Bomber")
                        and config.ExploderDetonateDistance or config.ZombieAttackDistance
                    if zombieType == "Charger" and distance > 7 and distance < 38 then
                        humanoid.WalkSpeed = 25
                    else
                        humanoid.WalkSpeed = variant.WalkSpeed
                    end
                    -- Refresh the destination periodically, not every AI tick,
                    -- to keep the offset stable and avoid erratic steering.
                    if now - lastMoveCommand >= 1.6 then
                        lastMoveCommand = now
                        local flatDirection = Vector3.new(targetRoot.Position.X-root.Position.X,0,targetRoot.Position.Z-root.Position.Z)
                        if flatDirection.Magnitude > 0.1 then
                            local forward = flatDirection.Unit
                            local right = Vector3.new(-forward.Z,0,forward.X)
                            local jitteredWaypoint = targetRoot.Position
                                + right*lateralJitter + forward*forwardJitter
                            humanoid:MoveTo(jitteredWaypoint)
                        else
                            humanoid:MoveTo(targetRoot.Position)
                        end
                    end
                    if zombieType == "Stalker" and distance > 9 and distance < 28 and now-lastAttack >= 4 then
                        lastAttack = now
                        root.AssemblyLinearVelocity = (targetRoot.Position-root.Position).Unit*48 + Vector3.new(0,22,0)
                    elseif zombieType == "Spitter" and distance > 12 and distance < 58 and now-lastAttack >= 4 then
                        lastAttack = now
                        targetHumanoid:TakeDamage(18*difficulty.DamageMultiplier)
                        local acid = Instance.new("Part")
                        acid.Name="AcidSplash"; acid.Shape=Enum.PartType.Ball; acid.Size=Vector3.new(2,2,2)
                        acid.Material=Enum.Material.Neon; acid.Color=Color3.fromRGB(160,205,55)
                        acid.Anchored=true; acid.CanCollide=false; acid.Position=targetRoot.Position; acid.Parent=Workspace
                        Debris:AddItem(acid,0.5)
                    elseif zombieType == "Screamer" and distance < 100 and now-lastAttack >= 14 then
                        lastAttack = now
                        if onScream then onScream(root.Position) end
                    end
                    if distance <= attackDistance
                        and now - lastAttack >= (config.ZombieAttackCooldown or 1.25) then
                        lastAttack = now
                        if zombieType == "Exploder" or zombieType == "Bomber" then
                            local blast = Instance.new("Part")
                            blast.Name = "ExploderBlast"
                            blast.Shape = Enum.PartType.Ball
                            blast.Size = Vector3.new(1, 1, 1)
                            blast.CFrame = root.CFrame
                            blast.Anchored = true
                            blast.CanCollide = false
                            blast.Material = Enum.Material.Neon
                            blast.Color = Color3.fromRGB(255, 95, 25)
                            blast.Transparency = 0.25
                            blast.Parent = Workspace
                            TweenService:Create(blast, TweenInfo.new(0.25), {
                                Size = Vector3.new(config.ExploderRadius * 2, config.ExploderRadius * 2, config.ExploderRadius * 2),
                                Transparency = 1,
                            }):Play()
                            Debris:AddItem(blast, 0.35)

                            for _, victim in ipairs(Players:GetPlayers()) do
                                local victimCharacter = victim.Character
                                local victimRoot = victimCharacter and victimCharacter:FindFirstChild("HumanoidRootPart")
                                local victimHumanoid = victimCharacter and victimCharacter:FindFirstChildOfClass("Humanoid")
                                if victim:GetAttribute("InLobby") ~= true and victimRoot and victimHumanoid
                                    and victimHumanoid.Health > 0
                                    and (victimRoot.Position - root.Position).Magnitude <= config.ExploderRadius then
                                    victimHumanoid:TakeDamage((zombieType == "Bomber" and 75 or config.ExploderDamage) * difficulty.DamageMultiplier)
                                    if zombieType == "Charger" then
                                        victimRoot.AssemblyLinearVelocity = root.CFrame.LookVector*58 + Vector3.new(0,26,0)
                                    end
                                end
                            end
                            humanoid.Health = 0
                        else
                            local reduction = 1
                            if nearest:IsA("Player") then
                                reduction = (nearest:GetAttribute("DamageReductionUntil") or 0) > os.clock() and 0.55 or 1
                            end
                            targetHumanoid:TakeDamage( (variant.Damage or config.ZombieDamage)
                                * difficulty.DamageMultiplier * reduction)
                            if zombieType == "Charger" then
                                targetRoot.AssemblyLinearVelocity = root.CFrame.LookVector*58 + Vector3.new(0,26,0)
                            end
                        end
                    end
                end
            end
            task.wait(config.ZombieThinkInterval or 0.8)
        end
    end)
end

function ZombieAIService.Stop(model)
    if model and model.Parent then
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:Move(Vector3.zero) end
    end
end

return ZombieAIService
