-- ZombieAIService.lua
-- Server-side zombie targeting, movement and attack behavior.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ZombieAIService = {}

function ZombieAIService.Start(model, humanoid, root, zombieType, variant, config, botsFolder, getDifficulty)
    local generation=model:GetAttribute("PoolGeneration") or 0
    task.spawn(function()
        local lastAttack = 0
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
                    humanoid:MoveTo(targetRoot.Position)
                    local attackDistance = zombieType == "Exploder"
                        and config.ExploderDetonateDistance or config.ZombieAttackDistance
                    if nearestDistance and nearestDistance <= attackDistance
                        and os.clock() - lastAttack >= config.ZombieAttackCooldown then
                        lastAttack = os.clock()
                        local difficulty = getDifficulty()
                        if zombieType == "Exploder" then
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
                                    victimHumanoid:TakeDamage(config.ExploderDamage * difficulty.DamageMultiplier)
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
