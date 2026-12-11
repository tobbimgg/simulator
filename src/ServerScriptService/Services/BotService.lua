-- BotService.lua
-- Validates solo support-team limits before spawning NPC helpers.
local BotService = {}

function BotService.CanConfigure(playerCount, currentWave)
    return playerCount == 1 and (tonumber(currentWave) or 0) <= 0
end

function BotService.ClampRequestedCount(requested, playerCount, maxBots, maxPlayers)
    if type(requested) ~= "number" or requested % 1 ~= 0 then return nil end
    if playerCount ~= 1 then return nil end
    local count = math.clamp(requested, 0, maxBots or 5)
    if count + playerCount > (maxPlayers or 6) then return nil end
    return count
end

return BotService
