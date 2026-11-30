---
name: begin-again-armada
description: Use when flattening, deploying, repairing, optimizing, or adding Steam artwork for Begin Again or Tale of Two Wastelands on an ARM64 Armada device.
---

# Begin Again on Armada

Use `/Users/kevin/Repos/begin-again-odin3/private/notes/runbook.md` for history and
`/Users/kevin/Repos/begin-again-odin3/README.md` plus `scripts/odin-preset` for
the complete reproducible procedure.

For live capture/input or frame-time benchmarking, also load
`handheld-game-testing`. Preserve .fos and .nvse save companions, coordinate
control ownership, and distinguish menu/loading/query smoke tests from valid
gameplay measurements. Launch through the existing Steam shortcut, not a
direct EXE command. Diagnostic-process memory starvation/OOM is a confounder,
not evidence of a Begin Again performance regression.

- Preserve saves, source files, the MO2 profile, and the working Proton prefix.
- Target `nvse_loader.exe`, not `FalloutNVLauncher.exe`.
- Keep Armada's ARM64 Proton mapping, shared Fallout New Vegas prefix, and game
  launch wrapper.
- Never force `SteamAppId` or `SteamGameId`; remove `PROTON_LOG` after diagnosis.
- Preserve the shortcut app ID so artwork remains attached.
- Fully stop and runtime-mask Steam before replacing `shortcuts.vdf` and
  `config.vdf`; back up, replace both, verify hashes, unmask, start, and re-read
  the live files after startup.
- Never publish game files, mods, saves, redistributables, Steam databases,
  restricted artwork, account identifiers, hostnames, API keys, or credentials.
- Preserve caches and prefer measured storage improvements over undocumented
  FEX, Proton, DXVK, filesystem, or game INI tweaks.
