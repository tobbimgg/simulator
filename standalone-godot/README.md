# Zombie Survival — Rust + Godot 4

Standalone migration is isolated on branch `standalone-godot`. The original Roblox Luau project on `main` is not modified.

## Architecture

- **Rust / godot-rust GDExtension:** gameplay runtime, player movement input, zombie state and chase, combat damage, health, wave spawning and kill tracking.
- **Godot 4:** rendering, scene tree, camera, UI nodes, input events, animation and platform export.
- **Renderer:** Compatibility renderer for a balanced Android/PC baseline.
- **Mode:** Single-player only in this milestone. No matchmaking, network sessions, cross-server rooms or multiplayer replication.

## Current prototype

The Rust extension registers `GameRoot` as the scene root. It creates a low-poly blockout arena, a third-person player, a basic HUD, a zombie wave loop and a simple nearest-target firing prototype.

This is a migration scaffold, not a feature-complete game. Collision-based navigation, proper aiming/raycast weapons, mobile virtual joystick, weapon inventory, save data, sound, animation, art assets and device profiling remain planned tasks.

## Toolchain

- Godot 4.8 stable
- Rust stable
- `godot` crate 0.5.6 (API baseline 4.7)
- Android NDK for Android ARM64 builds

The godot-rust project currently describes Android support as experimental. Android output must therefore pass CI and real-device smoke tests before being treated as production-ready.

## Local Rust build

From this directory:

```sh
cargo build --manifest-path rust/Cargo.toml
```

Windows:
```powershell
cargo build --manifest-path rust/Cargo.toml --release
```

Android ARM64 (with Android NDK installed):
```sh
cargo install cargo-ndk
rustup target add aarch64-linux-android
cargo ndk -t arm64-v8a -o bin/android build --manifest-path rust/Cargo.toml --release
```

Copy the generated native library into the matching path under `bin/` before launching the Godot project. The GitHub Actions workflow builds Windows and Android ARM64 GDExtension libraries and publishes them as artifacts.

## Important build distinction

The workflow currently builds and validates the native Rust extension libraries. It does **not yet produce a signed Android APK or a final Windows game installer**. Godot export templates, Android SDK/JDK configuration, export presets and signing secrets are required for those final packages and will be configured in a later build milestone.

## Deferred until the core game is stable

Multiplayer, matchmaking, cross-server rooms, companion bots, campaign chapters, advanced class trees, weapon attachment progression, pets and challenge modes. These are deferred, not permanently removed.
