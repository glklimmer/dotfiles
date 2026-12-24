# shellcheck shell=bash
##
# warppcs profile of ~/scripts/bootstrap, sourced by it once the dotfiles are
# checked out. Uses the main script's helpers (step, install_flatpaks).
#
# Steam is the system package rather than the flatpak: builds with the `steam`
# feature talk to the running client through ~/.steam, which the flatpak keeps
# inside its sandbox.

# xvfb, x11-utils (xwininfo) and mesa-vulkan-drivers (lavapipe) run the game
# off-screen for scripts/screenshot.sh.
WARPPCS_APT_PACKAGES=(steam-installer clang libasound2-dev libudev-dev libwayland-dev libxkbcommon-dev
  xvfb x11-utils mesa-vulkan-drivers docker.io docker-buildx docker-compose-v2)

WARPPCS_FLATPAKS=(com.discordapp.Discord)

WARPPCS_DIR="$HOME/development/warppcs"

ASEPRITE_STEAM_APP=431730

##
# Writes the Aseprite app-menu entry so it starts the binary directly through
# ~/scripts/warppcs/aseprite. Steam's own shortcut for the same file name goes
# through the client, which then has to be running and logged in, and its icon
# stops at 64px. The icons come from the install itself in every size it ships,
# and StartupWMClass matches the window's WM_CLASS so the dock groups the
# running window under this entry.
warppcs_aseprite_launcher() {
  local icons="$HOME/.steam/steam/steamapps/common/Aseprite/data/icons"
  local hicolor="$HOME/.local/share/icons/hicolor"
  local png size
  for png in "$icons"/ase[0-9]*.png; do
    size="${png##*/ase}"
    size="${size%.png}"
    install -D -m 644 "$png" "$hicolor/${size}x${size}/apps/aseprite.png"
  done
  install -D -m 644 "$icons/hd/asehd.png" "$hicolor/512x512/apps/aseprite.png"
  gtk-update-icon-cache -q -t "$hicolor" 2>/dev/null || true

  mkdir -p "$HOME/.local/share/applications"
  cat >"$HOME/.local/share/applications/Aseprite.desktop" <<EOF
[Desktop Entry]
Name=Aseprite
Comment=Animated sprite editor and pixel art tool
Exec=$HOME/scripts/warppcs/aseprite
Icon=aseprite
StartupWMClass=Aseprite
Terminal=false
Type=Application
Categories=Graphics;
EOF
}

##
# Opens Steam's install dialog for Aseprite (bought on Steam, launched by
# ~/scripts/warppcs/aseprite) unless it is installed already, in which case it
# writes the launcher. Steam drops an install URL it receives while logged out,
# so before the first login this only asks for one and a re-run opens the
# dialog.
warppcs_aseprite() {
  local steam_dir="$HOME/.steam/steam"
  if [ -f "$steam_dir/steamapps/appmanifest_$ASEPRITE_STEAM_APP.acf" ]; then
    warppcs_aseprite_launcher
    return
  fi
  if ! grep -q '"AccountName"' "$steam_dir/config/loginusers.vdf" 2>/dev/null; then
    NEXT_STEPS+=("log in to Steam (run steam), then re-run bootstrap to install Aseprite")
    return
  fi
  nohup steam "steam://install/$ASEPRITE_STEAM_APP" >/dev/null 2>&1 &
  NEXT_STEPS+=("confirm the Aseprite install in Steam, then re-run bootstrap to set up its launcher")
}

ANDROID_SDK_DIR="$HOME/Android/Sdk"
ANDROID_CMDLINE_TOOLS=17093898
ANDROID_PACKAGES=(platform-tools platforms/android-36 build-tools/36.0.0 ndk/30.0.16248370
  emulator system-images/android-36/google_apis/x86_64)

##
# Installs what the Android build of the game needs: the SDK command-line
# tools, the packages in ANDROID_PACKAGES (API 36 matches the games-activity
# 4.4.0 that Bevy's android-activity expects), a "warppc" emulator, the Rust
# Android targets and cargo-ndk. The JDK comes from mise (java in
# ~/.config/mise/config.toml).
warppcs_android() {
  local tools="$ANDROID_SDK_DIR/cmdline-tools/latest/bin" tmp
  if [ ! -x "$tools/android" ]; then
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/tools.zip" \
      "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS}_latest.zip"
    unzip -q "$tmp/tools.zip" -d "$tmp"
    mkdir -p "$ANDROID_SDK_DIR/cmdline-tools"
    mv "$tmp/cmdline-tools" "$ANDROID_SDK_DIR/cmdline-tools/latest"
    rm -rf "$tmp"
  fi
  export JAVA_HOME
  JAVA_HOME="$("$HOME/.local/bin/mise" where java)"
  "$tools/android" sdk --sdk="$ANDROID_SDK_DIR" install "${ANDROID_PACKAGES[@]}"
  "$tools/avdmanager" list avd -c | grep -qx warppc ||
    echo no | "$tools/avdmanager" create avd -n warppc -d pixel_7 \
      -k "system-images;android-36;google_apis;x86_64"
  rustup target add aarch64-linux-android x86_64-linux-android
  has cargo-ndk || RUSTC_WRAPPER= cargo install cargo-ndk --locked
}

##
# Links ~/scripts/warppcs/CLAUDE.local.md into the checkout, where Claude Code
# reads it as personal project instructions, also from the worktrees below it,
# and keeps it out of git through the checkout's own exclude file.
warppcs_claude_local() {
  local exclude="$WARPPCS_DIR/.git/info/exclude"
  ln -sfn "$HOME/scripts/warppcs/CLAUDE.local.md" "$WARPPCS_DIR/CLAUDE.local.md"
  grep -qxF /CLAUDE.local.md "$exclude" 2>/dev/null || echo /CLAUDE.local.md >>"$exclude"
}

setup_warppcs() {
  step "warppcs"
  if ! dpkg --print-foreign-architectures | grep -qx i386; then
    sudo dpkg --add-architecture i386
    sudo apt-get update
  fi
  sudo apt-get install -y "${WARPPCS_APT_PACKAGES[@]}"
  id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"
  install_flatpaks "${WARPPCS_FLATPAKS[@]}"
  mkdir -p "$(dirname "$WARPPCS_DIR")"
  [ -d "$WARPPCS_DIR" ] || git clone git@github.com:glklimmer/warppcs.git "$WARPPCS_DIR"
  warppcs_claude_local
  warppcs_aseprite
  warppcs_android
}
