# Zombie Survival - V7 setup

Roblox Studio has no official Android app. Android can edit this repository, but importing, testing and publishing require Roblox Studio on Windows/macOS or a remote computer. Avoid unofficial Studio APKs.

## Install scripts

Create a Baseplate experience. Add a Folder named `Modules` under ReplicatedStorage, then paste each complete file into the matching instance:

| Repository file | Studio location | Instance |
|---|---|---|
| `src/ReplicatedStorage/Modules/GameConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/WeaponConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ServerScriptService/ZombieSurvival.server.lua` | ServerScriptService | Script |
| `src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

Use only these four current scripts; do not also add older experimental V1 scripts. RemoteEvents are created automatically.

## Controls and shop
- Mobile: BẮN, NẠP and SHOP buttons.
- Desktop: left mouse to shoot, R to reload, B to open shop.
- Shotgun costs 350 Coins; SMG costs 500 Coins.
- V3: Runner is fast, Tank is durable and hits hard, Exploder detonates near survivors and deals area damage.
- V4: explore the hospital for first aid and the military outpost for ammunition.
- V5: each player gets a kill mission (10 zombies, reward 100 Coins). A Mutated Brute boss appears every 5 waves; defeating it awards 150 Coins to the credited player.
- V6: tap CLASS to select Assault, Medic, Scout or Engineer. Tap SKILL to use the class ability (45-second cooldown). Desktop: G activates the skill. Class selection is saved.
- V7: before Wave 1, tap MODE and vote Easy, Normal or Hard. The server uses the plurality vote; difficulty locks when Wave 1 begins. Desktop: M opens the vote panel.
- Approach a crate and press its ProximityPrompt (E on desktop; tap prompt on mobile). Supplies have a per-player 20-second cooldown.
- Damage upgrades cost 100, 200, 300, 400 and 500 Coins for levels 1-5.
- Earn 10 Coins per zombie kill.
- Owned weapons, equipped weapon, Coins, Kills and damage level are saved.

## Enable DataStore in a test place
1. Publish a separate test experience from Roblox Studio.
2. Open Game Settings > Security.
3. Enable `Enable Studio Access to API Services` for that test experience.
4. Test joining, buying an item, leaving and rejoining.

If DataStore is unavailable, Output will show a warning and the session uses default profile data. Avoid enabling Studio API access against a live production experience unless you intend to use its live data.

Set maximum players to 6 and test with Test > Start with 2 Players. Test on low-end phones before publishing; the game has not yet been Studio-tested in this workflow.
