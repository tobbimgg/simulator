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

## V6
- Four survivor classes: Assault, Medic, Scout and Engineer.
- Class choice is saved in the player profile and restored after rejoining.
- Assault gains 10% weapon damage; Medic heals 45 HP; Scout gets a temporary sprint; Engineer receives reserve ammo.
- Each active skill has a server-side 45-second cooldown; class and skill requests are validated by the server.
- Mobile class-selection panel and skill button; desktop G activates the skill.

## V7
- Server-wide difficulty vote before Wave 1: Easy, Normal or Hard.
- Difficulty changes zombie health, damage and wave population.
- Hard mode increases kill and boss Coins rewards; Easy mode lowers rewards.
- The server validates votes and locks the difficulty once the first wave begins.
- Mobile MODE panel; desktop M opens the difficulty panel.

## V8 - Campaign direction and performance
- Added an armory building with an ammunition restock point to the city blockout.
- Added campaign chapter metadata for City Fall, Military Base, Quarantine Zone and Evacuation; these are story/mission definitions for the next campaign implementation, not yet complete playable chapters.
- Zombie spawn positions now rotate across eight surrounding sectors instead of a single radial sequence.
- Added server workload limits for wave size and simultaneous zombie count, plus a slower configurable AI decision interval.
- Added client graphics presets Low / Medium / High (default Medium), plus separate bullet-effect, blood-effect and shadow toggles.
- Performance options are local to each player and reset to Medium when the client rejoins. Existing prototype does not yet render dedicated bullet or blood particles, so those switches prepare the effects pipeline rather than remove existing visible effects.
- PC shortcut: P opens graphics settings; mobile uses SETTINGS.

## V9 - Solo support bots, weapon supplies and combat effects
- Solo players can request 0-5 allied support bots before Wave 1; total team size is capped at six including the human player. Bots are only enabled when exactly one real player is in the server.
- Bots follow the owner, target nearby zombies and fire server-side hits; zombies can attack and down bots. Bots are lightweight prototype NPCs, not full player-like AI.
- Added weapon pickup prompts at the Weapon Armory and Military Outpost. Collecting a weapon unlocks and equips it, and refills its magazine and reserve.
- Added client-rendered bullet tracers and hit blood particles. Each player independently toggles bullet and blood effects in Settings; settings default OFF at Medium quality.
- PC shortcut O opens the solo bot panel. Mobile uses BOTS.

## V10 - Team rescue and Super Low performance mode
- Experience server capacity is intended to be 6 real players; the server rejects a seventh player if the Creator Dashboard capacity was not set correctly.
- Solo support remains limited to 5 bots, and bots are only available when exactly one real player is in the server.
- Each human player starts with 6 bandages. Rescue a teammate at critical health (35 HP or lower) by holding the rescue prompt; it consumes 1 bandage and restores health to at least 60 HP.
- Each support bot carries 6 bandages and can automatically rescue its owner when nearby and critically injured. This is a critical-health rescue prototype, not a full downed/bleed-out system.
- Added Super Low client graphics preset: disables particles, lights, post-processing, shadows, decals and textures where possible; Low/Medium/High remain available.

## V11 - Expanded classes and tactical loot
- Added 12 roles: Gunslinger, Hellraiser, Slasher, Medic, Fixer, Exterminator, Dronemaster, Vanguard, Scout, Engineer, Assault and original Commando. Class selection locks after Wave 1.
- Added original server-side skills: area attacks, healing, sprint, ammo/charge supply, temporary damage reduction, shield and damage overdrive.
- Added randomized Tier 1, Tier 2, Tier 3 and Heavy weapon caches at the armory and map locations.
- Search Specialist Remains for Breaching Charges. Spend one at the reinforced secret armory door to enter and collect rare loot.
- Ammo crates have 5 shared uses per crate and disable when empty.
- Added original Tier 2, Tier 3 and Heavy weapons. Launchers currently use hitscan damage rather than projectile explosions.

## Source layout
```
src/
├── ReplicatedStorage/Modules/{GameConfig.lua,WeaponConfig.lua}
├── ServerScriptService/
│   ├── ZombieSurvival.server.lua
│   └── Services/{ZombieService.lua,ZombieAIService.lua,WeaponService.lua,ClassService.lua,BotService.lua,WaveService.lua,ProfileStoreService.lua}
└── StarterPlayer/StarterPlayerScripts/{ZombieClient.client.lua,LobbyMenu.client.lua}
docs/INSTALL.md
```

Follow [docs/INSTALL.md](docs/INSTALL.md). Android can edit this repository, but Roblox Studio testing and publishing require Windows/macOS or a remote computer. This is an original low-poly prototype using placeholder geometry.


## V12 - Dronemaster defense drone and Horde supplies
- Dronemaster deploys a hovering defense drone with 20 shots and a 25-second operating window. Each deployment consumes 1 of 2 battery charges.
- The drone follows its assigned survivor and automatically fires at nearby zombies. The owner can assign it to any player in the same server from the DRONE panel.
- Green Equipment Bags are world pickups that restore 1 battery charge.
- Clear each wave to earn 15 Supplies. Use the Horde Supply Station in the survivor camp to buy a Drone charge (10 Supplies) or unlock the persistent Auto-Recharge perk (40 Supplies).
- Auto-Recharge restores 1 charge every 90 seconds, up to the 2-charge maximum.
- Dronemaster SKILL now deploys the drone instead of granting temporary damage reduction.


## V13 - Roblox compatibility and supply station hardening
- The Horde Supply Station offers server-validated ammo restock (5 Supplies) and a +50 HP medical kit (10 Supplies) to every class. Dronemaster-only purchases remain restricted to Dronemaster.
- Every station purchase checks the player's server-side distance to the station; remote calls cannot buy supplies from anywhere on the map.
- Profile snapshots synchronize class perk, drone charges, Supplies, bandages and Breaching Charges to the HUD.
- Prevented spending a second Drone charge while a Drone is already active. Leaving Dronemaster stops its active Drone.
- Added a Rojo project mapping so the source tree can be synchronized into the correct Roblox services.


## V14 - Vintage Main Menu and service modules
- Added a classic military headquarters menu with Home, Play, Armory, Classes, Upgrades, Missions and Settings sections.
- Added a deployment overlay for Horde Mode. Campaign is clearly marked as planned rather than presented as playable.
- Players begin in the lobby. The server excludes lobby players from zombie targeting and only starts waves when at least one player deploys.
- Added separate server service modules: ZombieService, WeaponService, ClassService, BotService, WaveService and ProfileStoreService.
- Added a separate LobbyMenu LocalScript and updated Rojo mappings.

> Refactor note: V14 extracts the shared service rules and profile persistence into dedicated ModuleScripts. The server entry point still coordinates map construction and the full zombie AI, bot behavior, wave lifecycle and class-skill event flow; moving those large execution loops is reserved for a follow-up pass so they can be migrated and tested without breaking the existing game.


## V15 - Zombie AI service extraction
- Moved zombie target selection, chasing, melee attacks and Exploder blast behavior into `ServerScriptService/Services/ZombieAIService.lua`.
- The server bootstrap now delegates each spawned zombie's AI loop to the module while keeping kill rewards, mission progress and wave accounting in the main server script.
- Lobby players are excluded from zombie target selection; deployed players and support bots remain valid targets.
- This is a staged refactor: map generation, bot AI, wave orchestration and class-skill handlers still remain in the server bootstrap and are future extraction work.
- Added the new module to the manual Studio installation requirements. Rojo already maps the whole Services folder.


## V16 - Swarm Rush progression foundation
- A Swarm Rush run is capped at five waves, targeting a short 5-10 minute session depending on difficulty and team performance.
- Weapons found in the field, reserve ammo, heavy weapons and match supplies are run-only. Field pickups no longer unlock weapons or save the temporary equipped weapon to the permanent loadout.
- Completing the run returns the player to headquarters, restores the pre-run weapon, and awards persistent Yellow Coins, Class XP and Weapon XP.
- Class XP is tracked per class; Weapon XP is tracked per weapon. The profile stores both progression maps and Blue Coins.
- The lobby shows currency and current Class/Weapon XP levels, and displays a Swarm Rush result summary.
- Blue Coins are persisted but not awarded yet because Challenge Mode and special challenge rewards have not been implemented. Class perks, attachment unlocks, cosmetics and individual weapon upgrade trees remain follow-up systems.


## V17 - Player progression and field customization
- Added a persistent progression catalogue for class perks, per-weapon attachments, individual weapon upgrade tracks and weapon skins.
- Class perks unlock at class level 2 and 5; each class keeps its own perk unlocks.
- Attachments are bought with Yellow Coins and toggled per weapon. Optic affects range, muzzle affects damage, grip affects fire interval and extended magazine increases reload capacity.
- Each weapon has independent Damage, Magazine, Reload and Range upgrade levels. Values are applied by the server during combat/reload.
- Added Field Desk UI tabs for Perks, Attachments, Upgrades, Skins and Challenges.
- Added three challenge contracts with Blue Coin rewards: Last Stand, Head Hunter and No Supply. Blue Coins are persistent and only paid when the selected contract condition is met after the five-wave match.
- Added a client hit marker for confirmed zombie hits, head hits and kills. Existing tracer and impact visuals remain independently controlled by graphics settings.
- Added an audio catalogue hook with empty safe defaults. Sound playback is not enabled until verified Roblox audio asset IDs are supplied; no unverified IDs are shipped.
- Weapon skins currently recolor the simple blocky weapon model; they are not full character outfits.


## V18 - Swarm performance and server-side validation
- Zombie models now reuse dead instances from a ServerStorage pool (up to 40 cached models) rather than destroying and rebuilding every zombie each wave.
- Zombie body parts no longer collide with players or other geometry, and all zombies share a non-self-colliding `ZombieGroup`. Head and torso remain queryable for server raycast hits.
- Unneeded Humanoid states (climbing, swimming, seated, falling, ragdoll, flying and getting up) are disabled on zombies.
- Spawn pacing is configurable at 0.45 seconds; the safe active-zombie cap remains 28 for mobile stability. Zombie AI thinks every 0.8 seconds instead of 0.6.
- Client-only tracer, blood and hit marker visuals remain client rendered; server keeps authoritative health, damage, kills, rewards and wave state.
- Added per-player server rate limits for firing, reload, shop, class, lobby, progression, bot and difficulty remotes. Purchase ownership and currency checks remain server authoritative.
- Pooled zombie generation tokens prevent old AI tasks from restarting when a model is reused. Creator tags are cleared on reuse to prevent stale kill attribution.
- These are conservative mobile-first settings, not a claim of a measured FPS percentage. Actual performance must be profiled in Roblox Studio on target devices.

## V19 — Mobile / PC Match Servers

- The lobby's **Create Horde Match** action reserves a dedicated server and teleports the creator to the Combat Place.
- Mobile matches use the low preset and a smaller active-zombie cap; PC matches use the medium preset and a higher wave/zombie cap.
- Shared platform presets live in `src/ReplicatedStorage/Modules/PlatformConfig.lua`.
- The client controller adds PC-only dynamic crosshair and light camera recoil, and responsive GUI scaling.

**Required Roblox setup:** create a second Place named `Combat` inside the same Experience, publish it, copy the Combat Place ID into `PlatformConfig.MatchPlaceId`, and publish both places. The Combat Place must contain the same Rojo project/scripts. Enable API access for Studio testing and allow teleporting between places in the Experience. Until the Place ID is configured, match creation reports a setup message instead of silently starting in the lobby.

PC ragdoll corpses, persistent blood decals, muzzle-flash lighting, and per-platform Streaming radii remain follow-up implementation items; the current release does not claim these are complete.

## V20 — PC Controls, Server Validation and Special Zombies

- PC controls: RMB aim, LMB hold-to-fire, R reload, V melee shove, F class skill, G server-validated grenade, T flashlight, 1/2/3 weapon slots.
- A compact PC keybind panel is available through **KEYS**. Select an action row, then press a keyboard key to rebind it during the session.
- PC hides touch action buttons and locks the cursor to the center during combat. Mobile keeps touch controls and low graphics.
- Utility actions are validated and executed on the server. Weapon damage, ammo, fire cadence, rewards and DataStore remain server-owned.
- Added server-side movement sanity checks, retaining server network ownership for zombies, pooling, and disabled unnecessary Humanoid states.
- Added Charger, Stalker, Spitter, Screamer and Bomber archetypes with distinct server-side attack behaviors and basic visual identifiers.

**Not yet implemented in V20:** buildable Defense Kits (barbed wire, electric traps, reloadable Auto Turret, player-operated stationary machine gun), persistent client-side ragdolls/blood decals, special zombie audio cues and directional Screamer warning UI. These need a separate tested placement/interaction and effects pass.


## V21 — Rooms, party matchmaking and playable map selection

- Added a server-owned room browser in headquarters: create, join, ready, leave and leader-only start.
- Rooms support up to 6 real players. The leader selects the map; every non-leader member must be ready before launch.
- Starting a room reserves one Combat server and teleports the full party together with platform and map metadata.
- Added a second procedural map: **Military Base**, with perimeter walls, runway/taxiway, barracks, field hospital, aircraft hangar, cargo lanes, watchtowers, cover and supplies.
- **City Ruins** remains the default city map. Map selection is carried in TeleportData and built by the Combat server.
- Room lists are scoped to the current public lobby server, not a global cross-server browser. Roblox Studio multi-client and teleport testing are still required.


## V22 — Map-based zombie spawn lanes

- Both City Ruins and Military Base define hidden, server-authored spawn markers outside the defensive area.
- In Military Base, spawn lanes are placed beyond the perimeter walls. Zombies are not created inside the fenced base.
- In City Ruins, spawn lanes stay outside the survivor camp's 55-stud safe radius.
- Wave spawning checks the defensive boundary and prefers valid markers 65–340 studs from active survivors/support bots. The fallback position is also corrected to remain outside the defensive area.
- A final server-side guard in `makeZombie` also corrects special spawns (including boss and Screamer reinforcements), so callers cannot accidentally create zombies inside the defensive area.
- Existing mobile zombie caps and pooling limits are unchanged.
- Studio runtime testing is still required to verify that zombies can navigate from the outside lanes through gates and around map obstacles.

## V23 — Concealed spawn gates and safe visibility checks

- Replaced scattered outer spawn markers with four main approach gates on each map to keep enemy entry lanes easier to read.
- Zombie wave spawns now require a valid point at least 30 and at most 250 studs from the active survivor/support formation.
- Server raycasts from every active survivor toward each candidate. A candidate is rejected if any survivor has a clear line of sight, so the system does not intentionally pop a zombie into view.
- If all four gates are visible or outside the safe distance, the server samples concealed fallback positions. If none pass the checks, that spawn is skipped rather than appearing in front of a player.
- Boss wave spawning uses the same concealed-position selection. Existing zombie pooling and mobile alive caps remain unchanged.
- This pass implements the concealed spawn selection and four-lane layout. Dormant ambush zombies, breach-room guard groups, gunshot-hearing activation, and stuck-zombie despawn/respawn-ahead are separate follow-up systems and are not claimed as complete.
- Verify marker occlusion, gate access and zombie pathfinding in Roblox Studio before publishing.


## V24 — Horde movement spread and anti-stuck map geometry

- Every zombie receives a small, stable, randomized lateral/forward movement offset when chasing a target. This spreads the group across nearby lanes instead of making every zombie follow the exact same point; offsets refresh at a controlled interval to avoid jittery steering.
- Low map clutter and selected small barriers/signs receive a `PathfindingModifier` labelled `ZombiePassThrough` with `PassThrough = true`. Their physical collision is not disabled by this change.
- Generated rooms receive four invisible, collidable corner filler blocks tucked into the interior wall corners. These flatten narrow V-shaped pockets where a humanoid could otherwise wedge itself.
- These are navigation hints and anti-corner geometry; the current chase controller still uses Humanoid:MoveTo rather than a computed PathfindingService waypoint route. Verify all generated room clearances and player movement in Studio before publishing.
- Zombie alive/pool caps are unchanged. No claim of 50 simultaneous active zombies is made; the current active cap remains 28.


## V25 — Pathfinding AI and platform-specific horde limits

- Zombie AI now computes navigation paths with PathfindingService, follows waypoints, supports jump waypoints, and refreshes paths on a per-platform interval. Failed/unavailable paths fall back to direct Humanoid:MoveTo.
- Path computations are throttled per server: Mobile allows up to 3 concurrent computations with a 6-second refresh; PC allows up to 8 with a 4.5-second refresh. This is a bounded best-effort budget, not a guarantee of a fixed server frame rate.
- Mobile profile: 28 active zombies, 20 per wave, 36 pooled.
- PC profile: up to 200 active zombies, up to 200 per wave, 220 pooled. The five-wave match scales the requested horde from 40 zombies on wave 1 to 200 on wave 5 before difficulty modifiers.
- A final server-side cap prevents reinforcements/bosses from exceeding the selected platform's active limit. Pool limits also follow the selected platform.
- 200 active NPCs is a high-load PC target. Real performance depends on server hardware, map complexity, player count, physics, and replication; profile and stress-test in Roblox Studio before public release. Mobile remains separately capped.


## V26 — Platform tuning and continuous build checks

- Mobile profile raised to 50 active zombies maximum, 50 per wave, pool 60. Spawn pacing 0.65s, AI think 1.15s (far targets 1.8s), path refresh 7.5s and at most 2 concurrent path computations.
- PC remains capped at 200 active zombies, 200 per wave and pool 220. Spawn pacing 0.45s, AI think 1.0s (far targets 1.35s), path refresh 5s and at most 6 concurrent path computations.
- Both platforms now use direct pursuit at close range (18 studs) and reserve PathfindingService for longer pursuits. This reduces unnecessary path computations when a horde is already engaging survivors.
- AI update frequency is reduced for zombies far from survivors. Existing server-side active caps, pooling, collision-group setup and disabled unnecessary Humanoid states remain in place.
- Added GitHub Actions build smoke check for Rojo project compilation on pushes, pull requests and manual dispatch. This validates project mapping/buildability only; it is not a Roblox Studio gameplay or performance test.
- 50 Mobile / 200 PC are upper limits, not guaranteed safe simultaneous counts. Measure device FPS and server heartbeat in Studio/live telemetry before raising them further.


## V25 — Platform scaling and continuous checks

- Mobile profile: up to 50 active zombies, pool 60, slower spawn pacing, 1.15s AI think interval, 7.5s path refresh and at most 2 concurrent path computations.
- PC profile: up to 200 active zombies, pool 220, 1.0s AI think interval, 5s path refresh and at most 6 concurrent path computations.
- Zombie AI now prevents one zombie from starting overlapping PathfindingService computations while its previous computation is still running.
- GitHub Actions runs the Rojo build and a platform-profile regression test on every push to main, pull request, or manual workflow dispatch.
- Automated checks validate profile values and project build structure; they do not replace live Roblox Studio server/client performance tests.


## V28 — Gunshot hearing, room ambushes and equal match budgets

- Mobile and PC now share the same five-wave schedule: 40, 80, 120, 160 and 200 standard zombies at Normal difficulty, with a shared hard cap of 800 zombie spawns per match including bosses and Screamer reinforcements.
- Simultaneous active caps remain platform-specific for performance: Mobile 60, PC 200. The 800 limit is a lifetime-per-match spawn budget, not a victory condition; completing all five waves remains the win condition.
- Validated player gunshots create short-lived server-side sound events. Nearby zombies can investigate gunfire, and dormant room ambushers wake when a survivor approaches or a shot is heard.
- Room interiors receive dormant ambush spawn points and barricaded entrance doors. Players can open doors; zombies damage tagged doors and destroy them before pursuing through the opening. The military hangar and reinforced secret-armory door are also breakable.
- These mechanics are source/build checked; Roblox Studio pathfinding, door collision and gameplay balance still require live testing.

## V27 — Shared target cache and spawn limits

- Mobile matches now allow up to 60 active zombies at once; PC matches allow up to 200 active zombies at once. These are concurrency caps, not victory conditions or lifetime spawn totals. A zombie slot becomes available when a zombie is removed/defeated.
- Per-wave spawn budgets are configured to 60 on Mobile and 200 on PC; the five-wave match completion rule remains separate.
- Zombie AI shares a short-lived 0.3-second survivor target snapshot, avoiding a full Players/Bots scan for every zombie on every think cycle.
- Close-range movement commands are refreshed only after a meaningful goal change or a timed refresh, reducing redundant MoveTo calls.
- CI adds regression checks for the shared target cache and movement throttling.

## V26 — Large-horde stability

- Zombie pooling now enforces one shared total pool limit across all zombie types: 60 on Mobile and 220 on PC. Previously, applying the limit independently to each type could retain far more models than intended.
- Recycled models decrement the shared pool counter when taken out of storage.
- Zombie AI startup is staggered across the first think interval to avoid all newly spawned zombies scanning targets on the same server frame.
- CI regression tests now check platform profiles, the shared pool accounting, staggered AI startup and the per-zombie path-computation guard.
- Roblox Studio runtime and device performance testing are still required before release.


## V29 — Larger swarms, no kill quota, and graphics tiers

- Removed the lifetime 800-zombie spawn cap. There is no required kill count to win; players progress by clearing the current horde and surviving the five-wave match. Optional challenges may still have their own objectives.
- Mobile wave sizes at Normal: 100, 150, 200, 250, 300. Mobile active-at-once cap: 60.
- PC wave sizes at Normal: 150, 225, 300, 375, 450. PC active-at-once cap: 240.
- Spawning remains staggered and pauses at the active cap until players thin the horde; this avoids creating the entire wave in one frame.
- Zombie base health is 90 with +6 per wave; standard zombie attack cooldown is 1.4 seconds. Common zombie damage values were reduced modestly to offset larger swarms.
- Weapon damage has been tuned slightly: SMG 18, Auto Shotgun 56, LMG 25, DMR 80, Sniper 120, Grenade Launcher 90, Heavy MG 32, Rocket Launcher 200. Other weapon values remain unchanged.
- Graphics presets now work distinctly: Low disables particles/blood/shadows; Medium enables reduced-rate bullet effects but keeps blood/shadows off; High enables full local effects and shadows. Mobile defaults to Low, PC defaults to Medium.
- CI validates source/configuration and Rojo build. Actual FPS, touch performance, weapon time-to-kill, and horde pathfinding still need Roblox Studio/device playtests.


## Project status and PC testing
- See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for implemented systems, known gaps and tasks blocked on Roblox Studio/Creator Dashboard.
- See [docs/PC_TEST_CHECKLIST.md](docs/PC_TEST_CHECKLIST.md) for the full import, gameplay, multiplayer, DataStore and performance test plan.
- Rooms now support same-server co-op when `PlatformConfig.MatchPlaceId = 0`; a separate reserved Combat Place is optional.


## K9 Scout companion
- Unlock and equip K9 Scout from FIELD DESK > COMPANIONS for 500 Yellow Coins.
- K9 follows its owner and briefly highlights a nearby infected target for the squad. Ownership and equipped companion persist in the player profile.


## Companion expansion
- K9 Scout — 500 Yellow Coins; follows the handler and marks infected within 55 studs.
- Recon Drone — 850 Yellow Coins; hovering follower that marks infected within 75 studs.
- Field Bot — 1,200 Yellow Coins; ground follower that marks infected within 62 studs.
- All companions are support-only, deal no damage, and use server-controlled follow/mark logic. Ownership and equipped selection persist.
- PC keybinds can be changed in the in-game KEYS panel for the current session; they are not yet saved across rejoins.


## Campaign
The Field Desk STORY tab contains four persistent chapters. Each chapter tracks cumulative zombie kills and cleared waves across deployments, awards Yellow Coins on completion, and unlocks the next chapter. Campaign objectives are optional and do not alter the five-wave match victory condition. Cutscenes and chapter-specific authored set-pieces remain future work.


## V35 - Graphics optimization and saved preferences
- Standard zombie nameplates appear only within 45 studs and health bars within 35 studs; the Mutated Brute boss keeps both within 250 studs.
- Super Low hides Decal/Texture instances and temporarily converts BasePart materials to SmoothPlastic. Original transparency and materials are restored when switching back to Low, Medium or High.
- Bullet tracers reuse a client-only pool capped at 20 Parts; excess simultaneous cosmetic tracers are skipped rather than creating more instances.
- Graphics preset and bullet/blood/shadow toggles are saved to the player's existing DataStore profile. PC platform startup no longer reapplies a delayed default over the saved preference.
- CI checks source assertions and the Rojo build. Actual FPS, memory and device impact still require Roblox Studio and real-device profiling.
