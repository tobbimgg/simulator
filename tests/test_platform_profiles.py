from pathlib import Path
import re

config = Path("src/ReplicatedStorage/Modules/PlatformConfig.lua").read_text(encoding="utf-8")

def profile(name):
    match = re.search(rf"{name} = \{{(.*?)\n    \}},", config, re.S)
    assert match, f"Missing {name} profile"
    return match.group(1)

def number(block, key):
    match = re.search(rf"{key} = ([0-9]+(?:\.[0-9]+)?)", block)
    assert match, f"Missing numeric setting: {key}"
    return float(match.group(1))

mobile = profile("Mobile")
pc = profile("PC")

assert number(mobile, "MaxAliveZombies") == 60
assert number(pc, "MaxAliveZombies") == 200
assert number(mobile, "MaxZombiesPerWave") == 300
assert number(pc, "MaxZombiesPerWave") == 450
assert number(mobile, "BaseZombiesPerWave") == 100
assert number(mobile, "ZombiesPerWaveIncrease") == 50
assert number(pc, "BaseZombiesPerWave") == 150
assert number(pc, "ZombiesPerWaveIncrease") == 75
assert number(pc, "MaxAliveZombies") > number(mobile, "MaxAliveZombies")
assert number(mobile, "MaxAliveZombies") < number(mobile, "MaxZombiesPerWave")
assert "MaxZombiesPerMatch" not in config
assert number(mobile, "MaxPooledZombies") >= number(mobile, "MaxAliveZombies")
assert number(pc, "MaxPooledZombies") >= number(pc, "MaxAliveZombies")
assert number(mobile, "ZombieSpawnInterval") > number(pc, "ZombieSpawnInterval")
assert number(mobile, "ZombieThinkInterval") > number(pc, "ZombieThinkInterval")
assert number(mobile, "PathRecomputeInterval") > number(pc, "PathRecomputeInterval")
assert number(mobile, "MaxConcurrentPathComputes") < number(pc, "MaxConcurrentPathComputes")

print("PASS: Mobile/PC zombie caps, pool sizes, spawn pacing and AI budgets")

server = Path("src/ServerScriptService/ZombieSurvival.server.lua").read_text(encoding="utf-8")
ai = Path("src/ServerScriptService/Services/ZombieAIService.lua").read_text(encoding="utf-8")
senses = Path("src/ServerScriptService/Services/ZombieSensesService.lua").read_text(encoding="utf-8")
assert "local pooledZombieCount = 0" in server
assert "pooledZombieCount < poolLimit" in server
assert "pooledZombieCount += 1" in server
assert "pooledZombieCount = math.max(0, pooledZombieCount - 1)" in server
assert "Spread initial AI wake-ups" in ai
assert "if pathBusy or activePathComputes >= pathConcurrency then return false end" in ai
print("PASS: shared zombie pool cap, staggered AI and guarded path computations")


assert "local function getNearestTarget(zombieRoot, botsFolder)" in ai
assert "TARGET_CACHE_INTERVAL = 0.3" in ai
assert "getNearestTarget(root, botsFolder)" in ai
assert "Reissue only when the goal meaningfully changes" in ai
print("PASS: shared target snapshot and reduced redundant movement commands")

assert "ZombieSensesService.RegisterNoise(head.Position, 190, player.UserId)" in server
assert "ZombieAmbushRoom" in server and "dormant = true" in server
assert "spawnedThisMatch" not in server
assert "MaxZombiesPerMatch" not in server
assert "local count = WaveService.GetZombieCount(waveConfig, wave, difficultyData)" in server
assert "ZombieBreakableDoor" in server and "damageZombieDoor" in server
assert "ZombieSensesService.GetHeardNoise" in ai
assert "function ZombieSensesService.RegisterNoise" in senses
assert "function ZombieSensesService.GetHeardNoise" in senses
assert "local NOISE_LIFETIME = 8" in senses
assert "chasingNoise = true" in ai
print("PASS: V28 gunshot hearing, dormant room ambushes, breakable doors and equal 800 match budget")
