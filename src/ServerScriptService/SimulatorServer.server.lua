-- SimulatorServer.server.lua
-- Place this Script in ServerScriptService.
-- Server-authoritative starter: Coins, ClickPower, saving, and click cooldown.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local DATASTORE_NAME = "Simulator_PlayerData_V1"
local CLICK_COOLDOWN = 0.20
local DEFAULT_COINS = 0
local DEFAULT_CLICK_POWER = 1

local dataStore = DataStoreService:GetDataStore(DATASTORE_NAME)

local clickEvent = ReplicatedStorage:FindFirstChild("SimulatorClick")
if not clickEvent then
    clickEvent = Instance.new("RemoteEvent")
    clickEvent.Name = "SimulatorClick"
    clickEvent.Parent = ReplicatedStorage
end

local lastClickAt = {}
local saving = {}

local function makeLeaderstats(player, coinsValue)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = coinsValue
    coins.Parent = leaderstats
end

local function loadPlayer(player)
    local key = "player_" .. player.UserId
    local coinsValue = DEFAULT_COINS
    local clickPowerValue = DEFAULT_CLICK_POWER

    local ok, data = pcall(function()
        return dataStore:GetAsync(key)
    end)

    if ok and type(data) == "table" then
        if type(data.Coins) == "number" then
            coinsValue = math.max(0, math.floor(data.Coins))
        end
        if type(data.ClickPower) == "number" then
            clickPowerValue = math.clamp(math.floor(data.ClickPower), 1, 1000000)
        end
    elseif not ok then
        warn("Could not load data for", player.UserId, data)
    end

    if player.Parent ~= Players then
        return
    end

    makeLeaderstats(player, coinsValue)

    local clickPower = Instance.new("IntValue")
    clickPower.Name = "ClickPower"
    clickPower.Value = clickPowerValue
    clickPower.Parent = player
end

local function savePlayer(player)
    if saving[player] then return end
    saving[player] = true

    local leaderstats = player:FindFirstChild("leaderstats")
    local coins = leaderstats and leaderstats:FindFirstChild("Coins")
    local clickPower = player:FindFirstChild("ClickPower")

    if coins and clickPower then
        local payload = {
            Coins = coins.Value,
            ClickPower = clickPower.Value,
        }
        local key = "player_" .. player.UserId

        local ok, err = pcall(function()
            dataStore:UpdateAsync(key, function()
                return payload
            end)
        end)

        if not ok then
            warn("Could not save data for", player.UserId, err)
        end
    end

    saving[player] = nil
end

clickEvent.OnServerEvent:Connect(function(player)
    local now = os.clock()
    local previous = lastClickAt[player] or 0
    if now - previous < CLICK_COOLDOWN then
        return
    end
    lastClickAt[player] = now

    local leaderstats = player:FindFirstChild("leaderstats")
    local coins = leaderstats and leaderstats:FindFirstChild("Coins")
    local clickPower = player:FindFirstChild("ClickPower")

    if not coins or not clickPower then
        return
    end

    coins.Value += math.max(1, clickPower.Value)
end)

Players.PlayerAdded:Connect(loadPlayer)

Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    lastClickAt[player] = nil
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)
