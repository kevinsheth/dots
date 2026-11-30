# Native gamescope MCP adapter pilot

The user-approved adapter reuses official rmcp plus native Rust evdev, x11rb and
generated Wayland gamescope bindings. No Python, video protocol, new gamepad,
generic shell/focus tool or route engine. It is not a fork of computer-use-linux;
the parent's unchanged ARM64 v0.7.8 doctor confirmed missing gamescope backends.

## Evidence status

- Linux ARM64 build and 28 offline tests passed (model contracts, fake backend,
  native watchdog-monitor/proc helpers). This is not native game input validation.
- Parent verified an earlier binary's MCP initialize, seven-tool listing,
  read-only discover/stop and clean exit. Controller identity/ranges were dynamic;
  gamescope v7/perf_query advertised. One steady SSH discovery RPC: 44 ms, not
  capture latency. Game absent, so no game-bound capture/query/action test.
- Parent's prior manual evdev prototype demonstrated the primitive, not this
  adapter's implementation. Live adapter input and capture remain unverified.

## Supported read-only workflow

Use a parent-approved, checksum-verified Linux ARM64 binary at a unique private
path. One SSH stdio process connects the actual MCP runtime; this skill does not
provide transport. Startup requires explicit runtime, compositor Wayland socket,
compositor X display and game X display(s); no hardcoded game/device identities.
Omit `--allow-input` and `--allow-capture` for initial discovery.

1. MCP initialize, tools/list, `discover {}`. Report capability errors verbatim.
2. If `game` is null, there is no target: stop, do not guess app ID/PID/event node,
   launch automatically, focus windows or change portals/permissions. Steam UI or
   stale window PID is not a game target. Owner decides any launch/load separately.
3. If owner verifies a game scene, call `telemetry` with exact discovered game,
   seconds 1..10 and explicit scene label. Samples have incomplete frame coverage;
   zero deltas are invalid, not infinite FPS. This is an API smoke, not benchmark.
4. `stop {}`, close transport and verify exact worker cleanup.

Separate parent-coordinated capture test enables only `--allow-capture`:
`connect {game:<discovered>,controller:null,ttl_ms:30000,hands_off:true}`, then
`observe {lease:<returned>}`. MCP returns PNG image plus identity/hash/timing
receipt; inspect visually. Capture can add thermal load. `stop` and close.

## Input is still a validation gate

Do not enable `--allow-input` just because offline tests pass. Only the owner may
approve live action tests, preserve saves, verify scene and keep all controls
hands off. Bind exact discovered game/controller. Fresh observation required for
each `tap` or `stick`; explicit scene confirmation is caller attestation, not AI
scene recognition. Default 50 ms, requested maximum 100 ms, stick magnitude
<=0.25. This is menu/camera/micro-movement pilot, not sustained traversal/combat.

Image receipt age <=1 second is conservative and may be too short for agent
reasoning; stale actions refuse, never execute blind. Each action consumes its
receipt. Renew before lease expiry with connect's existing lease token and null
game/controller, explicit hands-off and TTL 1..30 seconds; renewal preserves
target and invalidates images. Expired leases cannot be renewed.

Device-local prearmed independent watchdog retains exact controller/worker-lock
fds. A second hold-deadline ACK and liveness check precede press; full writes,
SYN_REPORT, finally neutral, watchdog completion and neutral kernel readback are
required for success. Release backstop includes 25 ms ACK/scheduling margin;
Linux is not real time. Device/cgroup/kernel failure can defeat release. Aborted
action or failed neutral latches closed; inspect with owner before worker restart
or handback. Never hide release failure, resume automatically or use SendEvent.

Keep tokens, images, process paths and receipts private. Latency beyond the one
discovery RPC is unmeasured. Obtain current artifact/checksum, build instructions
and parent smoke recipe from the research workspace's `STATUS.md` and
`integration/README.md`. Paths/hostnames are deployment configuration, not generic
skill defaults. Proposed launch/route code is excluded from the supported MCP.
