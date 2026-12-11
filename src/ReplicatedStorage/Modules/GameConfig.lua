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
}
