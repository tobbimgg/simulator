-- PlatformConfig.lua
-- Shared platform presets. PC and Mobile matches use separate reserved servers.
local PlatformConfig = {}

PlatformConfig.MatchPlaceId = 0 -- Set this to the dedicated Combat Place ID in the same Roblox Experience.

PlatformConfig.Profiles = {
    Mobile = {
        MaxAliveZombies = 60,
        MaxZombiesPerWave = 200,
        MaxZombiesPerMatch = 800,
        BaseZombiesPerWave = 40,
        ZombiesPerWaveIncrease = 40,
        MaxPooledZombies = 60,
        ZombieSpawnInterval = 0.65,
        ZombieThinkInterval = 1.15,
        FarZombieThinkInterval = 1.8,
        PathRecomputeInterval = 7.5,
        MaxConcurrentPathComputes = 2,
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
        MaxZombiesPerMatch = 800,
        BaseZombiesPerWave = 40,
        ZombiesPerWaveIncrease = 40,
        MaxPooledZombies = 220,
        ZombieSpawnInterval = 0.45,
        ZombieThinkInterval = 1.0,
        FarZombieThinkInterval = 1.35,
        PathRecomputeInterval = 5.0,
        MaxConcurrentPathComputes = 6,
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
