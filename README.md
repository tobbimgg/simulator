# Zombie Survival

Roblox third-person co-op zombie survival prototype for 1-6 players, designed around simple Roblox parts and mobile controls.

## V1 features
- Procedural low-poly abandoned city map.
- Third-person camera.
- Starter rifle with server-side fire-rate and hit validation.
- Touch-friendly FIRE and RELOAD buttons.
- Zombie waves, basic chase/attack AI, escalating health and speed.
- Kills and Coins leaderstats.

## Project structure
```
src/
├── ReplicatedStorage/Modules/
│   ├── GameConfig.lua
│   └── WeaponConfig.lua
├── ServerScriptService/ZombieSurvival.server.lua
└── StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua
docs/INSTALL.md
```

## Installation
Follow [docs/INSTALL.md](docs/INSTALL.md) to place each script in Roblox Studio.

## Android limitation
Roblox Studio has no official Android app. Android can be used to edit the GitHub repository, but testing and publishing require Roblox Studio on Windows or macOS, locally or through a remote computer.

## Roadmap
- V1: city blockout, third-person combat, mobile HUD and zombie waves.
- V2: weapon upgrades, additional weapons, player progression and saved data.
- V3: special zombie classes, pathfinding, animations and boss encounters.
- V4: campaign missions, objectives, supply drops and more maps.
- V5: performance optimization and co-op playtesting.

Inspired by co-op zombie survival games. No proprietary maps, models, or other game assets are copied.
