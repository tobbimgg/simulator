# Zombie Survival — Rust migration roadmap

This document is the feature-preservation ledger for the standalone port. The Roblox implementation on `main` remains the reference source and is not deleted or rewritten by this branch.

## Migration rules

1. Do not delete or modify the Roblox source as part of standalone migration.
2. Rebuild gameplay behavior in Rust; use Godot for scene composition, rendering, animation playback, input presentation and export.
3. Defer network-dependent features instead of silently dropping them.
4. Keep persistent player data versioned and migration-friendly before adding progression saves.
5. Each milestone must have a playable test build and a regression checklist before moving to the next.

## Milestone plan

### M0 — Native runtime and build foundation
- [x] Separate standalone project under `standalone-godot/`.
- [x] Rust GDExtension crate and Godot custom root class.
- [x] Basic Rust player movement, zombie state/chase, damage, wave spawning and kill counter.
- [x] CI targets for Linux validation, Windows x86_64 and Android ARM64 native extension builds.
- [ ] Green CI on all targets and Godot scene smoke test.
- [ ] Real Windows and Android device smoke tests.

### M1 — Stable single-player core
- [ ] CharacterBody-based player movement, collision and camera orbit.
- [ ] Mobile joystick, look area, fire, reload, melee and skill touch controls.
- [ ] Weapon ammo, reload, hitscan/projectile behavior, hit feedback and weapon switching.
- [ ] Zombie navigation, obstacle avoidance, anti-stuck recovery and server-independent local authority.
- [ ] Wave pacing, spawn budget, alive cap and deterministic end-of-wave handling.
- [ ] Pause, settings, graphics presets and restart/game-over flow.
- [ ] Performance profiles for low-end Android and ordinary Windows PCs.

### M2 — Combat and enemy variety
- [ ] Standard zombies and special infected.
- [ ] Boss encounters and readable telegraphs.
- [ ] Concealed spawn locations, ambushes, door breaches and sound-reactive behavior.
- [ ] Weapons, heavy weapons, consumables, ammo pickups and supply crates.
- [ ] Damage types, hit markers, audio and impact effects.

### M3 — Maps and objectives
- [ ] Modular city-ruins and military-base environment kits.
- [ ] Safe camp and mission preparation area.
- [ ] Multiple escape objectives (for example, evacuation vehicle, aircraft, boat or train).
- [ ] Chapter-specific maps, scripted events and cutscenes.
- [ ] Locked optional areas and key-item/breach interactions.

### M4 — Persistent progression (offline-first)
- [ ] Local profile save with versioned schema and safe write strategy.
- [ ] Class XP, weapon XP, coins and challenge currency.
- [ ] Class progression, perks and equipment.
- [ ] Weapon upgrades, attachments and cosmetics.
- [ ] Challenge modes and reward tables.
- [ ] Save migration tests and corruption recovery.

### M5 — Deferred systems
- [ ] Solo support bots and configurable squad composition.
- [ ] Expanded class roster and class-specific skills (including drone support).
- [ ] Pets/companions and animation sets.
- [ ] Cross-device save or cloud sync if a suitable backend is selected.
- [ ] Multiplayer rooms, matchmaking, reserved sessions and network replication — intentionally out of the first stable release, not permanently removed.

## Current prototype limitations

The first Rust scene is a technical blockout. It is not yet representative of the complete Roblox game: it currently uses primitive meshes, simplified movement, nearest-target shooting and direct zombie pursuit. It does not yet include production collision/navigation, proper weapon raycasts, touch joystick, persistent saves, finished assets, sound, animation or final Android/Windows application exports.

## Acceptance gates

- Rust unit tests and formatting pass.
- Linux Godot headless import and scene launch pass.
- Windows extension loads in the matching Godot build.
- Android ARM64 extension loads in a test APK on a physical device.
- No regression to the original Roblox branch.
- No milestone marked complete solely because source files were added; runtime validation is required.
