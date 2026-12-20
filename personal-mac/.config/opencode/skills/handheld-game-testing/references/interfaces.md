# Gamescope interfaces

Verified on an Armada gamescope 3.16.29-ogc2+ session in September 2026;
recheck versions and advertised capabilities on other devices.

## Capture and discovery

Session owner only, substituting confirmed session/runtime and unique path:

```sh
XDG_RUNTIME_DIR=<runtime> GAMESCOPE_WAYLAND_DISPLAY=<socket> \
  timeout -k 1s 8s gamescopectl screenshot <unique-absolute-path>.png
```

Real Steam and game loading-screen PNGs were observed. Command may return
before file write; poll with a deadline, validate complete/decodeable data,
fetch the exact file and inspect visually. Never accept a previous image.
Upstream defaults to base-plane capture (game only), not every display layer.

No-argument `gamescopectl` prints features/display; `gamescopectl help` lists
console commands. `--help` is not a standard help flag. `take_screenshot` is
the private Wayland request name, while installed console help lists
`screenshot`. Use installed help, not binary strings alone.

Upstream CLI passes only its first argument string to the console; additional
parameters require one quoted string and parser verification. Avoid paths
with spaces and unverified screenshot-type syntax.

`gamescopestream [32-bit-appid-or-0] [PipeWire-target]` is a Wayland preview
window, not PNG export or a network server. `--help` becomes appid 0 and runs
the viewer. Do not start it in active gameplay to inspect its interface.

## Read-only telemetry

Control protocol v6+, feature `perf_query` (7), offers
`request_app_performance_stats(uint app_id)` and response
`app_performance_stats(app_id, frametime_ns_lo, frametime_ns_hi)`.
Combine as `(hi << 32) | lo`. Request opcode is 6, response event opcode 3 in
the inspected protocol. Re-arm after each response; upstream clears pending
requests on the next app presentation. Subscription does not steal stats.pipe.

A historical private experiment produced 173 positive frame-time samples in
a bounded 3-second query. Scene was unclassified; this proved telemetry, not
gameplay performance. It is not a recommended runtime dependency. Final
integration must be non-Python; see [selection guidance](integration.md).
Use explicit runtime/socket/appid, finite duration and external timeout.
Do not hardcode a device's app ID into reusable tooling.

Read-only `xprop -root GAMESCOPE_FOCUSED_APP GAMESCOPE_FOCUSED_WINDOW` on the
Steam/compositor X display identifies current app/window in the tested
session. The game X display need not expose these root properties. Query
samples are presentation deltas; exhaustive per-frame coverage is unverified.

## Input discovery, not authorization

Parent verified XTest Return on the game X display loading an existing save.
Exact focused title was checked and bounded release was part of the parent's
test. Recheck process/window identity and human key state before every action;
do not focus a window to bypass a mismatch.

InputPlumber 0.79.0 live introspection exposes CompositeDevice `SendEvent sv`
and `SendButtonChord as`. Version-matched source accepts bool buttons, double
scalars and vectors of doubles. SendEvent bypasses profile translation but
respects interception; inspect existing TargetCapabilities/InterceptMode.
SendButtonChord queues down/up in reverse-release order at 80 ms spacing.
Parent verified Start via SendButtonChord pausing/resuming gameplay.
**Do not use SendEvent on the installed 0.79.0 build:** a neutral vector call
panicked a tokio worker at client.rs:463 (blocking inside async runtime) and
timed out. No analog movement was delivered. This live failure overrides the
source-derived signature. Do not retry or restart the daemon without approval.
No keyboard target should be assumed. Do not change routing/profiles to make
an example work.

Gamescope's `<socket>-ei` is libei protocol, not text commands. Its inspected
server supports keyboard/pointer/buttons/scroll, not gamepad or touch. Clients
must negotiate seat/device capabilities, wait for resume, start emulation,
frame/flush and release before stop/disconnect. It still follows compositor
focus. Library/socket presence does not prove usable input.

Parent verified existing virtual Xbox evdev analog output: small camera turn
and forward movement, bounded EV_ABS+SYN_REPORT, neutral restoration and
device-local inherited-fd watchdog, without routing changes. This proves a
supervised primitive, not a reusable unattended driver.
Linux evdev write supports input_event injection, but game/Wine consumer path
must be checked first. Identity/capability/EVIOCGABS queries are read-only;
use O_RDONLY and no grab. Event numbers are unstable. Any parent-approved
injection must be device-local, bounded, pre-arm neutral restoration, append
SYN_REPORT and verify neutral afterward. Closing the fd does not reset ABS
state. Do not change ABS parameters, ACLs, routing or create another controller
without approval. libei has no gamepad axes and does not bypass engine-level
controller-mode keyboard/mouse filtering.

The reviewed temporary prototype hardcodes device/display and uses title-only
preflight. Do not recommend it as turnkey automation. A reusable driver must
discover/pin device identity, check game window/PID/app ID, require hands off,
recheck focus during holds, verify full writes and neutral readback, provide
explicit stop/ownership expiry and expose watchdog failures. Start supervised
actions at <=100 ms. Cgroup/device loss can defeat a watchdog; delayed neutral
can affect resumed human control. Never promise guaranteed release.

Sources:

- https://github.com/ValveSoftware/gamescope/blob/master/src/Apps/gamescopectl.cpp
- https://github.com/ValveSoftware/gamescope/blob/master/src/Apps/gamescopestream.cpp
- https://github.com/ValveSoftware/gamescope/blob/master/protocol/gamescope-control.xml
- https://github.com/ValveSoftware/gamescope/blob/master/src/wlserver.cpp
- https://github.com/ValveSoftware/gamescope/blob/master/src/InputEmulation.cpp
- https://github.com/ShadowBlip/InputPlumber/blob/v0.79.0/src/dbus/interface/composite_device.rs
- https://github.com/ShadowBlip/InputPlumber/blob/v0.79.0/src/input/composite_device/mod.rs
- https://libinput.pages.freedesktop.org/libei/
