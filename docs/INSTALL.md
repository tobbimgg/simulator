# Zombie Survival - Android-friendly setup

Roblox Studio has no official Android app. Use Android to edit this GitHub repository, but import, test and publish with Roblox Studio on Windows/macOS (locally or through a remote computer). Avoid unofficial Studio APKs.

## V1 installation

Create a new Baseplate experience in Roblox Studio. In Explorer, create the following instances and paste each repository file into the matching script:

| Repository path | Studio destination | Instance type |
|---|---|---|
| `src/ReplicatedStorage/Modules/GameConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/WeaponConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ServerScriptService/ZombieSurvival.server.lua` | ServerScriptService | Script |
| `src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

Create a Folder named `Modules` inside ReplicatedStorage if it does not exist.

The server script builds the city, creates zombie NPCs, runs waves, validates shooting and reloads, and awards rewards. The client script creates the touch HUD and configures the third-person camera. RemoteEvents are created automatically by the server.

## Controls
- Mobile: tap BẮN to shoot and NẠP to reload.
- Desktop test: left mouse button to shoot; R to reload.
- Third-person camera and default Roblox movement.

## Configure co-op
Set the experience maximum player count to 6 in Roblox experience settings. Test with Studio's multi-client testing (Test > Start with 2 Players) before publishing.

## V1 limitations
This is an early prototype, not a finished game. Zombies use simple block geometry and direct MoveTo chasing; advanced pathfinding and animations are not included yet. There is one starter rifle. Coins and kills are session-only and are not saved yet. Test on low-end phones and adjust wave size if performance drops.

All damage, ammo and fire-rate validation is performed on the server.
