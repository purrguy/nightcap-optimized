#!/usr/bin/env bash
# Purrblox installer: registers the `purrblox` and `nightcap` launcher commands,
# the Purrblox desktop entry and icon, and prepares the default profile
# (config, FFlags and bundled optimized models).
set -euo pipefail

SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)"
  SOURCE="$(readlink -- "$SOURCE")"
  [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
SCRIPT_DIR="$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)"
LAUNCHER="$SCRIPT_DIR/purrblox"

if [ ! -f "$LAUNCHER" ]; then
  echo "install.sh: launcher not found next to installer: $LAUNCHER" >&2
  exit 1
fi
if [ ! -x "$SCRIPT_DIR/runtime/AppDir/AppRun" ] || [ ! -f "$SCRIPT_DIR/engines/2.748.1527/prepared/libroblox.so" ]; then
  echo "install.sh: runtime files are missing. Extract the full release zip first." >&2
  exit 1
fi
chmod +x "$LAUNCHER"

BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
ICON_SCALABLE_DIR="${HOME}/.local/share/icons/hicolor/scalable/apps"
ICON_512_DIR="${HOME}/.local/share/icons/hicolor/512x512/apps"
mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_SCALABLE_DIR" "$ICON_512_DIR"

# Install the Purrblox command and keep the `nightcap` command as an alias.
ln -sfn -- "$LAUNCHER" "$BIN_DIR/purrblox"
ln -sfn -- "$LAUNCHER" "$BIN_DIR/nightcap"
# Clean up the old project-name command from previous installs.
if [ -L "$BIN_DIR/nightcap-optimized" ]; then
  rm -f -- "$BIN_DIR/nightcap-optimized"
fi

# Clean Purrblox icons (transparent background, no raster metadata).
if [ -f "$SCRIPT_DIR/assets/purrblox.svg" ]; then
  cp -f -- "$SCRIPT_DIR/assets/purrblox.svg" "$ICON_SCALABLE_DIR/purrblox.svg"
fi
if [ -f "$SCRIPT_DIR/assets/purrblox.png" ]; then
  cp -f -- "$SCRIPT_DIR/assets/purrblox.png" "$ICON_512_DIR/purrblox.png"
fi

# Remove old Nightcap Optimized desktop entry/icons so only Purrblox shows up.
rm -f -- \
  "$APP_DIR/nightcap-optimized.desktop" \
  "$ICON_SCALABLE_DIR/nightcap-optimized.svg" \
  "$ICON_512_DIR/nightcap-optimized.png"

# Desktop entry (absolute path to this extracted folder).
EXEC_LINE="$LAUNCHER"
case "$EXEC_LINE" in
  *" "*) EXEC_LINE="\"$EXEC_LINE\"" ;;
esac
DESKTOP="$APP_DIR/purrblox.desktop"
cat >"$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Purrblox
GenericName=Roblox Player
Comment=Standalone optimized Purrblox client for Roblox on Linux
Exec=env MOCKTAIL_ENGINE_PUMP_REST=sleep $EXEC_LINE %u
Path=$SCRIPT_DIR
Icon=purrblox
Terminal=false
StartupNotify=true
StartupWMClass=io.github.CoderDayton.nightcap
Categories=Game;
MimeType=x-scheme-handler/roblox;x-scheme-handler/roblox-player;
Actions=play;settings;

[Desktop Action play]
Name=Play
Exec=env MOCKTAIL_ENGINE_PUMP_REST=sleep $EXEC_LINE --play

[Desktop Action settings]
Name=Settings
Exec=env MOCKTAIL_ENGINE_PUMP_REST=sleep $EXEC_LINE --settings
EOF
chmod 644 "$DESKTOP"

# Create the profile, default config/FFlags and seed the bundled UI/theme models.
"$LAUNCHER" --dry-run --headless >/dev/null

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "${HOME}/.local/share/icons/hicolor" >/dev/null 2>&1 || true
fi

cat <<EOF
Purrblox installed.

  Launch:   $BIN_DIR/purrblox   (also: $BIN_DIR/nightcap)
  App menu: Purrblox
  Profile:  \${XDG_DATA_HOME:-\$HOME/.local/share}/purrblox/default
  Config:   \${XDG_CONFIG_HOME:-\$HOME/.config}/purrblox/config.yaml

Existing profiles/config from the old name are migrated automatically on first run.
If $BIN_DIR is not in your PATH, run the full path above or add it to PATH.
EOF
