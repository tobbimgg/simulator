-- PlatformConfig.lua
-- Shared platform presets. PC and Mobile matches use separate reserved servers.
local PlatformConfig = {}

PlatformConfig.MatchPlaceId = 0 -- Set this to the dedicated Combat Place ID in the same Roblox Experience.

PlatformConfig.Profiles = {
    Mobile = {
        MaxAliveZombies = 28,
        MaxZombiesPerWave = 20,
        BaseZombiesPerWave = 5,
        ZombiesPerWaveIncrease = 2,
        MaxPooledZombies = 36,
        ZombieSpawnInterval = 0.55,
        ZombieThinkInterval = 1.0,
        PathRecomputeInterval = 6.0,
        MaxConcurrentPathComputes = 3,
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
        MaxAliveZombies = 200,
        MaxZombiesPerWave = 200,
        BaseZombiesPerWave = 40,
        ZombiesPerWaveIncrease = 40,
        MaxPooledZombies = 220,
        ZombieSpawnInterval = 0.38,
        ZombieThinkInterval = 0.8,
        PathRecomputeInterval = 4.5,
        MaxConcurrentPathComputes = 8,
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
