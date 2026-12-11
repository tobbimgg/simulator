# Zombie Survival

Roblox co-op zombie survival prototype for 1-6 players, designed for third-person play and mobile controls.

## V1
- Procedural low-poly city blockout.
- Zombie waves with simple chase and attack behavior.
- Server-validated shooting, ammo and reload.
- Touch HUD and player stats.

## V2
- Assault Rifle, Shotgun and SMG.
- Weapon shop using earned Coins.
- Damage upgrades up to level 5.
- Persistent Coins, Kills, unlocked weapons, equipped weapon and damage level using DataStore.
- Server-side purchase, equip, ammo, fire-rate and damage validation.
- Autosave, player-exit save and server-shutdown save.

## V3
- Special infected: fast Runner, durable Tank and explosive Exploder.
- Zombie variants are selected progressively as waves increase.
- Exploder deals area damage and creates a short visual blast; keep distance.
- Variant health, speed, damage and colors are configurable in GameConfig.

## V4
- Expanded low-poly city with enterable abandoned houses.
- Survivor safe camp around the spawn.
- Hospital with a first-aid supply prompt (restores up to 50 health).
- Military outpost and ammo crates (restock reserve ammunition).
- Server-side prompt distance checks and per-player supply cooldowns.

## V5
- Personal kill mission: eliminate 10 zombies for a Coins reward.
- Boss encounter every 5 waves: Mutated Brute with greatly increased health and damage.
- Boss defeat grants a larger Coins reward to the player credited with the final hit.
- Mission progress is tracked per player during the current server session.

## Source layout
```
src/
├── ReplicatedStorage/Modules/{GameConfig.lua,WeaponConfig.lua}
├── ServerScriptService/ZombieSurvival.server.lua
└── StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua
docs/INSTALL.md
```

Follow [docs/INSTALL.md](docs/INSTALL.md). Android can edit this repository, but Roblox Studio testing and publishing require Windows/macOS or a remote computer. This is an original low-poly prototype using placeholder geometry.
