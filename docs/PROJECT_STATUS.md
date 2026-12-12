# Project status — Zombie Survival

Last code pass: V30, chapter intro scenes and landmarks, procedural companion idle animation, and cross-server public room directory.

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
- Four-chapter campaign progression is implemented in source: persistent chapter unlocks, selectable active chapter, cumulative kill + wave objectives, Yellow Coin completion rewards and a Story tab in Field Desk. Chapters are progression tracks over the existing City Ruins / Military Base maps; chapter-specific cutscenes and unique map layouts remain unfinished.
- Three support companions are implemented through Field Desk with persistent ownership/equip: K9 Scout (nearby threat marking), Recon Drone (longer-range marking) and Field Bot (medium-range marking). They are server-controlled followers and do not deal damage. Dedicated companion animations are not yet implemented.
- Match rooms are scoped to one public lobby server. There is no global cross-server room browser.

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
