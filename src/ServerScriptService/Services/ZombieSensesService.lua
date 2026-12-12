-- ZombieSensesService.lua
-- Short-lived server-side sound events used by zombie hearing and ambush wake-ups.
local ZombieSensesService = {}
local noises = {}
local lastSourceNoise = {}
local MAX_NOISES = 32
local NOISE_LIFETIME = 8
local SOURCE_COOLDOWN = 0.12

function ZombieSensesService.RegisterNoise(position, radius, sourceId)
    if typeof(position) ~= "Vector3" then return false end
    local now = os.clock()
    if sourceId ~= nil and now - (lastSourceNoise[sourceId] or 0) < SOURCE_COOLDOWN then
        return false
    end
    if sourceId ~= nil then lastSourceNoise[sourceId] = now end
    table.insert(noises, {
        position = position,
        radius = math.clamp(tonumber(radius) or 160, 20, 300),
        expiresAt = now + NOISE_LIFETIME,
    })
    while #noises > MAX_NOISES do table.remove(noises, 1) end
    return true
end

function ZombieSensesService.GetHeardNoise(position)
    if typeof(position) ~= "Vector3" then return nil end
    local now = os.clock()
    local nearestPosition, nearestDistance
    for index = #noises, 1, -1 do
        local noise = noises[index]
        if noise.expiresAt <= now then
            table.remove(noises, index)
        else
            local distance = (noise.position - position).Magnitude
            if distance <= noise.radius and (not nearestDistance or distance < nearestDistance) then
                nearestPosition = noise.position
                nearestDistance = distance
            end
        end
    end
    return nearestPosition, nearestDistance
end

return ZombieSensesService
