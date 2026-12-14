# Build validation notes

## CI workflow

The workflow builds the Rust GDExtension independently for:
- Linux x86_64: compile plus Godot 4.8 headless project import/launch.
- Windows x86_64: native DLL artifact.
- Android ARM64: NDK-built shared library artifact.

The Android job invokes cargo-ndk from `standalone-godot/rust`; this is required so Cargo discovers the crate manifest correctly.

## What passing CI proves

A passing native target proves that the Rust crate compiles for that target and that the artifact is uploaded. Linux headless smoke testing additionally checks that Godot can import and start the project with the Linux extension present.

It does not prove Android runtime compatibility on every device, final APK packaging, Windows gameplay correctness, touch usability, frame rate, or signed release readiness.

## Release gates

1. All three target jobs green.
2. Verify extension class registration and main scene launch.
3. Add Godot Android export templates and export preset.
4. Build a debug APK, install it on a physical ARM64 Android device, and test touch input.
5. Build a Windows test package and test keyboard/mouse input.
6. Profile on one low-end Android device and one ordinary PC before choosing default zombie limits.
