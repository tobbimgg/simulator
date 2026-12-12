# Project status — Zombie Survival

Last code pass: V37, distance-based zombie AI LOD, V36 server work reduction, and V35 graphics preferences.

## Implemented in the repository

- Third-person Roblox survival foundation, procedural City Ruins and Military Base maps, safe camp, buildings, supplies, doors and hidden spawn lanes.
- 1–6 player party rooms with a MemoryStore-backed cross-server room directory. Players joining a listed room are teleported to its public server and attached to the in-memory party. `PlatformConfig.MatchPlaceId` can still route a party to a reserved Combat Place.
- Solo support bots (up to five), rescue/bandages, ammo and medical supplies, weapon pickups and loot caches.
- Weapon inventory/shop, server-validated firing/reload/damage, melee shove, grenades, class abilities, drone, class perks, weapon upgrades, attachments and skins.
- Persistent player profile through DataStore, autosave, leave-save and shutdown-save.
- Five-wave matches, difficulty voting, optional personal kill mission, optional end-of-match challenges and boss waves.
- Zombie variants, gunshot hearing, dormant room ambushes, breakable doors, concealed spawning, pathfinding throttling, pooling and shared target caching.
- Mobile/PC performance profiles and client Low/Medium/High/Super Low visual presets.
- PC controls: right mouse aim, left mouse fire, R reload, V melee, F class skill, G grenade, T flashlight, 1–3 weapon slots. The in-game KEYS panel supports keyboard rebinding; server validation rejects invalid/reserved/duplicate keys and saves preferences in the player profile.
- CI source/config tests and Rojo project build.

## Remaining work that can be prepared without Roblox Studio

- Keep expanding regression tests and maintain the installation / test checklist.
- Review balancing values after the first real playtest; source-level numbers are only initial tuning.
- Replace procedural blockout visuals with final authored assets when available.
- Add real sound and animation asset IDs. Audio config intentionally contains empty placeholders; do not ship unverified asset IDs.
- Four-chapter campaign progression is implemented in source: persistent chapter unlocks, selectable active chapter, cumulative kill + wave objectives, Yellow Coin completion rewards and a Story tab in Field Desk. Each chapter now generates its own original route layout and transport objective through CampaignMapService; the City Ruins / Military Base foundations are still shared, so these are distinct chapter routes rather than four fully separate place files.
- Three support companions are implemented through Field Desk with persistent ownership/equip: K9 Scout, Recon Drone and Field Bot. They are server-controlled followers and do not deal damage; procedural idle motion is included, with final rigged animations still pending.
- Match rooms are listed through a MemoryStore-backed cross-server directory; cross-server joins require live published-server validation.

## Requires a Roblox account / Creator Dashboard / Studio

- Publish the experience and configure its player limit to 6.
- Enable Studio API access in a separate test experience to validate DataStore behavior.
- If separate reserved combat servers are wanted, create a second Place in the same experience and enter its Place ID in `PlatformConfig.MatchPlaceId`. This is optional now because local co-op fallback works when the value is 0.
- Verify TeleportService only after publishing; teleports do not behave like normal local Studio play.
- Run real multiplayer tests, mobile touch tests, PC input tests, pathfinding/door collision checks, DataStore persistence tests and FPS/server-heartbeat measurements.
- Fix any issues revealed by those runtime tests before publishing publicly.

## Important distinction

GitHub Actions validates repository configuration, static assertions and the Rojo build. It does not execute Roblox physics, Humanoid movement, PathfindingService, TeleportService, DataStoreService, replication or device performance.


## New V30 pass

- Campaign intro cutscenes: chapter title, subtitle, short story line, camera pan and Skip button.
- Campaign landmark pass: emergency radio tower, military checkpoint gate, hospital wing, and extraction pad are generated for the selected chapter. These are distinct landmark sets layered onto the existing map foundation, not four fully separate authored levels yet.
- Companion idle motion: K9 tail sway, Recon Drone hover/rotor spin, and Field Bot beacon pulse.
- Survivor effects: local damage flash, healing pulse and sprint dust, designed as lightweight cosmetic feedback.
- Cross-server room directory: public rooms are indexed in MemoryStore for 120 seconds; joining a global room teleports the player to its public server, where the local party record accepts them.
- Cross-server matchmaking requires published experience servers and Studio Access to API Services enabled for testing. MemoryStore and Teleport behavior still need multi-server live validation.


## Evacuation and horde scale update

- Standard Normal campaign deployment plans 2,250 zombie spawns across five waves: 350 / 400 / 450 / 500 / 550. Easy/Hard difficulty modifiers scale this target.
- Simultaneous active-zombie caps remain 60 Mobile and 240 PC; the horde streams in batches.
- Every chapter has an evacuation vehicle prompt. Living teammates must gather within 60 studs; one survivor can trigger departure.
- Escaping ends the match successfully without clearing remaining zombies, awards the extraction bonus, and unlocks/selects the next campaign city. Kills are not an extraction requirement.
- Studio validation remains required for prompt placement, spawn throughput, mobile performance and multiplayer extraction.


## V31 — Original evacuation routes and zombie AI recovery

- Four original chapter route sets are generated in source: Dead City canal dock with a rescue boat; Last Checkpoint rail yard with an evacuation train; Silent Hospital ambulance bay; Final Extraction airfield with a transport plane.
- Each route has a two-step departure objective: prepare the route (lower dock gate / switch rail / install ambulance battery / fuel aircraft), then activate the vehicle's evacuation prompt.
- The server validates that the activating survivor is alive and close to the prompt. Living teammates must be within the configured team radius; one player cannot extract a scattered team.
- Evacuation ends the deployment successfully while any remaining zombies are left behind. It awards the extraction bonus and advances campaign chapter unlocks without a kill quota.
- Zombie AI now checks line of sight before direct attacks and ranged special attacks, and detects stalled movement to request a fresh path or side-step around obstacles.
- Normal difficulty plans 2,250 zombie spawns over five waves (350 / 400 / 450 / 500 / 550). Active-at-once caps remain 60 Mobile and 240 PC; the full spawn plan is streamed through those slots.
- These are original procedural Roblox-style blockouts, not copied or recreated layouts from another game. Roblox Studio playtesting is still required for navigation, collisions, prompt reachability, vehicle feel and performance.


## Current evacuation rules

- Normal mode schedules 2,250 zombies per five-wave city deployment (350, 400, 450, 500, 550). The active-at-once limits remain 60 on Mobile and 240 on PC.
- The route has a preparation interaction and a separate vehicle departure interaction. Living teammates must regroup within the configured radius before departure.
- Successful departure wins the deployment with remaining zombies alive, grants the evacuation reward, and advances the player's active Campaign chapter.


## V32 — Expanded districts and multi-stage extraction

- Expanded each campaign chapter with a 940 × 940 stud playable district extension connected to the existing map core by broad boulevards and outer roads.
- Added twelve blockout buildings, roadside abandoned vehicles, barriers, outer boundary walls and eight concealed outer spawn lanes. Campaign spawn markers are cleaned before regeneration to avoid duplicates.
- Chapter-specific route tasks are spread across separate districts; survivors must travel around the map and complete three separate interactions before the transport preparation station unlocks.
- Transport preparation is a fourth interaction. Only after all three route tasks and vehicle preparation can the final vehicle prompt be used.
- Server-side extraction validates route completion, vehicle preparation, player health, proximity and team regrouping. Running directly to the vehicle no longer wins the match.
- Wave 5 is no longer an automatic match result. The planned five-wave horde remains 2,250 spawns on Normal; after Wave 5 is cleared, the match stays active while the team completes the evacuation route. No additional wave is spawned, and the team must still complete all route tasks, prepare the transport and regroup to win.
- Spawn selection now searches farther into the expanded map. Mobile/PC active-zombie caps remain unchanged.
- Map geometry is an original project-authored blockout. Roblox Studio playtesting is still needed for streaming, pathfinding through the outer districts, collision, prompt access and device performance.


## V33 — Critical server regression fixes

- Moved the remote rate-limit table before its closure so Fire, Reload, Shop, Lobby, Class, Matchmaking and other remote handlers no longer index a nil global.
- Forward-declared drone cleanup and extraction prompt binding; teleport joins defer prompt binding until the setup function is assigned.
- A failed DataStore load marks the profile as unsafe to save. Autosave, leave-save, shutdown-save and progression save calls skip that profile instead of overwriting a potentially valid stored record with defaults.
- Weapon purchases and equipment changes are restricted to Headquarters. Equipping the already-equipped weapon no longer refills magazine or reserve ammunition.
- A match is cleaned up when its last deployed player leaves or returns to the lobby; wave spawning and Wave 5's evacuation wait stop when no deployed players remain.
- Pooled zombies receive a fresh Humanoid on reuse so a previous death lifecycle cannot prevent a later wave from observing another death.
- GitHub Actions source assertions and the Rojo place build pass. These checks do not replace Roblox Studio runtime testing.


## V34 — Dormant ambush, explosion and visual-effect fixes

- Dormant room ambushers remain part of the wave. When no active zombies remain, the server wakes any surviving dormant ambushers and notifies the team; they then path toward survivors so the wave cannot soft-lock on a hidden sleeper.
- Exploder and Bomber blast damage now applies to living support bots in range as well as deployed players.
- Zombie target-visibility raycasts exclude the entire Workspace.Zombies folder, preventing other zombies from blocking line of sight to players or bots.
- Blood particle emitters are parented to their world anchor before Emit(5) is called.
- Source regression assertions and Rojo build validate wiring; Studio combat/AI behavior still requires runtime playtesting.


## V35 — Graphics optimization and persistent preferences

- Zombie Humanoids now use Subject display distances: standard infected names appear within 45 studs and health bars within 35 studs; the Mutated Brute boss keeps both visible within 250 studs.
- Super Low now hides Decal and Texture instances and temporarily changes BasePart materials to SmoothPlastic. Original transparency and material are stored as attributes and restored when leaving Super Low; Low retains map textures/materials.
- Bullet tracers now use a client-side reusable pool capped at 20 Parts. When all 20 are active, additional cosmetic tracers are skipped instead of allocating more Parts.
- Graphics preset and individual bullet/blood/shadow toggles are sanitized and saved in the existing player profile through the Settings RemoteEvent. Existing PC keybind persistence remains separate.
- Source regression assertions and the Rojo build validate the code path. FPS, memory, rendering restoration, and device-specific impact still require Roblox Studio and real-device profiling.

- V35 follow-up: platform startup no longer reapplies delayed graphics defaults over saved preferences; the Settings RemoteEvent now accepts only the four supported graphics/keybind actions.


## V36 — Server work reduction and config-driven tests

- Zombie AI caches each zombie's line-of-sight result for 0.35 seconds while it is tracking the same target. This reduces repeated raycasts on every think tick; target changes trigger an immediate fresh check.
- Wave/HUD state broadcasts are coalesced over a 0.12-second window so rapid spawn/death bursts send the latest state once instead of one RemoteEvent per event.
- Performance tests now compare Mobile/PC zombie caps relationally and read the configured values instead of requiring the literal values 60 and 240. Changing caps no longer requires editing those assertions.
- This pass does not change zombie caps, pathfinding intervals, or the 100-stud visibility requirement. It does not claim an FPS gain; server MicroProfiler/Heartbeat and network traffic still need a live Studio test.
- Workspace StreamingMinRadius/StreamingTargetRadius are place-wide Workspace streaming settings, not a safe per-player view-distance slider. The game supports mixed mobile/PC players in a shared server, so per-player view distance must use client-only, allowlisted decorative-object culling rather than changing global streaming settings. Protected gameplay geometry, objectives, evacuation vehicles, bosses, and zombies must remain visible.


## V37 — Distance-based zombie AI LOD

- Added a three-tier AI think cadence: full configured interval within 110 studs, far interval beyond 110 studs, and very-far interval beyond 180 studs.
- Mobile profile uses 1.15 / 1.8 / 2.6 seconds; PC uses 0.85 / 1.25 / 1.8 seconds for near / far / very-far tiers.
- The LOD changes server-side AI scheduling only. It does not hide zombies, alter client render distance, reduce zombie spawn totals, or change attack damage. Zombies remain subject to normal client visibility and the 100-stud minimum visibility requirement in the planned client culling system.
- Trade-off: distant zombies can reacquire targets, respond to noise, or refresh pursuit decisions more slowly. Nearby combat keeps the original think interval.
- Source regression tests validate the tier configuration and thresholds. Actual server CPU/Heartbeat impact and gameplay responsiveness require Studio profiling with identical wave/player conditions; no FPS or CPU gain is claimed.
