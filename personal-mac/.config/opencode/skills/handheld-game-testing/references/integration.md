# Non-Python integration selection

Research snapshot: September 2026. No integrated runtime is yet validated on
Armada. User/owner agreement required before selection, implementation or install.
Private Python prototypes are historical evidence only, not skill workflows.

Update: user approved the narrow native backend adapter; an earlier build's
read-only MCP/discovery/stop was parent-verified. See [pilot](adapter.md) for
precise limits and remaining live gates. This supersedes the proposal-only
decision gate below, not the safety or no-install-without-owner rules.

## Existing choices

- [Moonlight C library](https://github.com/moonlight-stream/moonlight-common-c):
  mature remote video/controller transport. Needs host pairing/HTTPS orchestration
  and decoded-image integration; encoded callbacks alone are not agent screenshots.
- [Rust Moonlight library](https://github.com/MrCreativ3001/moonlight-common-rust):
  Sans-IO protocol, std/Tokio drivers, pairing and video/control interfaces. Newer
  implementation; inspected feature matrix lacks AV1/video encryption compared
  with C. Do not rebuild streaming when one of these fits.
- [Moonlight Web](https://github.com/MrCreativ3001/moonlight-web-stream): Rust/TS
  browser transport via WebRTC. Existing gamepad handling is not a turnkey agent
  stick API. Pin released versus development interfaces; use non-Python TLS setup.
- [computer-use-linux](https://github.com/agent-sh/computer-use-linux): Rust stdio
  MCP with desktop screenshots/window/keyboard/mouse tools and ARM64 build target.
  Gamescope-only capture, gamepad and presentation-query support are not documented
  validated capabilities. Screenshot targeting can raise/focus a window; portal
  prompts and uinput fallback can interfere. Do not call setup/focus/input tools
  to force a fit. Tool annotations are not authorization/ownership enforcement.

Sunshine streaming requires compatible capture/encoding, pairing and uinput
permissions. It can introduce a different virtual controller path; that is not
the existing-evdev primitive. Adreno encoding/current game delivery are unverified
on Armada. Flatpak/AppImage KMS restrictions matter. No installs, ACL changes,
new controllers, pairing or service restarts without owner approval.

## Decision gate

If an existing integration satisfies the approved workflow after validation,
use its real runtime tools through this skill. The skill does not create an MCP
connection, streaming endpoint, lease, gamepad injector or telemetry service.

For unchanged-routing gamescope capture/input/telemetry, a narrow Rust library
composition is a proposal, not implemented: wayland-client + generated gamescope
bindings, evdev, x11rb, zbus and rmcp adapter, over an existing persistent SSH
stdio transport. Evaluate upstream contribution first. Obtain agreement on
dependencies and gaps before writing a library. Do not produce ad-hoc scripts.

No reviewed candidate provides the entire requested safety contract unchanged:
exclusive expiring ownership, explicit stop, process-start/window/app ID checks,
fresh complete images before act, opened-fd controller identity/ranges, full
writes, neutral readback and independent prearmed release watchdog. Any approved
adapter must implement/test those gaps with conservative <=100 ms defaults.
InputPlumber SendEvent remains prohibited on installed 0.79.0.

All end-to-end Armada latency for these integrations is **unmeasured**. Report
cold connect separately from steady RPC/capture/frame age/release timing. Streaming
FPS and RTT do not measure game presentation FPS or guarantee every-frame data.
Preserve scene classification, overhead checks and benchmark limitations.

Keep endpoints/keys/images/logs private, avoid anonymous/public control and
third-party relays without approval. Pin revisions/checksums/licenses; disable
sensitive crypto tracing. Parent alone performs approved live validation.

Detailed candidate/dependency/provenance review is retained in the research
workspace at `docs/integration-recommendation.md`; it is not an installed runtime.
