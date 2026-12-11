# Zombie Survival

Roblox co-op zombie survival prototype for 1-6 players, designed around a third-person camera and simple mobile controls.

## V1 features
- Procedural low-poly abandoned city map.
- Third-person camera with default Roblox character movement.
- Starter rifle with server-side fire-rate, ammo and hit validation.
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
Roblox Studio has no official Android app. Android can be used to edit this GitHub repository, but testing and publishing require Roblox Studio on Windows or macOS, locally or through a remote computer. Avoid unofficial Studio APKs.

## Roadmap
- V1: city blockout, third-person combat, mobile HUD and zombie waves.
- V2: weapon upgrades, additional weapons, player progression and saved data.
- V3: special zombie classes, improved pathfinding and boss encounters.
- V4: missions, supply drops and additional maps.
- V5: mobile performance optimization and co-op playtesting.

This project is inspired by co-op zombie survival games and uses original placeholder geometry rather than proprietary game assets.
