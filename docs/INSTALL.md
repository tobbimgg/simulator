# Zombie Survival - Android-friendly setup

Roblox Studio has no official Android app. Use your Android phone to edit this GitHub repository, but import, test and publish with Roblox Studio on Windows/macOS (locally or through a remote computer). Avoid unofficial Studio APKs.

## V1 installation

Create a new Baseplate experience in Roblox Studio. In Explorer, create the following instances and paste in each repository file:

| Repository path | Studio destination | Instance type |
|---|---|---|
| `src/ReplicatedStorage/Modules/GameConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/WeaponConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ServerScriptService/ZombieSurvival.server.lua` | ServerScriptService | Script |
| `src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

Create a Folder named `Modules` inside ReplicatedStorage if it does not already exist.

The server script builds the city, creates zombie NPCs, runs waves, validates shooting and awards rewards. The client script creates the touch HUD and configures the third-person camera.

## Controls
- Mobile: use Roblox's thumbstick to move; tap BẮN to shoot and NẠP to reload; drag the screen to aim the camera.
- PC test: left mouse button to shoot; R to reload.

## Experience settings
- Set Max Players to 6 in the experience settings.
- Test multiplayer using Studio's multi-client test.
- Test on a lower-end phone with reduced graphics before publishing.

## V1 scope and limitations
V1 includes a simple blockout city, one rifle, basic zombie chase/attack behavior, waves, ammo/reload HUD and kill/coin counters. It does not yet include weapon upgrades, saved progression, advanced animations, robust pathfinding through buildings, special zombies, bosses or finished environment art.

The repository source has not been executed in Roblox Studio in this workflow. Test and fix any Studio output errors before publishing.
