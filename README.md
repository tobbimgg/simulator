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

## Source layout
```
src/
├── ReplicatedStorage/Modules/{GameConfig.lua,WeaponConfig.lua}
├── ServerScriptService/ZombieSurvival.server.lua
└── StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua
docs/INSTALL.md
```

Follow [docs/INSTALL.md](docs/INSTALL.md). Android can edit this repository, but Roblox Studio testing and publishing require Windows/macOS or a remote computer. This is an original low-poly prototype using placeholder geometry.
