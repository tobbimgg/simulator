# Zombie Survival — Standalone Godot Edition

This is a new standalone port of the Roblox prototype. It is intentionally isolated under `standalone-godot/`; the original Roblox Luau source remains untouched.

## Current prototype scope

- Godot 4 project using GDScript and the compatibility renderer.
- Single-player third-person movement and camera.
- Basic hitscan rifle and reload loop.
- Simple zombie chase, melee damage and wave spawning.
- Procedural low-poly blockout arena.
- Basic HUD and touch-friendly Fire / Reload buttons.

## Deferred intentionally

Multiplayer, matchmaking, Roblox services, DataStore, cross-server rooms, support bots, campaign chapters, advanced classes, weapon attachment trees, pets/companions and complex extraction missions are not part of the first stable standalone milestone. They can be reintroduced in later milestones after the core loop is tested.

## Controls

- PC: WASD, mouse to look, left mouse to fire, R to reload, Escape to release the mouse.
- Touch: use the on-screen Fire and Reload buttons. Touch movement/camera controls are a follow-up task.

## Build

Open this folder in Godot 4. Use the Android export template and Android SDK/JDK for APK export. Use a Windows export template for a Windows build. The repository's GitHub Actions workflow will automate validation and artifact export once the required export templates/SDK configuration is available.

This prototype is an initial migration scaffold, not a feature-complete conversion and not yet validated on physical devices.
