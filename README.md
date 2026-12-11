# Zombie Survival

A mobile-friendly Roblox third-person co-op zombie survival prototype for 1-6 players.

## V1 prototype
- Procedural low-poly abandoned city blockout.
- Third-person Roblox camera and default character movement.
- Server-authoritative starter pistol, raycast damage, ammo and reload.
- Touch-friendly FIRE and RELOAD controls.
- Blocky zombie NPCs with chase/attack behavior and escalating waves.
- Coins and kill counters.

## Project structure
```
src/
├── ServerScriptService/
│   ├── MapBuilder.server.lua
│   ├── PlayerStats.server.lua
│   ├── WeaponServer.server.lua
│   └── ZombieWaves.server.lua
├── StarterPlayer/StarterPlayerScripts/MobileCombat.client.lua
└── ReplicatedStorage/Modules/WeaponConfig.lua
docs/INSTALL.md
```

## Setup
Follow [docs/INSTALL.md](docs/INSTALL.md) to import scripts into Roblox Studio.

## Android limitation
Roblox Studio has no official Android version. Android is suitable for editing this repository; testing and publishing require Studio on Windows/macOS, locally or through a remote computer.

## Roadmap
- V1: combat, zombie waves, city blockout and mobile HUD.
- V2: weapon upgrades, multiple weapons, player progression and persistence.
- V3: special zombie types, pathfinding, animations and boss encounters.
- V4: missions, objectives, supply drops and additional maps.
- V5: mobile optimization and co-op playtesting.

Inspired by co-op zombie survival games; no proprietary game assets or maps are copied.
