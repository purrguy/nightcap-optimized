#!/usr/bin/env bash
# Nightcap Optimized installer: registers a launcher symlink, desktop entry and icon,
# and prepares the default profile (config, FFlags and bundled optimized models).
set -euo pipefail

SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)"
  SOURCE="$(readlink -- "$SOURCE")"
  [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
SCRIPT_DIR="$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)"
LAUNCHER="$SCRIPT_DIR/nightcap-optimized"

if [ ! -f "$LAUNCHER" ]; then
  echo "install.sh: launcher not found next to installer: $LAUNCHER" >&2
  exit 1
fi
if [ ! -x "$SCRIPT_DIR/nightcap/AppDir/AppRun" ] || [ ! -f "$SCRIPT_DIR/engines/2.748.1527/prepared/libroblox.so" ]; then
  echo "install.sh: runtime files are missing. Extract the full release zip first." >&2
  exit 1
fi
chmod +x "$LAUNCHER"

BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
ICON_DIR="${HOME}/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR"

# Launcher symlink (the script resolves its own symlink to find the bundle).
ln -sfn -- "$LAUNCHER" "$BIN_DIR/nightcap-optimized"

# Icon
cp -f -- "$SCRIPT_DIR/assets/nightcap-optimized.svg" "$ICON_DIR/nightcap-optimized.svg"

# Desktop entry (absolute path to this extracted folder).
EXEC_LINE="$LAUNCHER"
case "$EXEC_LINE" in
  *" "*) EXEC_LINE="\"$EXEC_LINE\"" ;;
esac
DESKTOP="$APP_DIR/nightcap-optimized.desktop"
cat >"$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Nightcap Optimized
GenericName=Roblox Player
Comment=Standalone optimized Nightcap client for Roblox on Linux
Exec=env MOCKTAIL_ENGINE_PUMP_REST=sleep $EXEC_LINE %u
Path=$SCRIPT_DIR
Icon=nightcap-optimized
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
Nightcap Optimized installed.

  Launch:   $BIN_DIR/nightcap-optimized
  App menu: Nightcap Optimized
  Profile:  \${XDG_DATA_HOME:-\$HOME/.local/share}/nightcap-optimized/default

If $BIN_DIR is not in your PATH, run the full path above or add it to PATH.
EOF
