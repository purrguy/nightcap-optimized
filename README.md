# Nightcap Optimized

A standalone, drop-in optimized build of [Nightcap](https://github.com/CoderDayton/nightcap) for Roblox on Linux. It is just Nightcap with performance/gameplay patches and a monochrome UI — **no executor, no injection, no third-party runtime**.

**Download:** https://purrguy.me/roblox/nightcap-optimized/download

## What's included

- **Friends at the top of Home** — Home feed order is `Friends recently played → Continue → Favourite games`
- **Working Show FPS toggle** — the top-left FPS readout can be hidden/shown live from Settings and persists
- **10-step Render Distance slider** — changes draw distance live and independently of Graphics Quality
- **Fast joins** — optimized join path with the leave/close crash fix preserved
- **Alt+Tab works while Nightcap is open** — verified in game with pointer capture active
- **Black-and-white redesign** — pure black background, neutral gray cards/text, white primary buttons with black text, and a clean white notification circle
- **Safe performance defaults** — direct Vulkan, no vsync throttle, BC7/BC4/BC5 texture compression, fast texture loading, throughput worker mode, `MOCKTAIL_ENGINE_PUMP_REST=sleep`, FFlags for fewer background CPU/texture costs
- **Standalone launcher** — persistent Roblox profile/settings on disk, large decompression caches ephemeral in `/tmp`, persistent bounded shader cache

## Requirements

- Linux x86_64 with Vulkan support (tested on Arch Linux + Wayland/KDE)
- A Roblox account (included app is the normal Nightcap/Roblox client)
- About 2 GB free disk when extracted; `unzip`, `bash`, `curl` optional

## Install

### One-line install

```bash
mkdir -p ~/.local/opt && curl -fsSL https://github.com/purrguy/nightcap-optimized/releases/latest/download/nightcap-optimized-linux-x86_64.zip -o /tmp/nightcap-optimized.zip && unzip -q -o /tmp/nightcap-optimized.zip -d ~/.local/opt && ~/.local/opt/nightcap-optimized/install.sh && rm /tmp/nightcap-optimized.zip
```

### Manual install

1. Download `nightcap-optimized-linux-x86_64.zip` from the download page or GitHub Releases.
2. Extract it somewhere permanent:
   ```bash
   unzip nightcap-optimized-linux-x86_64.zip
   cd nightcap-optimized
   ```
3. Run the installer (creates launcher symlink, desktop entry, icon, config, FFlags and seeds the optimized UI models):
   ```bash
   ./install.sh
   ```
4. Launch **Nightcap Optimized** from your app menu, or run:
   ```bash
   ~/.local/bin/nightcap-optimized
   ```

You can also skip `install.sh` and run `./nightcap-optimized` directly from the extracted folder.

## Usage

```bash
./nightcap-optimized                         # windowed Nightcap with pinned engine
./nightcap-optimized --play                  # skip launcher, start game window
./nightcap-optimized --settings              # open Nightcap settings
./nightcap-optimized --headless              # forward Nightcap headless mode
./nightcap-optimized roblox://placeId=...    # forward Roblox URI
./nightcap-optimized --fresh-profile         # new timestamped tmpfs profile (cold caches)
./nightcap-optimized --dry-run --headless    # print resolved command/env without launching
```

Useful options/env:

- `--mangohud` / `--no-mangohud` — force MangoHud wrapper on/off if installed
- `--no-gamemode` — disable GameMode wrapper
- `NIGHTCAP_OPT_PUMP_REST=sleep|tpause|spin` — engine pump rest mode
- `NIGHTCAP_OPT_VKBASALT=1` — wrap with vkBasalt if installed
- `NIGHTCAP_OPT_PROFILE=<name>` — use a separate saved profile
- `NIGHTCAP_OPT_ROOT=<dir>` — override profile base directory

## Profile & config

- Profile: `~/.local/share/nightcap-optimized/default/` (or `$XDG_DATA_HOME`)
- Config: `~/.config/nightcap-optimized/config.yaml`
- FFlags: `~/.config/nightcap-optimized/fflags.json`
- Shader cache: `~/.cache/nightcap-optimized/` (bounded to 256 MB by default)
- Ephemeral caches: `/tmp/nightcap-optimized-$UID/`

The launcher automatically copies the bundled optimized models into the active profile's `appData/OTAPatchBackups/` folder (Home layout, FPS/Render Distance patches and the black-and-white theme). Deleting the profile resets Roblox settings/login; the models are re-seeded on next launch.

The theme has matching dark and light palettes: select **Dark** in Roblox's appearance settings for the black look.

## Repository contents

- `nightcap-optimized` — optimized standalone launcher
- `install.sh` — optional desktop/shortcut installer
- `models/` — patched UI/in-experience models (Home layout, FPS/Render Distance, black-and-white theme)
- `assets/nightcap-optimized.svg` — app icon
- `LICENSE` — Apache-2.0 (from Nightcap)

GitHub Releases carry the full self-contained archive (`nightcap-optimized-linux-x86_64.zip`) with the pinned runtime, engine, launcher, models and installer.

## Credits & license

Nightcap is an independent community project by CoderDayton and contributors, based on komaruworld/mocktail — https://github.com/CoderDayton/nightcap (Apache-2.0). Roblox is a trademark of Roblox Corporation. This is an unofficial community optimization and is not affiliated with Roblox Corporation or the Nightcap project.
