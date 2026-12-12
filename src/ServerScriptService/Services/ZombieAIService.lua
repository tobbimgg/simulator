-- ZombieAIService.lua
-- Server-side zombie targeting, movement and attack behavior.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local ZombieSensesService = require(script.Parent:WaitForChild("ZombieSensesService"))

local ZombieAIService = {}
local activePathComputes = 0

-- Shared short-lived target snapshot: every zombie reuses the same survivor
-- lookup instead of independently walking Players and the bot folder.
local targetCache = {}
local targetCacheExpires = 0
local TARGET_CACHE_INTERVAL = 0.3

local function getNearestTarget(zombieRoot, botsFolder)
    local now = os.clock()
    if now >= targetCacheExpires then
        local refreshed = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player:GetAttribute("InLobby") ~= true then
                local character = player.Character
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = character and character:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                    table.insert(refreshed, {
                        subject = player,
                        character = character,
                        root = targetRoot,
                        humanoid = targetHumanoid,
                        isPlayer = true,
                    })
                end
            end
        end
        for _, bot in ipairs(botsFolder:GetChildren()) do
            local targetRoot = bot:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = bot:FindFirstChildOfClass("Humanoid")
            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                table.insert(refreshed, {
                    subject = bot,
                    character = bot,
                    root = targetRoot,
                    humanoid = targetHumanoid,
                    isPlayer = false,
                })
            end
        end
        targetCache = refreshed
        targetCacheExpires = now + TARGET_CACHE_INTERVAL
    end

    local nearest, nearestDistance, nearestRoot, nearestHumanoid
    for _, entry in ipairs(targetCache) do
        local validSubject = entry.subject.Parent ~= nil
        if entry.isPlayer then
            validSubject = validSubject
                and entry.subject:GetAttribute("InLobby") ~= true
                and entry.subject.Character == entry.character
        end
        if validSubject and entry.root.Parent and entry.humanoid.Parent and entry.humanoid.Health > 0 then
            local distance = (entry.root.Position - zombieRoot.Position).Magnitude
            if not nearestDistance or distance < nearestDistance then
                nearest = entry.subject
                nearestDistance = distance
                nearestRoot = entry.root
                nearestHumanoid = entry.humanoid
            end
        end
    end
    return nearest, nearestDistance, nearestRoot, nearestHumanoid
end

function ZombieAIService.Start(model, humanoid, root, zombieType, variant, config, botsFolder, getDifficulty, onScream, onDoorDamage)
    local generation=model:GetAttribute("PoolGeneration") or 0
    task.spawn(function()
        local lastAttack = 0
        local lastMoveCommand = 0
        local lastMoveGoal = nil
        local lastProgressPosition = root.Position
        local lastProgressAt = os.clock()
        local stuckRecoveryCount = 0
        -- Each zombie gets a stable lateral lane offset so a horde fans out
        -- instead of stacking into one straight line behind the target.
        local lateralJitter = math.random(-45,45) / 10
        local forwardJitter = math.random(-20,20) / 10
        local pathInterval = config.PathRecomputeInterval or 4.5
        local pathConcurrency = config.MaxConcurrentPathComputes or 6
        local nextPathAt = os.clock() + math.random() * pathInterval
        -- Spread initial AI wake-ups so a large horde does not scan targets on one frame.
        task.wait(math.random() * math.min(config.ZombieThinkInterval or 0.8, 1))
        local currentWaypoints, waypointIndex = nil, 0
        local currentPath, blockedConnection = nil, nil
        local lastPathGoal = nil
        -- Prevent this zombie from queuing overlapping ComputeAsync jobs.
        local pathBusy = false
        local function clearPath()
            if blockedConnection then blockedConnection:Disconnect(); blockedConnection=nil end
            currentPath=nil
            currentWaypoints=nil
            waypointIndex=0
        end
        -- A target usually remains in the same visibility state for a few frames.
        -- Cache per-zombie LOS briefly to avoid raycasting on every AI think tick.
        local lastVisibilityCheck = 0
        local lastVisibilityTarget = nil
        local lastVisibilityHumanoid = nil
        local cachedTargetVisible = false
        local VISIBILITY_CACHE_INTERVAL = 0.35
        local function canSeeTarget(targetRoot, targetHumanoid)
            if not targetRoot or not targetHumanoid or not targetHumanoid.Parent then return false end
            local now = os.clock()
            if targetRoot == lastVisibilityTarget and targetHumanoid == lastVisibilityHumanoid
                and now - lastVisibilityCheck < VISIBILITY_CACHE_INTERVAL then
                return cachedTargetVisible
            end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local excluded = {model}
            local zombiesFolder = Workspace:FindFirstChild("Zombies")
            if zombiesFolder then table.insert(excluded, zombiesFolder) end
            params.FilterDescendantsInstances = excluded
            params.IgnoreWater = true
            local origin = root.Position + Vector3.new(0, 1.5, 0)
            local direction = targetRoot.Position - origin
            local hit = Workspace:Raycast(origin, direction, params)
            cachedTargetVisible = not hit or hit.Instance:IsDescendantOf(targetHumanoid.Parent)
            lastVisibilityCheck = now
            lastVisibilityTarget = targetRoot
            lastVisibilityHumanoid = targetHumanoid
            return cachedTargetVisible
        end
        local function requestPath(goal)
            if pathBusy or activePathComputes >= pathConcurrency then return false end
            pathBusy = true
            activePathComputes += 1
            local startPosition = root.Position
            local generationAtRequest = generation
            task.spawn(function()
                local path
                local ok = pcall(function()
                    path = PathfindingService:CreatePath({
                        AgentRadius = 2,
                        AgentHeight = 5,
                        AgentCanJump = true,
                        AgentCanClimb = true,
                        WaypointSpacing = 6,
                        Costs = {ZombiePassThrough = 1},
                    })
                    path:ComputeAsync(startPosition, goal)
                end)
                activePathComputes = math.max(0, activePathComputes - 1)
                pathBusy = false
                if not ok or not path or path.Status ~= Enum.PathStatus.Success
                    or not model.Parent or humanoid.Health <= 0
                    or model:GetAttribute("PoolGeneration") ~= generationAtRequest then
                    return
                end
                if blockedConnection then blockedConnection:Disconnect(); blockedConnection=nil end
                currentPath = path
                currentWaypoints = path:GetWaypoints()
                waypointIndex = math.min(2, #currentWaypoints)
                lastPathGoal = goal
                blockedConnection = path.Blocked:Connect(function(blockedIndex)
                    if blockedIndex >= waypointIndex then
                        nextPathAt = 0
                    end
                end)
                if currentWaypoints[waypointIndex] then
                    if currentWaypoints[waypointIndex].Action == Enum.PathWaypointAction.Jump then
                        humanoid.Jump = true
                    end
                    humanoid:MoveTo(currentWaypoints[waypointIndex].Position)
                end
            end)
            return true
        end
        while model.Parent and humanoid.Health > 0 and model:GetAttribute("PoolGeneration")==generation do
            if model:GetAttribute("Dormant") == true then
                local _, nearbyDistance = getNearestTarget(root, botsFolder)
                local ambushNoise = ZombieSensesService.GetHeardNoise(root.Position)
                if (nearbyDistance and nearbyDistance <= 48) or ambushNoise then
                    model:SetAttribute("Dormant", false)
                else
                    task.wait(config.ZombieThinkInterval or 1)
                    continue
                end
            end

            local nearest, nearestDistance, targetRoot, targetHumanoid = getNearestTarget(root, botsFolder)
            local noisePosition, noiseDistance = ZombieSensesService.GetHeardNoise(root.Position)
            local chasingNoise = false
            if noisePosition and (not nearestDistance or noiseDistance + 25 < nearestDistance) then
                targetRoot = {Position = noisePosition}
                nearestDistance = noiseDistance
                nearest = nil
                targetHumanoid = nil
                chasingNoise = true
            end

            if targetRoot and (targetHumanoid or chasingNoise) then
                    local now = os.clock()
                    local difficulty = getDifficulty()
                    local distance = nearestDistance or math.huge
                    local targetVisible = targetHumanoid and canSeeTarget(targetRoot, targetHumanoid) or false
                    local attackDistance = (zombieType == "Exploder" or zombieType == "Bomber")
                        and config.ExploderDetonateDistance or config.ZombieAttackDistance
                    if zombieType == "Charger" and distance > 7 and distance < 38 then
                        humanoid.WalkSpeed = 25
                    else
                        humanoid.WalkSpeed = variant.WalkSpeed
                    end
                    local flatDirection = Vector3.new(targetRoot.Position.X-root.Position.X,0,targetRoot.Position.Z-root.Position.Z)
                    local forward = flatDirection.Magnitude > 0.1 and flatDirection.Unit or Vector3.new(0,0,-1)
                    local right = Vector3.new(-forward.Z,0,forward.X)
                    local jitteredGoal = targetRoot.Position + right*lateralJitter + forward*forwardJitter

                    if onDoorDamage then
                        local doorRayParams = RaycastParams.new()
                        doorRayParams.FilterType = Enum.RaycastFilterType.Exclude
                        doorRayParams.FilterDescendantsInstances = {model}
                        local obstruction = Workspace:Raycast(root.Position + Vector3.new(0,2,0),
                            targetRoot.Position - root.Position, doorRayParams)
                        if obstruction and obstruction.Instance:GetAttribute("ZombieBreakableDoor") == true then
                            onDoorDamage(obstruction.Instance, zombieType)
                        end
                    end

                    -- Detect stalled Humanoids and force a fresh route or a short side-step.
                    -- This prevents zombies from endlessly pushing into corners and door frames.
                    local movedSinceCheck = (root.Position - lastProgressPosition).Magnitude
                    if movedSinceCheck >= 1.2 then
                        lastProgressPosition = root.Position
                        lastProgressAt = now
                    end
                    local recoveringFromStuck = false
                    if distance > 6 and now - lastProgressAt >= 4.5 then
                        recoveringFromStuck = true
                        stuckRecoveryCount += 1
                        lastProgressPosition = root.Position
                        lastProgressAt = now
                        clearPath()
                        nextPathAt = 0
                        humanoid.Jump = true
                        if stuckRecoveryCount % 2 == 1 then
                            if not requestPath(jitteredGoal) then
                                local sideStep = right * (stuckRecoveryCount % 4 == 1 and 9 or -9)
                                humanoid:MoveTo(root.Position + sideStep + forward * 5)
                            end
                        else
                            local sideStep = right * (stuckRecoveryCount % 4 == 0 and -9 or 9)
                            humanoid:MoveTo(root.Position + sideStep + forward * 5)
                        end
                        lastMoveCommand = now
                    end

                    -- Close-range pursuit uses direct movement. Expensive path computation
                    -- is reserved for distant/obstructed pursuit, where it adds real value.
                    if not recoveringFromStuck and distance <= 18 then
                        if currentWaypoints then clearPath() end
                        -- Reissue only when the goal meaningfully changes or the
                        -- previous MoveTo needs a periodic refresh.
                        if not lastMoveGoal or (jitteredGoal-lastMoveGoal).Magnitude >= 2.5
                            or now-lastMoveCommand >= 3.5 then
                            lastMoveCommand = now
                            lastMoveGoal = jitteredGoal
                            humanoid:MoveTo(jitteredGoal)
                        end
                    elseif not recoveringFromStuck then
                        -- Follow waypoints without issuing MoveTo every AI tick.
                        if currentWaypoints and currentWaypoints[waypointIndex] then
                            local waypoint = currentWaypoints[waypointIndex]
                            if (root.Position-waypoint.Position).Magnitude <= 3.5 then
                                waypointIndex += 1
                                waypoint = currentWaypoints[waypointIndex]
                                if waypoint then
                                    if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                                    lastMoveGoal = waypoint.Position
                                    lastMoveCommand = now
                                    humanoid:MoveTo(waypoint.Position)
                                end
                            end
                        end
                        if now >= nextPathAt and activePathComputes < pathConcurrency then
                            nextPathAt = now + pathInterval
                            lastMoveCommand = now
                            lastMoveGoal = jitteredGoal
                            if not requestPath(jitteredGoal) then
                                humanoid:MoveTo(jitteredGoal)
                            end
                        elseif (not currentWaypoints or not currentWaypoints[waypointIndex]) and now-lastMoveCommand >= 1.6 then
                            lastMoveCommand = now
                            lastMoveGoal = jitteredGoal
                            -- Safe fallback if no valid path can be computed or a path ends.
                            humanoid:MoveTo(jitteredGoal)
                        end
                    end
                    if targetHumanoid and targetVisible and zombieType == "Stalker" and distance > 9 and distance < 28 and now-lastAttack >= 4 then
                        lastAttack = now
                        root.AssemblyLinearVelocity = (targetRoot.Position-root.Position).Unit*48 + Vector3.new(0,22,0)
                    elseif targetHumanoid and targetVisible and zombieType == "Spitter" and distance > 12 and distance < 58 and now-lastAttack >= 4 then
                        lastAttack = now
                        targetHumanoid:TakeDamage(18*difficulty.DamageMultiplier)
                        local acid = Instance.new("Part")
                        acid.Name="AcidSplash"; acid.Shape=Enum.PartType.Ball; acid.Size=Vector3.new(2,2,2)
                        acid.Material=Enum.Material.Neon; acid.Color=Color3.fromRGB(160,205,55)
                        acid.Anchored=true; acid.CanCollide=false; acid.Position=targetRoot.Position; acid.Parent=Workspace
                        Debris:AddItem(acid,0.5)
                    elseif targetHumanoid and zombieType == "Screamer" and distance < 100 and now-lastAttack >= 14 then
                        lastAttack = now
                        if onScream then onScream(root.Position) end
                    end
                    if targetHumanoid and targetVisible and distance <= attackDistance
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

                            local blastDamage = (zombieType == "Bomber" and 75 or config.ExploderDamage) * difficulty.DamageMultiplier
                            for _, victim in ipairs(Players:GetPlayers()) do
                                local victimCharacter = victim.Character
                                local victimRoot = victimCharacter and victimCharacter:FindFirstChild("HumanoidRootPart")
                                local victimHumanoid = victimCharacter and victimCharacter:FindFirstChildOfClass("Humanoid")
                                if victim:GetAttribute("InLobby") ~= true and victimRoot and victimHumanoid
                                    and victimHumanoid.Health > 0
                                    and (victimRoot.Position - root.Position).Magnitude <= config.ExploderRadius then
                                    victimHumanoid:TakeDamage(blastDamage)
                                    if zombieType == "Charger" then
                                        victimRoot.AssemblyLinearVelocity = root.CFrame.LookVector*58 + Vector3.new(0,26,0)
                                    end
                                end
                            end
                            for _, bot in ipairs(botsFolder:GetChildren()) do
                                local botRoot = bot:FindFirstChild("HumanoidRootPart")
                                local botHumanoid = bot:FindFirstChildOfClass("Humanoid")
                                if botRoot and botHumanoid and botHumanoid.Health > 0
                                    and (botRoot.Position - root.Position).Magnitude <= config.ExploderRadius then
                                    botHumanoid:TakeDamage(blastDamage)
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
            -- Distance-based AI LOD: nearby infected keep full responsiveness;
            -- distant infected think less often to reduce server scheduling/target work.
            -- This changes server AI cadence only; it never hides the zombie on clients.
            local thinkInterval = config.ZombieThinkInterval or 0.8
            if nearestDistance and nearestDistance > 180 then
                thinkInterval = config.VeryFarZombieThinkInterval
                    or config.FarZombieThinkInterval or (thinkInterval * 1.8)
            elseif nearestDistance and nearestDistance > 110 then
                thinkInterval = config.FarZombieThinkInterval or (thinkInterval * 1.35)
            end
            task.wait(thinkInterval)
        end
        clearPath()
    end)
end

function ZombieAIService.Stop(model)
    if model and model.Parent then
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:Move(Vector3.zero) end
    end
end

return ZombieAIService
