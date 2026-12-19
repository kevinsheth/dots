---
name: odin3-armada
description: Use when managing the AYN Odin 3 running Armada OS, installing or transferring games, configuring Steam or emulators, preserving saves, updating Armada, or troubleshooting Armada, SSH, Tailscale, storage, and boot access.
---

# Odin 3 Armada

Use the confirmed passwordless SSH alias for routine work. Do not ask Kevin for Armada's default password unless key authentication has been tested and failed.

## Device And Access

- Device: AYN Odin 3 Pro, SM8750
- Armada image initially installed: `20260915`
- SSH alias: `odin3-armada`
- Tailscale hostname: `odin3-armada`
- Tailscale IP: `100.125.51.55`
- SSH account: `armada`
- Private key: `/Users/kevin/.ssh/odin3`
- LAN address when configured: `192.168.50.47` (dynamic fallback only)
- NAS SSH alias: `nas`
- NAS ROM library: `/volume1/homes/kevin/Roms`

Test stable access first:

```sh
tailscale ping --timeout=5s odin3-armada
ssh -o BatchMode=yes -o ConnectTimeout=10 odin3-armada \
  'hostname; id; df -h /var; sudo -n true'
```

The `armada` account accepts the dedicated SSH key, SSH password authentication is disabled, and `sudo -n` is enabled for agentic maintenance. Tailscale SSH interception is disabled intentionally; use ordinary `ssh odin3-armada` over the tailnet to avoid browser reauthorization. Never expose, replace, or copy the private key onto the Odin. If the Tailscale address changes after the device is removed and re-added, use `tailscale status`, update `~/.ssh/config`, and update this skill.

Tailscale and SSH are enabled at boot. A harmless Tailscale health warning about unsupported connmark netlink operations was present when configured; do not treat that warning alone as lost connectivity.

## Storage And System

- Fedora base when configured: Fedora 44, kernel 7.2.3
- Armada is booted from internal storage as of 2026-10-01; verified with the SD removed.
- Internal Btrfs storage: `ARMADA_ROOT` (`/dev/sda20` on the verified boot), UUID `639555f3-cfdc-442e-a76d-b68acf95c0bb`; `/var` uses subvolume `var`, `/var/home` uses `home`.
- Internal Armada allocation is about 188 GiB, with about 70 GiB free after migration. Android userdata was reset and reduced to 8 GiB with the official installer.
- The original 256 GB SD installation remains intact as fallback/A-B source; its persistent storage is `/dev/mmcblk0p3`. Do not format or repurpose it before separate approval and preservation checks.
- Home directory: `/home/armada`
- Initial persistent capacity: about 237 GB, with about 222 GB free after setup
- Armada Store installs and configures supported emulators and Steam shortcuts.

Armada uses an image-based Fedora system. Prefer Armada's OTA updater, Armada Store, Flatpak, Homebrew, or Distrobox as appropriate. Do not use ordinary Fedora package mutation or rebase commands unless Armada's current documentation explicitly calls for them.

Do not assume emulator, ROM, BIOS, or save paths before the relevant emulator is installed. Inspect its Armada documentation, generated Steam shortcut, Flatpak permissions, and actual directories first. Record confirmed paths in this skill after onboarding.

## Controls

- Face buttons are Nintendo-labeled but report Xbox positions. Steam's "Use Nintendo Button Layout" is enabled globally for the built-in controller (`reverse_button_diamond_layout_v2 = 1` in `~/.local/share/Steam/steamapps/common/Steam Controller Configs/238311179/config/preferences_28de-12f0-e34570b.vdf`, set 2026-10-14). Edit only with Steam stopped. This also swaps emulator inputs; prefer it over per-game templates.

- Fan: `armada-powerd` drives it from `/usr/share/armada/power-profiles.conf`; `/etc/armada/power-profiles.conf` overrides it (set 2026-10-14): `min_pwm=0` with fan stop at or below 47°C, then a direct jump to PWM 51 on the Eco (relaxed) and Balanced (moderate) curves. Performance is stock. The fan has no tachometer (RPM always 0); check `pwm1` on the `pwmfan` hwmon. Remove the override and restart `armada-powerd` to revert.

## Game Onboarding

For Steam games, let Kevin handle Steam/storefront authentication and purchases. Remote work may inspect storage, compatibility settings, logs, and installed files, but never solicit or persist storefront credentials.

For emulated games:

1. Confirm the requested emulator is supported by Armada Store and install it through Armada Store unless current Armada documentation requires another method.
2. Resolve requested titles to exact user-owned ROM files on the NAS. Ask before choosing among regions, revisions, hacks, disc formats, or similarly named games.
3. Confirm no emulator using the destination is active before changing ROMs.
4. Inspect existing ROM, BIOS, save, and state paths. Never overwrite or rename saves to force a match without explicit approval.
5. Validate free space and all companion files. For cue/bin, m3u, and multi-disc games, transfer every referenced file.
6. Stream files from the NAS through the Mac rather than staging duplicates locally:

```sh
ssh nas "tar -C '/volume1/homes/kevin/Roms/<system>' -cf - -- '<exact-file>'" \
| ssh odin3-armada "tar -C '<confirmed-rom-directory>' -xf - && sync"
```

7. Compare SHA-256 hashes on the NAS and Odin before declaring success.
8. Refresh ES-DE or restart only the affected frontend after successful verification and only when no game is active.

Do not download copyrighted ROMs or BIOS files. BIOS files must come from user-controlled storage and match the emulator's expected filename and checksum.

### Confirmed emulator paths

- ROM root: `~/ROMs/<es-de-system>` (ES-DE default `ROMDirectory`); NES is `~/ROMs/nes`.
- RetroArch is the `org.libretro.RetroArch` Flatpak; config `~/.var/app/org.libretro.RetroArch/config/retroarch`, cores in its `cores/`. Cores missing from the Flatpak come from `https://buildbot.libretro.com/nightly/linux/aarch64/latest/`.
- RetroAchievements: logged in, hardcore on globally.
- PS1 (`~/ROMs/psx`) uses Beetle PSX HW, selected per game with `<altemulator>Beetle PSX HW</altemulator>` in `~/ES-DE/gamelists/psx/gamelist.xml`. Global core options are 4x internal res, PGXP, 24-bit colour, and bilinear filtering. BIOS: `~/BIOS/scph5501.bin`. For multi-disc games, add the `.m3u` entry and mark each disc (and each bin of a cue/bin game) `<hidden>true</hidden>`. Example: Metal Gear Solid (USA) (Rev 1), added 2026-11-03. On 2026-11-11, MGS crackled and stuttered in 3D scenes on Beetle PSX HW (4x/PGXP) even though Symphony of the Night was fine. Kevin chose the plain setup: the altemulator was removed so MGS runs on ES-DE's default "Beetle PSX" (software, 1x), which fixed the audio. Its memory card was copied, unchanged, to `saves/Beetle PSX/`; the original remains in `saves/Beetle PSX HW/`. Don't run hidden test launches while Kevin is playing: `timeout` on `flatpak run` leaves RetroArch running.
- SNES (`~/ROMs/snes`, added 2026-11-04) uses ES-DE's default Snes9x core with overrides in `config/Snes9x/`: Vulkan driver, `sharp-bilinear-simple` preset (Kevin prefers no CRT; it was A/B tested against raw nearest and against Guest HD), core 4:3 aspect, and run-ahead 1 frame (second instance). Mega Man X Rev A benchmarked at ~770 fps unthrottled with run-ahead. Only Rev A is RetroAchievements-supported; the original USA release is not.
- The Odin key only exists on the Mac, so NAS OpenCode sessions cannot reach the Odin. Run Odin transfers from the Mac.
- NES uses Mesen (added 2026-10-16) with overrides in `config/Mesen/`: Vulkan driver, `crt-guest-advanced-hd` slang preset (Kevin's pick; OLED tweak brightboost 1.6, brightboost1 1.2, bloom 0.15), FirebrandX Composite Direct palette, 8px top/bottom overscan crop, NTSC aspect, run-ahead 1 frame (second instance). The global driver is `gl`, which cannot load slang shaders, so slang presets need a per-core `video_driver = "vulkan"`.
- Validation without taking over the screen: RetroArch launched outside Steam stays behind Steam in gamescope, so `gamescopectl screenshot` shows Steam. Instead, launch with an `--appendconfig` that enables `network_cmd_enable`, `video_gpu_screenshot` and a temporary `screenshot_directory`, send `SCREENSHOT` over UDP 55355, then `pkill -x retroarch`. `--verbose` logs show the RCHEEVOS hash/game identification.
- SRAM autosave: RetroArch defaults `autosave_interval` to 0 on ARM Linux, so in-game saves only reached disk on a clean exit. RetroArch has crashed during exit (abort in libgamemode/libdbus) since at least Oct 2026 when Kevin closes ES-DE, and on 2026-11-28 that lost a whole Super Metroid session. Set to `"10"` on 2026-12-05 (backup `retroarch.cfg.before-autosave-20261205`), and verified the file is written mid-play. Keep it on; it's allowed in hardcore. Exit-crash root cause (reproduced 2026-12-05): Steam's Exit Game (`SteamClient.Apps.TerminateApp`) sends SIGINT to every tracked process at once, including the Flatpak `xdg-dbus-proxy`. RetroArch's quit runs `config_unload_override()` → `config_load_file()` → GameMode query over the now-dead proxy, and libdbus aborts before the SRAM write. Fix: `flatpak override --user --socket=session-bus org.libretro.RetroArch` (no proxy), verified to save on Steam exit. Revert with `flatpak override --user --nosocket=session-bus org.libretro.RetroArch`. Cores without a `.cfg` override (Beetle PSX/HW) still crash, but in `frontend_unix_deinit` after the SRAM write, so their saves survived. Only override cores (Mesen since 2026-10-16, Snes9x since 2026-11-04) lost saves. ES-DE still SIGBUSes on Steam exit (its squashfuse is interrupted), which is harmless. Steam's CEF debugger on 127.0.0.1:8080 can call TerminateApp for tests.
- **`config_save_on_exit = "true"` is set globally.** Any `--appendconfig` or `--set-shader` test values are written into the shared `retroarch.cfg` when RetroArch exits, which affects every system (this stretched PS1 games on 2026-10-16). Always add `config_save_on_exit = "false"` to test append configs, place them inside the Flatpak's readable tree (not `/tmp`), and diff `retroarch.cfg` afterwards. Never edit `retroarch.cfg` while RetroArch is running.
- HDR: the panel reports HDR support and gamescope has HDR enabled. Sony Megatron HDR was tested on 2026-10-16 and Kevin chose Guest Advanced HD, so the gamescope Vulkan layer was uninstalled again. To retest, install `org.freedesktop.Platform.VulkanLayer.gamescope//25.08` with `--user`; it activates only with `ENABLE_GAMESCOPE_WSI=1`, which Steam/ES-DE launches provide. Direct non-Steam launches hang at swapchain creation. Sony Megatron SDR presets lose green at 1080p; avoid them.
- HDR test path that works: start ES-DE with `steam steam://rungameid/12868146211294543872`, then launch from ES-DE so RetroArch inherits `ENABLE_GAMESCOPE_WSI=1`. ES-DE runs on X display `:1`. The handheld-agent adapter can bind ES-DE (`--game-display :1`, A = button 304) but not Flatpak RetroArch (sandbox PID 2), so use `gamescopectl screenshot` for in-game frames. Those PNGs and AVIFs mangle colour for subpixel-mask shaders such as Megatron. Use RetroArch's own GPU screenshot (network `SCREENSHOT`) and box-blur before downscaling for a fair comparison.

## Updates And Diagnostics

For agent capture, input exploration or performance telemetry, load
`handheld-game-testing`. Coordinate gameplay ownership first; prefer its
verified compositor interfaces over blind X11 input/capture or unbounded helper
probes. Read-only telemetry can run while the control owner plays.

Use Steam's **Settings > System > Software Updates** for Armada OTA updates. Before an update, verify power, network, and free space. Do not interrupt image deployment. Afterward, reboot and confirm the deployed version, Steam startup, controls, sound, network, and storage.

Useful checks:

```sh
ssh odin3-armada 'df -hT /var; systemctl --failed; tailscale status'
ssh odin3-armada 'systemctl is-active sshd tailscaled'
```

Keep changes minimal. Armada is prototype software; check `https://armadaos.dev/` for current device guidance and known issues before bootloader, internal-install, update-channel, kernel, Mesa, or firmware work.

## Boot And Recovery

- Enter ROCKNIX ABL: power off, hold VOL- and POWER, release POWER at the AYN logo, and continue holding VOL-.
- Device model must remain **AYN Odin 3**.
- SoC-specific scripts must always come from `rocknix_abl/SM8750`. Flashing another SoC's ABL can brick the device.
- Select Linux or Android in ABL as needed.
- Current Armada boot source is internal, verified 2026-10-01. The original SD remains a bootable fallback; use ABL to select SDCard when needed.
- Original ABL backups are on the Mac at `/Users/kevin/Documents/Odin3-ABL-backup-2026-09-21/`.
- Verified original ABL SHA-256 for both slots: `1e732436098279c82637460b1680e05e80072b2d93a56003935e928d4f9068fd`.

Do not install Armada to internal storage without explicit confirmation. A fresh install alongside Android factory-resets Android while resizing storage. Test Armada from microSD first and preserve the ABL backups.

## Safety

- Never delete ROMs during routine onboarding or rotation; archive them outside the active ROM tree when removal is requested.
- Never move, rename, overwrite, or delete saves or save states without explicit approval.
- Never run ABL scripts from anything except `SM8750` on this Odin 3.
- Never persist passwords or storefront credentials in this skill, scripts, shell history, or device configuration.
- Never assume a transfer succeeded; verify source and destination hashes.
- Stop and ask when game identity, revision, destination system, overwrite behavior, companion files, or internal-storage changes are ambiguous.
