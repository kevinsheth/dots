---
name: handheld-game-testing
description: Use when researching or testing agent capture, safe input control, or game performance telemetry on a Linux handheld running gamescope. Coordinate gameplay ownership before capture, launch, or input.
---

# Handheld game testing

Load the device and game-specific skills first. Start with read-only research;
identify installed versions and interfaces before invoking unfamiliar helpers.
Use [verified interfaces](references/interfaces.md) and the safety rules below.

## Integration direction

Use [non-Python integration selection](references/integration.md) before choosing
a runtime. Prefer existing libraries/MCP tools where their actual backends fit.
No Python runtime/client dependencies, embedded Python or collection of scripts
as the product. Existing experiments are evidence only. A skill provides rules,
not remote transport or missing input/telemetry capabilities. No dependency
installation or new library implementation before user/control-owner agreement.

The user-approved narrow native adapter now has offline validation and an earlier
parent-verified read-only MCP connection. Follow
[adapter pilot workflow](references/adapter.md); capture/game-bound telemetry and
Rust input delivery remain parent-validation gates. No route/playtester claims.

## Ownership and safety

- Exactly one person/session owns gameplay, launches, screenshots and input.
  A research agent does not take control because capture/input APIs exist.
- Do not stop games, restart Steam, install packages, change power/fan/driver
  policy, rewrite launch options or alter graphics without approval.
- Preserve the working Steam shortcut, ARM64 Proton mapping and prefix. Launch
  through Steam, not directly through the EXE.
- Back up complete save sets and companions before experiments that could
  autosave. No new game, save overwrite, quest changes or console cheats.
- Every probe has a timeout and exact-process cleanup verification. Never run
  `gamescope-type --help` speculatively: an observed orphan consumed several
  GiB of memory/swap and confounded a gameplay run with OOM.
- Do not read stats FIFOs while another consumer owns them. Read-only does not
  guarantee noninterference: a FIFO reader can steal records.

## Verified workflow and limits

1. Discover explicit SSH target, session runtime, compositor socket and current
   game process/window/app ID. Do not infer present state from old receipts.
2. Control owner obtains a fresh compositor frame with a unique filename,
   waits for a complete PNG and visually checks scene/focus before input.
   Black X11 captures do not establish a black physical display.
3. Prove one bounded reversible menu action; release every pressed input even
   after timeout, then observe again. A successful menu action does not prove
   unattended combat or a safe route through gameplay.
4. Input holds need a device-local release/watchdog, explicit stop control and
   renewed scene/focus checks. Local SSH cancellation does not guarantee a
   remote release. Never mix automated events with human held controls.
5. Read-only app frame-time queries can run while the user plays. Target the
   32-bit compositor app ID; log scene labels separately. Menu/loading/unknown
   runs are not gameplay benchmarks. Follow [benchmark rules](references/benchmark.md).

Keep screenshots, saves, logs and host/account details private. Generic tooling
must not embed private hostnames, paths, account IDs, credentials or game files.
Report capability discovery, API verification and gameplay validation separately.
