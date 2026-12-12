# Zombie Survival - Roblox Studio setup (V29)

Roblox Studio has no official Android app. Android can edit this repository, but importing, testing and publishing require Roblox Studio on Windows/macOS or a remote computer. Avoid unofficial Studio APKs.

## Install scripts

Create a Baseplate experience. Add a Folder named `Modules` under ReplicatedStorage, then paste each complete file into the matching instance:

| Repository file | Studio location | Instance |
|---|---|---|
| `src/ReplicatedStorage/Modules/GameConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/WeaponConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/ProgressionConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/PlatformConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ReplicatedStorage/Modules/CompanionConfig.lua` | ReplicatedStorage > Modules | ModuleScript |
| `src/ServerScriptService/ZombieSurvival.server.lua` | ServerScriptService | Script |
| `src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayer/StarterPlayerScripts/LobbyMenu.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayer/StarterPlayerScripts/ProgressionMenu.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayer/StarterPlayerScripts/PlatformClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/ServerScriptService/Services/*.lua` | ServerScriptService > Services | 9 ModuleScripts |

Create the `Services` Folder under ServerScriptService and add all nine service ModuleScripts from the repository. Add all four LocalScripts under StarterPlayerScripts. Do not also add older experimental V1 scripts. RemoteEvents are created automatically.

## Current co-op room setup (V29)
- The room browser lists rooms created in the same public lobby server; it is not a global cross-server browser.
- With `PlatformConfig.MatchPlaceId = 0` (default), the room leader can start the party in the current server. The server rebuilds the selected City Ruins or Military Base map and deploys the ready party together.
- To use dedicated reserved match servers instead, create a second Place inside the same Roblox Experience and set its numeric Place ID in `PlatformConfig.MatchPlaceId`. Test TeleportService in a published private test experience; Studio local tests do not fully reproduce reserved-server teleport behavior.
- Party size is limited to 6. The leader is ready automatically; other members must mark Ready.

## V10 team rescue and performance
- In Creator Dashboard / Configure Experience, set Max Players to 6. The server also rejects players beyond the configured cap as a safety check.
- Each player starts with 6 bandages. When a teammate is at 35 HP or lower, approach and hold the RESCUE prompt; 1 bandage restores them to at least 60 HP.
- Solo bots each carry 6 bandages and can automatically rescue their owner when nearby and at critical health.
- SETTINGS now includes SUPER LOW. It disables most game-created visual effects, lighting, post-processing, shadows and surface textures client-side. It cannot force Roblox's global device graphics quality slider, so users should also lower Roblox graphics in the in-game menu if needed.

## V11 classes and loot
- CLASS opens a scrollable list of 12 roles. Choose before Wave 1; class selection locks when the first wave starts.
- SKILL activates the selected class ability; abilities have server-side cooldowns.
- Search Tier 1 / Tier 2 / Tier 3 / Heavy weapon caches. Each cache randomly selects and equips one weapon from its tier pool.
- Search Specialist Remains to collect Breaching Charges. Hold E or tap the prompt at the reinforced secret armory door to spend one charge and open it.
- Ammo crates have 5 shared uses total; the prompt disables when empty.

## Controls and shop
- Mobile: BẮN, NẠP and SHOP buttons.
- Desktop: left mouse to shoot, R to reload, B to open shop.
- Shotgun costs 350 Coins; SMG costs 500 Coins.
- V3: Runner is fast, Tank is durable and hits hard, Exploder detonates near survivors and deals area damage.
- V4: explore the hospital for first aid and the military outpost for ammunition.
- V5: each player gets a kill mission (10 zombies, reward 100 Coins). A Mutated Brute boss appears every 5 waves; defeating it awards 150 Coins to the credited player.
- V6: tap CLASS to select Assault, Medic, Scout or Engineer. Tap SKILL to use the class ability (45-second cooldown). Desktop: G activates the skill. Class selection is saved.
- V7: before Wave 1, tap MODE and vote Easy, Normal or Hard. The server uses the plurality vote; difficulty locks when Wave 1 begins. Desktop: M opens the vote panel.
- V8: tap SETTINGS to choose Low / Medium / High graphics. Medium is the default. Toggle bullet effects, blood effects and shadows separately. Desktop: P opens graphics settings. These are client-side visual preferences; dedicated bullet/blood particle effects are not yet part of this prototype.
- V8: explore the WeaponArmory building for ammunition. Zombie waves spawn from multiple surrounding sectors; server limits wave population and AI update frequency to reduce load.
- V9: if you are the only real player in the server, tap BOTS and select 0-5 support bots before Wave 1. Your total team size cannot exceed 6. Desktop: O opens the bot panel.
- V9: use the ProximityPrompt at weapon supply points in the Armory and Military Outpost to collect and equip weapons. Collected weapons are saved as unlocked.
- V9: bullet tracer and blood hit particles are rendered locally. Turn each effect ON/OFF independently in Settings; both are OFF by default at Medium quality.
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

Set maximum players to 6 and test with Test > Start with 2 Players. Test on low-end phones and desktop before publishing. Compare Low/Medium/High with multiple players and inspect the Developer Console. The game has not yet been Studio-tested in this workflow.


## V12 Dronemaster and Horde Supply Station
- Select Dronemaster, then open DRONE and tap DEPLOY DRONE (or use SKILL). Each deployment spends one of two charges; the drone has 20 shots and operates for up to 25 seconds.
- In the DRONE panel, choose ME or a teammate to assign who the drone follows and protects.
- Pick up green Equipment Bags on the map to restore one charge.
- Each cleared wave grants 15 Supplies. Visit the Horde Supply Station at the survivor camp to buy a Drone charge for 10 Supplies or unlock Auto-Recharge for 40 Supplies.
- Auto-Recharge restores one charge every 90 seconds up to the maximum. The perk is saved to the player profile.


## V13 Roblox compatibility updates
- The Horde Supply Station is usable by every class: ammo restock costs 5 Supplies and a medical kit (+50 HP) costs 10 Supplies. Dronemaster can additionally buy Drone charges and Auto-Recharge.
- All station purchases are validated by the server and require standing near the actual station.
- For a Rojo workflow, open `default.project.json` from the repository root and sync the mapped folders to Roblox Studio. Without Rojo, create every instance in the updated manual installation table above, including the Services folder and LobbyMenu LocalScript.
- Recommended experience settings: Max Players 6; enable StreamingEnabled for the large city map; test with API Services enabled only in a separate test experience; use the Device Emulator for phone aspect ratios and touch controls.


## V14 - Main Menu and modular server layout
- The headquarters menu includes direct Super Low, Low, Medium and High graphics presets; the menu communicates with the existing client graphics controller.
The repository now maps these additional Roblox instances:
- `ServerScriptService/Services`: six ModuleScripts for zombie validation, weapon rules, class rules, bot limits, wave scaling and DataStore persistence.
- `StarterPlayer/StarterPlayerScripts/LobbyMenu`: vintage military main menu LocalScript.
- The player first enters the headquarters lobby. Select **Deploy / Chơi → Horde Mode** to enter the active survival session.
- The Armory, Classes, Upgrades and Missions pages use the existing server remotes. Weapons that are not sold in the shop are labelled as field pickups.

**Refactor scope:** V14 moves service rules and DataStore persistence into ModuleScripts. `ZombieSurvival.server.lua` remains the bootstrap and still owns the large map, AI and event orchestration blocks; migrate those blocks in a later tested pass rather than deleting the working entry point.


## V15 zombie AI module
- Add `src/ServerScriptService/Services/ZombieAIService.lua` as a ModuleScript under `ServerScriptService > Services`.
- Zombie target selection, chasing, normal attacks and Exploder area damage now run through this service. Kill rewards and mission tracking remain in the main server script.
- Players still in the headquarters lobby are ignored by zombie targeting. Deploy to Horde Mode to become a valid target.


## V16 - Swarm Rush progression and run-only loot
- Swarm Rush currently ends after five cleared waves. The target duration is 5-10 minutes; actual duration varies with player count, difficulty and combat pace.
- Add no extra inventory persistence for map pickups. Weapons found in field caches are temporary; ammo, bandages, Breaching Charges, Drone charges and Supplies reset with the server session and are not written to the permanent profile.
- Persistent profile data includes Yellow Coins (legacy `Coins` stat), Blue Coins, per-class XP and per-weapon XP. Blue Coins are earned through the V17 Challenge contracts.
- End-of-run rewards are shown in the lobby. Full class perk trees, weapon attachments, cosmetics and Challenge Mode reward shop are not yet implemented.


## V17 progression and customization
- Add `ProgressionConfig.lua` as a ModuleScript under ReplicatedStorage > Modules.
- Add `ProgressionMenu.client.lua` as a LocalScript under StarterPlayer > StarterPlayerScripts.
- The FIELD DESK button opens Perks, Attachments, Upgrades, Skins and Challenges. Use it from headquarters before deployment.
- Perks unlock at class levels 2 and 5. Attachments and individual weapon upgrades use Yellow Coins; skins are also purchased with Yellow Coins.
- Select one Challenge contract before deploying. A completed five-wave run awards its Blue Coins only if the contract condition is met.
- Hit markers display only for confirmed zombie hits. Audio catalogue entries are intentionally blank until verified audio asset IDs are added; this build does not yet play unique weapon/zombie audio.
- Current skins recolor the blocky weapon model only. Test all purchases, DataStore persistence, mobile UI scaling, reload capacity and match challenge conditions in a separate Studio test experience before publishing.


## V18 swarm performance and anti-exploit notes
- No extra Roblox objects need to be created manually for pooling or collision groups. The server creates `ZombiePool` in ServerStorage and registers `ZombieGroup` automatically.
- Dead zombies are hidden and moved into ServerStorage after a short delay. Reused models have their health, parts, tags and AI generation reset. The pool is capped at 40 stored models.
- Active zombie count stays capped at 28 and spawns are spaced by 0.45 seconds. Do not raise these caps for mobile servers without profiling memory, server heartbeat and client FPS first.
- Zombie collision is disabled between zombie body parts and world geometry; server raycasts still query the torso/head. Humanoid states unrelated to running and attacking are disabled.
- All purchase prices, unlock ownership, rewards and damage remain server controlled. Remote spam is rate limited per player; a client request cannot choose its own price or directly grant currency.
- Client visuals are cosmetic only. The server remains authoritative for zombie health, kill credit, ammo, damage, challenge completion and persistent data.
- Studio test checklist: deploy and clear multiple waves; confirm a pooled zombie respawns with full health and correct color/type; confirm old kill credit is not reused; test torso/head hits; spam shop and upgrade buttons; leave/rejoin and verify profile persistence; profile server and mobile client performance with 10, 20 and 28 active zombies.
 
## V19 — Thiết lập máy chủ Mobile / PC

1. Trong cùng Roblox Experience, tạo Place thứ hai tên **Combat**.
2. Publish Place Combat, sao chép Place ID.
3. Mở `src/ReplicatedStorage/Modules/PlatformConfig.lua`, thay `MatchPlaceId = 0` bằng Place ID vừa sao chép.
4. Đưa cùng project Rojo vào Place Combat và publish cả hai Place.
5. Bật quyền truy cập API khi kiểm thử trong Studio. Teleport chỉ hoạt động sau khi Experience có Place Combat đã publish.

Sảnh dùng nút **CREATE HORDE MATCH** để đặt trước máy chủ riêng. Thiết bị Mobile tự chọn profile Mobile (Low, giới hạn zombie thấp hơn); PC chọn profile PC (Medium, mật độ zombie cao hơn). Nếu chưa điền Place ID, game sẽ hiện hướng dẫn cấu hình thay vì giả vờ chuyển map.

PC hiện có tâm ngắm động và camera recoil nhẹ. Ragdoll xác zombie, blood decals lưu lại, muzzle flash chiếu sáng môi trường và Streaming radius riêng vẫn là các hạng mục tiếp theo, chưa được bật trong bản này.
 
## V20 — Điều khiển PC, kiểm tra Server và Zombie đặc biệt

- PC: chuột phải ngắm, giữ chuột trái bắn liên thanh, R nạp đạn, V đẩy lùi cận chiến, F kỹ năng Class, G ném lựu đạn, T đèn pin, 1/2/3 đổi súng.
- Nút **KEYS** mở bảng đổi phím trong phiên chơi: chọn thao tác rồi nhấn phím mới.
- PC ẩn nút cảm ứng, khóa chuột giữa màn hình khi chiến đấu; Mobile giữ điều khiển cảm ứng và đồ họa thấp.
- Server xác thực thao tác cận chiến/lựu đạn, sát thương súng, đạn và tốc độ bắn; dữ liệu và phần thưởng vẫn do Server xử lý.
- Thêm kiểm tra vận tốc bất thường; zombie tiếp tục do Server sở hữu network, dùng Object Pooling và tắt các trạng thái Humanoid không cần thiết.
- Thêm năm biến thể Charger, Stalker, Spitter, Screamer, Bomber với hành vi chiến đấu và dấu hiệu hình ảnh cơ bản.

**Chưa có trong V20:** Defense Kits có thể đặt (dây thép gai, bẫy điện, Auto Turret nạp đạn, súng máy cố định do người chơi điều khiển), ragdoll/vết máu client, âm thanh riêng và cảnh báo hướng Screamer. Các phần này cần lượt triển khai riêng để kiểm thử tương tác và hiệu năng.


## V21 — Rooms and map setup

- Updated source adds the headquarters room browser: Create, Join, Ready, Leave and leader-only Start.
- A room supports up to 6 real players. All members except the leader must be Ready before launch.
- Set PlatformConfig.MatchPlaceId to the published Combat Place ID. The Combat Place must contain the same updated scripts and modules.
- Teleport data includes Horde mode, platform and mapId. The Combat server builds City Ruins or the separate Military Base map from this data.
- The room browser is local to one lobby server instance; a global cross-server browser is not included.
- Test with Roblox Studio multi-client server and a published Experience. TeleportService cannot be fully validated by static source checks.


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


## V25 platform performance profiles

The match server selects its limits from PlatformConfig.lua using the platform passed through matchmaking:

| Setting | Mobile | PC |
|---|---:|---:|
| Active zombies | 50 | 200 |
| Pooled zombies | 60 | 220 |
| Spawn interval | 0.65s | 0.45s |
| AI think interval | 1.15s | 1.0s |
| Path refresh | 7.5s | 5.0s |
| Concurrent path computations | 2 | 6 |

The AI now blocks overlapping path calculations per zombie. GitHub Actions automatically runs the Rojo build and tests/test_platform_profiles.py on pushes to main, pull requests, and manual runs. This catches configuration regressions and build issues, but cannot simulate live Roblox physics, pathfinding, replication or FPS. Test those in Studio with separate mobile/PC devices or emulators before publishing.


## V28 gunfire, ambush and door breach

Both platforms now use the same five-wave spawn schedule (40/80/120/160/200 at Normal) and a shared hard limit of 800 zombie spawns across the entire match, including bosses and Screamer reinforcements. Active-at-once limits remain 60 on Mobile and 200 on PC for performance. Reaching either limit does not win the match; the five-wave completion rule is unchanged.

Gunshots register short-lived server sound events. Zombies can divert toward nearby gunfire; dormant zombies in room interiors wake when a survivor approaches or gunfire is heard. Barricaded room doors can be opened by survivors or damaged and destroyed by zombies. The hangar and reinforced armory door also carry the breakable-door tag.

CI checks source-level wiring and configuration only. Verify door collision, pathfinding around room geometry, and actual Mobile/PC performance in Roblox Studio before publishing.

## V27 target and spawn optimization

The active zombie cap is 60 at once on Mobile and 200 at once on PC. These values do not end a match: the five-wave completion rule remains the victory condition. The per-wave spawn budget is separately set to 60/200. Defeated zombies free an active slot; the pool may reuse their models.

Zombie AI shares a 0.3-second target snapshot across all active zombies, rather than each zombie rebuilding the Players/Bots target list. Close pursuit also avoids repeatedly issuing the same movement destination. CI checks these source-level safeguards; live Roblox Studio physics, replication, pathfinding and FPS testing remain necessary.

## V26 large-horde stability

Zombie pooling uses a global total counter across all zombie types, rather than allowing the full pool allowance for every type. When a model is reused, the total pooled count decreases; when it is stored, the count increases only if the platform pool limit has room. This keeps the actual retained model count within the Mobile/PC budget. AI tasks are also given a randomized initial delay so 50 or 200 zombies do not all begin their target scan on the same frame.

CI checks these safeguards automatically, but it does not run Roblox physics, replication, or device FPS tests. Perform a live server test on both a low-end phone and a PC before publishing.


## V29 — Horde scaling and graphics optimization

No lifetime zombie spawn cap remains and no kill quota is required to win. The current match remains five waves; each wave ends when its horde is cleared. Optional challenges may have separate objectives.

Normal wave sizes:
- Mobile: 100 / 150 / 200 / 250 / 300; at most 60 zombies alive at once.
- PC: 150 / 225 / 300 / 375 / 450; at most 240 zombies alive at once.

The server staggers spawning and waits when the active-zombie cap is reached. This means wave size is the number of zombies in that wave, not the number spawned simultaneously.

Balance changes: zombie base health 90 (+6 per wave), standard attack cooldown 1.4 seconds, and slightly reduced common zombie damage. Weapon damage is tuned for the new horde scale. Graphics settings: Low disables costly effects, Medium uses reduced-rate bullet effects, High enables full effects/shadows. Mobile starts at Low; PC starts at Medium.

CI verifies configuration, source-level regression assertions and Rojo build only. It does not measure real device FPS or replace Roblox Studio gameplay testing.


## V29 graphics and horde profiles
- Normal Mobile waves: 100 / 150 / 200 / 250 / 300; active-at-once cap 60.
- Normal PC waves: 150 / 225 / 300 / 375 / 450; active-at-once cap 240.
- There is no lifetime zombie spawn cap and no kill quota required to win. Five-wave completion remains the match victory condition; optional challenges have their own optional objectives.
- Low disables local particles, blood and shadows. Medium uses reduced-rate bullet effects. High enables full local effects and shadows. Mobile defaults to Low; PC defaults to Medium.
- See [PROJECT_STATUS.md](PROJECT_STATUS.md) for implemented/deferred scope and [PC_TEST_CHECKLIST.md](PC_TEST_CHECKLIST.md) for the full Studio test plan.


## K9 Scout companion
- Open FIELD DESK > COMPANIONS at Headquarters.
- Unlock K9 Scout for 500 Yellow Coins, then equip it. The K9 follows its owner and briefly highlights the nearest infected within 55 studs for the whole squad every 3 seconds.
- Companion ownership and equipped selection are saved to the player profile. Companions can be changed at Headquarters, not during an active wave.


## Campaign chapters
The Field Desk now includes a STORY tab with four persistent chapters:
1. Dead City — 30 kills and 2 cleared waves; 250 Yellow Coins.
2. Last Checkpoint — 55 kills and 3 cleared waves; 400 Yellow Coins.
3. Silent Hospital — 80 kills and 4 cleared waves; 600 Yellow Coins.
4. Final Extraction — 100 kills and 5 cleared waves; 900 Yellow Coins.

Chapter objectives accumulate across deployments. Select an unlocked chapter while in Headquarters. Campaign objectives are separate from match victory; a match is still won by completing its five waves, with no mandatory kill quota. The listed map is a recommendation, not a hard map lock.


## PC keybind persistence
The PC-only KEYS panel supports rebinding Aim, Reload, Melee, Class Skill, Grenade, Flashlight and weapon slots 1–3. The server validates key names and rejects reserved or duplicate keys, then saves the settings with the player's profile. Left Mouse Button remains the fire input and is not remappable in this version.
