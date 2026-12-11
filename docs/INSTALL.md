# Zombie Survival - Android-friendly setup

Roblox Studio has no official Android app. Use your Android phone to edit this GitHub repository, but import, test and publish with Roblox Studio on Windows/macOS (locally or through a remote computer). Avoid unofficial Studio APKs.

## V1 installation

Create a new Baseplate experience in Roblox Studio. Add these scripts in Explorer, matching the type and destination:

| Repository path | Studio destination | Type |
|---|---|---|
| `src/ServerScriptService/MapBuilder.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/PlayerStats.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/WeaponServer.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/ZombieWaves.server.lua` | ServerScriptService | Script |
| `src/StarterPlayer/StarterPlayerScripts/MobileCombat.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/ReplicatedStorage/Modules/WeaponConfig.lua` | ReplicatedStorage > Modules | ModuleScript |

Create the `Modules` Folder under ReplicatedStorage if it does not exist. Paste each repository file into its matching script. MapBuilder generates a simple city automatically. The zombie wave script generates basic NPCs during play.

## Controls
- Mobile: tap FIRE to shoot; tap RELOAD to reload. Use Roblox's default thumbstick and third-person camera.
- PC testing: left mouse button to shoot; R to reload.

## Experience settings
- Set the maximum player count to 6 in the experience settings.
- Test multiplayer with Studio's multi-client test.
- Test on a low-end phone with low graphics quality before publishing.

## V1 scope and limitations
V1 includes a blockout city, starter pistol, ammo/reload HUD, raycast damage, basic zombie chase/attack AI and escalating waves. It does not yet include weapon upgrades, persistent saves, advanced animations, pathfinding around every building, boss fights or finished map art. Zombie count is capped for initial mobile testing.

The scripts have been committed to GitHub but have not been executed in Roblox Studio in this workflow. Treat this as a prototype and test before publishing.
