# Purrblox

A standalone, drop-in optimized build of [Nightcap](https://github.com/CoderDayton/nightcap) for Roblox on Linux, rebranded as **Purrblox** (formerly Nightcap Optimized). It is just Nightcap with performance/gameplay patches and a monochrome UI — **no executor, no injection, no third-party runtime**.

**Download:** https://purrguy.me/roblox/purrblox/download

## What's included

- **Friends at the top of Home** — Home feed order is `Friends recently played → Continue → Favourite games`
- **Working Show FPS toggle** — the top-left FPS readout can be hidden/shown live from Settings and persists
- **10-step Render Distance slider** — changes draw distance live and independently of Graphics Quality
- **Fast joins** — optimized join path with the leave/close crash fix preserved
- **Alt+Tab works while Purrblox is open** — verified in game with pointer capture active
- **Black-and-white redesign** — pure black background, neutral gray cards/text, white primary buttons with black text on dark (black buttons with white text on light), and a clean white notification circle
- **Default dark theme** — a fresh install opens in the dark theme; switch to Roblox's light theme to get the matching black-button light palette
- **Safe performance defaults** — direct Vulkan, no vsync throttle, BC7/BC4/BC5 texture compression, fast texture loading, throughput worker mode, `MOCKTAIL_ENGINE_PUMP_REST=sleep`, FFlags for fewer background CPU/texture costs
- **Standalone launcher** — persistent Roblox profile/settings on disk, large decompression caches ephemeral in `/tmp`, persistent bounded shader cache
- **Roblox sign-in / verification fix** — the window stays responsive during sign-in identity lookup, and the required browser identity cookie is sent when starting signed out so Roblox verification challenges complete
- **Automatic updates** — checks the latest GitHub release at launch (every 6 hours max), verifies `SHA256SUMS`, atomically replaces the bundle and relaunches; `--update` updates immediately, `--no-update` skips, and refreshes installed icons/desktop entry after updating
- **Purrblox icon and `purrblox` / `nightcap` commands** — transparent-background app icon, app-menu entry, and installed `purrblox` plus `nightcap` commands

## Requirements

- Linux x86_64 with Vulkan support (tested on Arch Linux + Wayland/KDE)
- A Roblox account (included app is the normal Nightcap/Roblox client)
- About 2 GB free disk when extracted; `unzip`, `bash`, `curl` optional

## Install

### One-line install

```bash
mkdir -p ~/.local/opt && curl -fsSL https://github.com/purrguy/purrblox/releases/latest/download/purrblox-linux-x86_64.zip -o /tmp/purrblox.zip && unzip -q -o /tmp/purrblox.zip -d ~/.local/opt && ~/.local/opt/purrblox/install.sh && rm /tmp/purrblox.zip
```

### Manual install

1. Download `purrblox-linux-x86_64.zip` from the download page or GitHub Releases.
2. Extract it somewhere permanent:
   ```bash
   unzip purrblox-linux-x86_64.zip
   cd purrblox
   ```
3. Run the installer (creates the `purrblox` + `nightcap` commands, Purrblox app-menu entry/icon, config, FFlags and seeds the optimized UI models):
   ```bash
   ./install.sh
   ```
4. Launch **Purrblox** from your app menu, or run:
   ```bash
   purrblox
   # `nightcap` also launches Purrblox
   ```

You can also skip `install.sh` and run `./purrblox` directly from the extracted folder.

## Usage

```bash
purrblox                              # windowed Purrblox with pinned engine
purrblox --play                       # skip launcher, start game window
purrblox --settings                   # open Purrblox settings
purrblox --headless                   # forward headless mode
purrblox roblox://placeId=...         # forward Roblox URI
purrblox --fresh-profile              # new timestamped tmpfs profile (cold caches)
purrblox --dry-run --headless         # print resolved command/env without launching
purrblox --update                     # check for and install an update now
purrblox --no-update                  # skip the update check for this launch
```

Useful options/env:

- `--mangohud` / `--no-mangohud` — force MangoHud wrapper on/off if installed
- `--no-gamemode` — disable GameMode wrapper
- `PURRBLOX_PUMP_REST=sleep|tpause|spin` — engine pump rest mode
- `PURRBLOX_VKBASALT=1` — wrap with vkBasalt if installed
- `PURRBLOX_PROFILE=<name>` — use a separate saved profile
- `PURRBLOX_ROOT=<dir>` — override profile base directory
- Legacy `NIGHTCAP_OPT_*` variable names are accepted as aliases.

## Profile & config

- Profile: `~/.local/share/purrblox/default/` (or `$XDG_DATA_HOME`)
- Config: `~/.config/purrblox/config.yaml`
- FFlags: `~/.config/purrblox/fflags.json`
- Shader cache: `~/.cache/purrblox/` (bounded to 256 MB by default)
- Ephemeral caches: `/tmp/purrblox-$UID/`

Existing profiles/config from the old `nightcap-optimized` paths are moved to the new `purrblox` paths automatically on first run.

The launcher automatically copies the bundled optimized models into the active profile's `appData/OTAPatchBackups/` folder (Home layout, FPS/Render Distance patches and the black-and-white theme). It also seeds `appData/LocalStorage/appStorage.json` before first launch so Roblox records the bundled OTA patches immediately and avoids its first-launch self-restart crash. Deleting the profile resets Roblox settings/login; the models are re-seeded on next launch.

The theme has matching dark and light palettes. A fresh install defaults to dark (Roblox's default); switching to Roblox's light theme gives black primary buttons with white text instead of invisible white buttons.

## Auto-update

The launcher checks `purrguy/purrblox`'s latest GitHub release at most once every 6 hours, compares the release version with the bundle's `VERSION`, downloads `purrblox-linux-x86_64.zip` and `SHA256SUMS`, verifies the SHA-256, extracts to a temporary directory, atomically swaps the bundle (with rollback on failure) and relaunches. If any check fails, the current version keeps running.

Installed copies also refresh their desktop entry and `purrblox` icons from the new bundle automatically, so icon and menu updates reach existing users without re-running `install.sh`. Set `PURRBLOX_SYNC_DESKTOP=0` to disable this.

## Repository contents

- `purrblox` — optimized standalone Purrblox launcher
- `VERSION` — bundle version checked by the auto-updater
- `install.sh` — installer for the `purrblox` and `nightcap` commands, desktop entry and icon
- `models/` — patched UI/in-experience models (Home layout, FPS/Render Distance, black-and-white theme)
- `assets/purrblox.svg`, `assets/purrblox.png` — transparent-background Purrblox app icon
- `LICENSE` — Apache-2.0 (from Nightcap)

GitHub Releases carry the full self-contained archive (`purrblox-linux-x86_64.zip`) with the pinned runtime, engine, launcher, models and installer.

## Credits & license

Purrblox is a rebranded optimized distribution built on Nightcap. Nightcap is an independent community project by CoderDayton and contributors, based on komaruworld/mocktail — https://github.com/CoderDayton/nightcap (Apache-2.0). Roblox is a trademark of Roblox Corporation. This is an unofficial community optimization and is not affiliated with Roblox Corporation or the Nightcap project.
