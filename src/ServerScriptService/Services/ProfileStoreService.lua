-- ProfileStoreService.lua
-- Small server-side adapter around Roblox DataStoreService.
local ProfileStoreService = {}

function ProfileStoreService.new(dataStoreService, storeName)
    assert(dataStoreService, "DataStoreService is required")
    assert(type(storeName) == "string" and storeName ~= "", "A DataStore name is required")
    local store = dataStoreService:GetDataStore(storeName)
    local adapter = {}

    function adapter:Load(userId)
        local ok, result = pcall(function()
            return store:GetAsync("player_" .. tostring(userId))
        end)
        if ok then return result, nil end
        return nil, result
    end

    function adapter:Save(userId, profileData)
        local ok, result = pcall(function()
            return store:UpdateAsync("player_" .. tostring(userId), function()
                return profileData
            end)
        end)
        if not ok then
            warn("Zombie Survival DataStore save failed: " .. tostring(result))
            return false, result
        end
        return true
    end

    return adapter
end

return ProfileStoreService
