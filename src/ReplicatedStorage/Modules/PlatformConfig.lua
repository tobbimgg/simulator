-- PlatformConfig.lua
-- Shared platform presets. PC and Mobile matches use separate reserved servers.
local PlatformConfig = {}

PlatformConfig.MatchPlaceId = 0 -- Set this to the dedicated Combat Place ID in the same Roblox Experience.

PlatformConfig.Profiles = {
    Mobile = {
        MaxAliveZombies = 24,
        MaxZombiesPerWave = 20,
        MaxPooledZombies = 32,
        ZombieSpawnInterval = 0.55,
        ZombieThinkInterval = 1.0,
        Graphics = "Low",
        DynamicCrosshair = false,
        WeaponRecoil = false,
        ClientRagdoll = false,
        BloodDecals = false,
        Flashlight = false,
        MuzzleFlash = false,
        StreamingMinRadius = 64,
        StreamingTargetRadius = 128,
    },
    PC = {
        MaxAliveZombies = 42,
        MaxZombiesPerWave = 36,
        MaxPooledZombies = 56,
        ZombieSpawnInterval = 0.38,
        ZombieThinkInterval = 0.65,
        Graphics = "Medium",
        DynamicCrosshair = true,
        WeaponRecoil = true,
        ClientRagdoll = true,
        BloodDecals = true,
        Flashlight = true,
        MuzzleFlash = true,
        StreamingMinRadius = 128,
        StreamingTargetRadius = 256,
    },
}

function PlatformConfig.Normalize(value)
    if value == "PC" then return "PC" end
    return "Mobile"
end

function PlatformConfig.Get(value)
    local key = PlatformConfig.Normalize(value)
    return key, PlatformConfig.Profiles[key]
end

return PlatformConfig
