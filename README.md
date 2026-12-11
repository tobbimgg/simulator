# simulator — Roblox Simulator

V1 source starter for the Roblox experience **simulator**.

## Included
- Server-authoritative Coins and ClickPower.
- Touch-friendly CLICK button.
- Server-side click cooldown.
- DataStore save/load with error handling.

## Project structure
```text
src/
├── ServerScriptService/SimulatorServer.server.lua
└── StarterPlayer/StarterPlayerScripts/SimulatorClient.client.lua
docs/INSTALL.md
```

## Platform limitation
Roblox Studio has no official Android app. Android can be used to edit these Luau files and manage the GitHub repository, but testing and publishing require Roblox Studio on Windows or macOS. A remote/cloud computer controlled from Android is a possible workaround, but it is not a native phone installation.

## Installation in Roblox Studio
1. Create a Baseplate experience.
2. Add `src/ServerScriptService/SimulatorServer.server.lua` as a Script under `ServerScriptService`.
3. Add `src/StarterPlayer/StarterPlayerScripts/SimulatorClient.client.lua` as a LocalScript under `StarterPlayer > StarterPlayerScripts`.
4. Publish the experience.
5. Enable Studio API access only when testing DataStore in a trusted test experience.

## Android workflow
Use GitHub in Chrome or the GitHub app to manage this repository. Do not install unofficial APKs claiming to be Roblox Studio for Android.

## Security
The client only requests a click; the server awards Coins. Do not accept client-supplied currency amounts. Validate and rate-limit every future RemoteEvent.