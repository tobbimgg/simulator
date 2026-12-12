# Roblox Studio test checklist (when a PC is available)

Do not publish publicly until the checks below are completed.

## A. Import and first boot

- [ ] Install Roblox Studio and Rojo on the PC.
- [ ] Clone `https://github.com/tobbimgg/simulator` and open the repository root.
- [ ] Run `rojo serve` and connect the Studio Rojo plugin, or follow the manual mapping in INSTALL.md.
- [ ] Confirm there is exactly one `ZombieSurvival.server.lua` Script under ServerScriptService.
- [ ] Confirm all 9 ModuleScripts are present under ServerScriptService/Services.
- [ ] Confirm all 6 LocalScripts are present under StarterPlayer/StarterPlayerScripts, including CampaignCutscene and CharacterEffects.
- [ ] Check Output for missing modules, infinite yield warnings and runtime errors.
- [ ] Set Max Players to 6.

## B. Lobby, solo and bots

- [ ] Join as one player; confirm Headquarters opens and character movement works.
- [ ] Select each class; verify the correct appearance and skill.
- [ ] Configure 0, 1 and 5 support bots; confirm team size never exceeds 6.
- [ ] Verify bots follow, shoot, take damage and rescue the owner when appropriate.
- [ ] Create a City Ruins room and start it with MatchPlaceId = 0; confirm local co-op deployment works.
- [ ] Repeat with Military Base; verify the map rebuilds before deployment.
- [ ] Join with 2–6 players; verify leader, ready state, join/leave and room cleanup.
- [ ] Publish a test build, enable Studio Access to API Services, launch two public servers, create a room in server A, refresh from server B and join; verify teleport and party auto-join.
- [ ] Verify global room records expire after 120 seconds and disappear when their owner closes an empty room.

## C. Combat and wave flow

- [ ] Fire every weapon; verify ammo, reload, range, hit registration and server-side damage.
- [ ] Test PC controls: RMB aim, LMB fire, R reload, V melee, F skill, G grenade, T flashlight, 1–3 weapon slots.
- [ ] Open KEYS and rebind each keyboard action; verify input works after rebinding and verify bindings persist after leaving and rejoining.
- [ ] Test mobile shoot/reload/skill/utility controls and camera.
- [ ] Verify Easy, Normal and Hard voting before Wave 1 and that difficulty locks after deployment.
- [ ] On Normal, verify Mobile waves are 100/150/200/250/300 and PC waves are 150/225/300/375/450.
- [ ] Confirm the active caps are 60 Mobile and 240 PC; the full wave should be spawned in batches as slots free up.
- [ ] Confirm there is no lifetime kill quota or 800-spawn match cap.
- [ ] Verify boss wave, special infected, gunshot attraction, dormant ambushes and door destruction.
- [ ] Select each campaign chapter, deploy, verify its intro camera/title and Skip button, then inspect its chapter landmark set.
- [ ] Equip each companion and verify its idle motion; check sprint dust, damage flash and healing pulse on low-end mobile graphics.
- [ ] Confirm victory is based on completing the five waves, not reaching a kill count.
- [ ] Verify optional challenges reward only when their own condition is met.

## D. Maps and AI

- [ ] Check City Ruins and Military Base spawn lanes, safe camp and all room entrances.
- [ ] Confirm zombies never visibly spawn in front of a survivor.
- [ ] Confirm zombies can path around buildings and obstacles without getting trapped.
- [ ] Check that breakable doors take damage, open/destroy correctly and do not block players after destruction.
- [ ] Check zombie pooling after repeated waves and verify no duplicate Died connections or zombie count drift.
- [ ] Verify blocked zombies recover by jumping, side-stepping or requesting a fresh path instead of pushing against the same wall.
- [ ] Verify zombies cannot damage survivors through solid walls; confirm they resume pursuit after a route opens.
- [ ] Check each original chapter route independently: Dead City boat/dock, Last Checkpoint train/rail switch, Silent Hospital ambulance/battery, Final Extraction plane/fuel pump.
- [ ] Confirm the preparation prompt must be completed before the vehicle's final evacuation prompt becomes available.
- [ ] Confirm prompt activation is rejected for dead/lobby players and for a scattered team outside the extraction radius.
- [ ] Test reconnecting or leaving while a match is active.

## E. Data and progression

- [ ] Use a separate unpublished test experience and enable Studio Access to API Services.
- [ ] Buy and equip weapons, upgrade damage, weapon stats, attachments, skins and class perks.
- [ ] Leave and rejoin; confirm Coins, Kills, unlocks, upgrades, skins, class and XP persist.
- [ ] Confirm autosave, PlayerRemoving save and BindToClose save do not produce errors.
- [ ] Change PC keybinds, leave and rejoin; verify saved settings load and duplicate/reserved keys are rejected.
- [ ] Verify optional challenges and blue-coin rewards.
- [ ] Unlock K9 Scout, Recon Drone and Field Bot; equip/unequip each, respawn and rejoin; verify correct follower model, follow height, marking range and no collision with players.

## F. Performance matrix

Test at least:
- [ ] Low-end Android, Low / Super Low.
- [ ] Mid-range Android, Low / Medium.
- [ ] PC, Medium / High.
- [ ] One player and a full 6-player team.
- [ ] Record client FPS, server Heartbeat, memory, network receive/send and maximum active zombies.
- [ ] Increase load gradually; do not assume the configured 60 / 240 active caps are guaranteed safe on every device/server.
- [ ] Check thermal throttling and long-session performance on phones.

## G. Before public release

- [ ] Configure a dedicated Combat Place only if reserved-server separation is desired; set its Place ID in PlatformConfig.lua.
- [ ] Test TeleportService in a published private test experience.
- [ ] Replace placeholder audio/animation assets with owned or licensed asset IDs.
- [ ] Test all four campaign chapters: select only unlocked chapters, accumulate kills and cleared waves across deployments, confirm completion reward and next-chapter unlock persist after rejoin.
- [ ] Confirm campaign progression is optional and does not change the five-wave match victory condition.
- [ ] Review all Output errors and run the GitHub Actions workflow again.
- [ ] Publish to a private test audience first.

- [ ] Verify each chapter's evacuation vehicle is reachable; trigger it and confirm living teammates must be within 60 studs.
- [ ] Trigger evacuation while zombies remain; confirm success, cleanup, extraction bonus and next chapter unlock.
- [ ] Confirm Normal plans 2,250 zombie spawns over five waves (350/400/450/500/550); Easy/Hard apply difficulty multipliers.
- [ ] Confirm Mobile keeps a 60-active-zombie cap and PC keeps 240 while the horde streams in batches.


## V32 expanded map and extraction playtest
- [ ] Confirm the outer district extends beyond the original city/base core and all four outer sectors are reachable.
- [ ] Confirm campaign map generation does not duplicate outer spawn markers when re-applied.
- [ ] Confirm the three chapter route tasks are in separate districts and cannot be completed from the vehicle.
- [ ] Confirm the preparation prompt stays locked until all three route tasks are complete.
- [ ] Confirm the final vehicle prompt stays locked until preparation is complete.
- [ ] Attempt to activate the vehicle directly at match start; extraction must be rejected.
- [ ] Complete all tasks, then attempt extraction while a living teammate is far away; extraction must be rejected until the team regroups.
- [ ] Verify waves continue after Wave 5 until extraction, with zombie health not scaling beyond the Wave 5 profile.
- [ ] Test zombie pathfinding, spawn visibility and performance in the new outer districts on Mobile and PC.


## V33 critical regression checks
- [ ] From Headquarters, fire, reload, open Shop, buy/equip a weapon, select a class and use lobby/matchmaking actions; confirm no remote handler throws a nil-index error.
- [ ] Join a published match through teleport; confirm the extraction prompt binds and all chapter setup continues.
- [ ] Simulate a DataStore read failure in a test experience; confirm the profile is not written back as a blank/default record by autosave, leave or shutdown.
- [ ] Equip the currently selected weapon repeatedly; confirm ammo and reserve do not refill. Confirm weapon buying/equipping is blocked after deployment.
- [ ] Leave a match while other players remain in Headquarters; confirm the old match is cleaned and a new room can start.
- [ ] Kill and recycle the same zombie model across multiple waves; confirm every new Humanoid can die, decrements the live count once and allows the wave to finish.


## V34 dormant ambush, explosion and effects checks
- [ ] Kill all active zombies while one or more room ambushers remain asleep; confirm the server wakes them and shows the team a warning instead of leaving the wave stuck.
- [ ] Verify awakened ambushers path out of their rooms and can be killed to finish the wave.
- [ ] Stand a support bot inside an Exploder/Bomber blast radius; confirm it takes damage and can be downed.
- [ ] Stand a player and bot behind another zombie; confirm Spitter and other visibility-dependent attacks are not blocked by the intervening zombie.
- [ ] Enable Blood FX on High quality, hit a zombie and confirm the blood particles emit. Confirm Low/Super Low still suppress cosmetic effects.


## V35 graphics optimization playtest
- [ ] Spawn a large group of standard zombies; confirm names are hidden beyond 45 studs and health bars beyond 35 studs.
- [ ] Spawn the Mutated Brute boss; confirm its name and health display remain visible within 250 studs.
- [ ] Switch to Super Low; confirm Decal and Texture objects disappear and BaseParts use SmoothPlastic.
- [ ] Switch Super Low to Low/Medium/High; confirm original texture visibility and each part's original material are restored.
- [ ] Create more than 20 simultaneous bullet events; confirm the client tracer pool never allocates more than 20 tracer Parts and recycles them after 0.055 seconds.
- [ ] Change graphics preset and each individual toggle, leave and rejoin; confirm all saved graphics settings load on the next session.
- [ ] Verify a fresh profile still defaults to Low on touch-only mobile and Medium on PC.
- [ ] Compare client FPS, memory, server Heartbeat and network usage with the same map, player count and wave before/after; record results separately for Low-end Android, mid-range Android and PC.

- [ ] Confirm PlatformClient does not overwrite saved graphics choices after the initial player settings load.
