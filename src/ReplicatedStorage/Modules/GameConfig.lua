-- GameConfig.lua
-- Place in ReplicatedStorage > Modules (ModuleScript).
return {
    GameName = "Zombie Survival",
    MaxPlayers = 6,
    IntermissionSeconds = 12,
    BaseZombiesPerWave = 5,
    ZombiesPerWaveIncrease = 2,
    ZombieHealth = 100,
    ZombieHealthPerWave = 12,
    ZombieWalkSpeed = 10,
    ZombieDamage = 12,
    ZombieAttackDistance = 4,
    ZombieAttackCooldown = 1.25,
    ZombieSpawnRadius = 85,
    PlayerSpawn = Vector3.new(0, 4, 0),
    MapRadius = 240,
    ExploderDetonateDistance = 7,
    ExploderRadius = 12,
    ExploderDamage = 35,
    ZombieTypes = {
        Walker = {HealthMultiplier=1, WalkSpeed=10, Damage=12, Color=Color3.fromRGB(82,105,73), HeadColor=Color3.fromRGB(128,151,105)},
        Runner = {HealthMultiplier=0.65, WalkSpeed=19, Damage=9, Color=Color3.fromRGB(145,92,65), HeadColor=Color3.fromRGB(190,125,88)},
        Tank = {HealthMultiplier=3.5, WalkSpeed=6, Damage=28, Color=Color3.fromRGB(65,75,95), HeadColor=Color3.fromRGB(105,120,145)},
        Exploder = {HealthMultiplier=0.8, WalkSpeed=13, Damage=0, Color=Color3.fromRGB(145,75,35), HeadColor=Color3.fromRGB(230,110,35)},
    },
}
