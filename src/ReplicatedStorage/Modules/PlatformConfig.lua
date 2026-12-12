-- PlatformConfig.lua
-- Shared platform presets. PC and Mobile matches use separate reserved servers.
local PlatformConfig = {}

PlatformConfig.MatchPlaceId = 0 -- Optional: 0 starts room co-op in this server; set a Combat Place ID for reserved-server matchmaking.

PlatformConfig.Profiles = {
    Mobile = {
        MaxAliveZombies = 60,
        MaxZombiesPerWave = 550,
        BaseZombiesPerWave = 350,
        ZombiesPerWaveIncrease = 50,
        MaxPooledZombies = 60,
        ZombieSpawnInterval = 0.45,
        ZombieThinkInterval = 1.15,
        FarZombieThinkInterval = 1.8,
        VeryFarZombieThinkInterval = 2.6,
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
        MaxAliveZombies = 240,
        MaxZombiesPerWave = 550,
        BaseZombiesPerWave = 350,
        ZombiesPerWaveIncrease = 50,
        MaxPooledZombies = 260,
        ZombieSpawnInterval = 0.24,
        ZombieThinkInterval = 0.85,
        FarZombieThinkInterval = 1.25,
        VeryFarZombieThinkInterval = 1.8,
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
