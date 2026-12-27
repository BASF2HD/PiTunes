# Changelog

## [1.4.6] - 2026-12-27

- Rank exact and prefix library matches first and restore the original Cover Flow on search dismissal.
- Add quick play and save controls to radio search and show stream and current broadcast details in the caption.
- Retain saved station logos and make floating song actions opaque.
- Add Navidrome integration (Subsonic API connect/disconnect/sync, source mode switching between All/Local/Navidrome, cover art proxy, raw audio stream proxy, and favourites/playlists/radio sync).
- Add real-time 10-band graphic Equalizer across both browser playback (Web Audio API peaking filters with unity bypass) and Linux MPD/ALSA appliances (`libasound2-plugin-equal` + `caps Eq10X2` dual MPD output), with 7 built-in presets, custom preset save/delete, and quick inline On/Off toggle inside the Settings menu.
- Add read-only Cloud & NAS direct streaming (`Settings → Sources`) for Google Drive (`drive.readonly`), OneDrive (`Files.Read offline_access`), and NAS (SMB) powered by `rclone` + `fuse3` with interactive folder browsing.
- Redesign Settings into a compact direct 1-click menu (`Font`, `Library`, `Navidrome`, `Sources`, `Audio`, `Equalizer`, `Network`, `System`) opening clean focused modals, and default playback volume to 100%.
- Port PC/appliance hardware improvements: HDA/ALC272 card-ID audio detection and mixer port controls, Wi-Fi PCI/rfkill/b43 diagnostics, hardened PC input stack (`evdev` + touchpad), Broadcom BCM4312 offline boot import fix, CPU frequency boost tuning, internal-disk installer, and available-RAM reporting fix.

## [1.4.5] - 2026-12-03

- Ported validated Apple iTunes 10.7 Cover Flow engine (`coverflow-engine.js` + `renderer.js`): exact dual-rate exponential animation (`0.4^(15·dt)` rotation, `0.7^(15·dt)` / `0.4^(15·dt)` spatial glide, 8-sample EMA `dtSmooth`), normalized `±60°` side-cover perspective (`97%` outer front height, `~66.8%` inner height, `~60%` visible side-1 width, `~13.9%` fan-out step, seamless `0 px` reflection), stack-safe outside-in painter order, bright side stacks with gentle extreme-outer-edge fade, and zero-draw idle when settled.
- Added Dynamic (`Auto`) Album Info Font mode with automatic screen-size defaults (desktop `50/31/31 px`, tablet, mobile portrait, mobile landscape) and manual `-`/`+` override with one-click `Auto` reset.
- Fixed mobile fullscreen album info cutoff, song drawer duration/heart spacing, landscape fast touch-swipe velocity momentum, and updated the Albums menu icon to `square-library`.

## [1.4.4] - 2026-11-15

- Show the track artist on its own line under the song title, followed by album and year. Keep album artist and track artist separate.

## [1.4.3] - 2026-10-11

### Added

- Numeric totals beside menu headers, separated by a vertical line, for
  Albums, Songs, Artists, Composers, Playlists and the More filters.
- Playlist totals include saved and smart playlists. Artist totals follow
  the selected Artists or Composers panel.

### Changed

- Remove secondary descriptions from dropdown choices so all menus use compact rows.
- Song totals reflect the full library or favourite selection and stay the
  same when songs are grouped by album. Grouped full-library totals use the
  track API's total instead of counting album covers.
- Prepare fresh 32-bit and 64-bit images from the tested release commit.
  Physical Pi boot, audio output and OTA rollback checks remain pending.

## [1.4.2] - 2026-10-06

### Added

- Repeat Off / All / Song and Shuffle controls for native MPD outputs and
  optional browser playback, using official Lucide icons.
- Persist browser playback modes and synchronize native modes with MPD.

### Fixed

- Keep the complete album or playlist queue when starting from a middle song,
  without delaying the first song or restarting playback.
- Preserve background queue completion when pausing or skipping a song.
- Restore playback options on save failure and prevent stale status requests
  from undoing a newly selected mode.

### Changed

- Rebuild both 32-bit and 64-bit images from the tagged source, with playback
  mode tests and installed-file checks in the release workflow.
- Preserve transport button styling, audio formats, and MPD output settings.
- Publish v1.4.2 as Latest at the maintainer's request, with physical Pi boot,
  audio, and OTA rollback checks clearly documented as pending.
- Publish future normal image releases without drafts after automated checks
  and all image/checksum uploads finish.

## [1.4.1] - 2026-09-29

### Fixed

- Keep albums with the same name separate by album artist and release year.
- Update song and album favourite controls immediately, prevent duplicate
  in-flight changes, and restore their state if saving fails.
- Create album playlists with one persistent write instead of a request for
  each song, while preserving track order and removing duplicate entries.

### Changed

- Prepare fresh 32-bit and 64-bit Raspberry Pi images from the tagged source.
  Release builds remain drafts until physical Pi boot and audio checks pass.
- Leave MPD output configuration and native local audio playback unchanged.

## Unreleased

- Added capability-gated signed A/B system-update runtime using Raspberry Pi
  `tryboot`, boot health validation, and automatic rollback.
- Added a separate staging A/B image builder with a stable control partition,
  two boot/root slots, and shared persistent data.
- Added signed system-bundle tooling and unified App/System/Image release
  routing while keeping existing two-partition devices on App OTA.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed

- Stable OTA now follows versioned GitHub Releases instead of updating directly from `main`.
- Separated installed appliance scripts from build and local-development commands under `tools/`.
- Removed obsolete Plymouth theme, historical restore notes, AI handoff material, and generated local backups.
- Replaced gray favicon assets with a black-and-white PiTunes icon.
- Renamed project from **EchoFlow** to **PiTunes** (paths, services, hostname `pitunes`, mDNS `pitunes.local`, image assets `pitunes-*.img.xz`).
- README and docs now document **both** Raspberry Pi OS Lite images: 32-bit (`armhf`) and 64-bit (`arm64`).

### Added

- Internet radio: Radio Browser search, favourites, saved stations, and MPD stream playback (`docs/RADIO.md`).
- Radio search action menu (favourite, save, more info, remove) and radio logo on cover art with named placeholder when no favicon is available.
- Userdata persistence for favourites, playlists, and radio stations (`backend/library/userdata.py`).
- Mock server helper `tools/start-mock.ps1` for local Windows testing on port 8095.
- Maintainer, update/rollback, and security policies.
- Read-only release validation command (`tools/validate-release.sh`).

- Automated flashable Raspberry Pi image builder (`tools/build-flashable-image.sh`) — Raspberry Pi OS Lite + PiTunes.
- Chroot install path for image builds (`tools/chroot-install.sh`, `PITUNES_IMAGE_BUILD=1`).
- Golden image cleanup script (`scripts/golden-image-cleanup.sh`).
- Optional HDMI kiosk setup (`scripts/setup-kiosk.sh`, build flag `--kiosk`).
- GitHub Actions workflow `build-image.yml` for manual image builds.
- Pinned base OS URLs in `image/build.env`.

## [0.1.0] - 2026-06-03

### Added

- Initial PiTunes release: MPD playback, Python API, nginx UI, USB music mount, flashable image workflow.
