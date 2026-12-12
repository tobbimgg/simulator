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

assert number(mobile, "MaxAliveZombies") == 50
assert number(pc, "MaxAliveZombies") == 200
assert number(mobile, "MaxZombiesPerWave") <= number(mobile, "MaxAliveZombies")
assert number(pc, "MaxZombiesPerWave") <= number(pc, "MaxAliveZombies")
assert number(mobile, "MaxPooledZombies") >= number(mobile, "MaxAliveZombies")
assert number(pc, "MaxPooledZombies") >= number(pc, "MaxAliveZombies")
assert number(mobile, "ZombieSpawnInterval") > number(pc, "ZombieSpawnInterval")
assert number(mobile, "ZombieThinkInterval") > number(pc, "ZombieThinkInterval")
assert number(mobile, "PathRecomputeInterval") > number(pc, "PathRecomputeInterval")
assert number(mobile, "MaxConcurrentPathComputes") < number(pc, "MaxConcurrentPathComputes")

print("PASS: Mobile/PC zombie caps, pool sizes, spawn pacing and AI budgets")
