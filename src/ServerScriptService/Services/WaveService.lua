-- WaveService.lua
-- Wave scaling and active-session checks.
local WaveService = {}

function WaveService.GetZombieCount(config, wave, difficultyData)
    local base = config.BaseZombiesPerWave + (math.max(1, wave) - 1) * config.ZombiesPerWaveIncrease
    local scaled = math.max(1, math.floor(base * (difficultyData.ZombieCountMultiplier or 1)))
    return math.min(scaled, config.MaxZombiesPerWave or 24)
end

function WaveService.IsBossWave(wave, interval)
    return interval ~= nil and interval > 0 and wave > 0 and wave % interval == 0
end

function WaveService.HasActivePlayers(players)
    for _, player in ipairs(players) do
        if player:GetAttribute("InLobby") ~= true then return true end
    end
    return false
end

return WaveService
