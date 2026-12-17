#!/usr/bin/env bash
# Lucid installer — Fedora Linux + Hyprland
#
# Fedora adaptation of the Arch installer by Sn3akyy1
# Original: https://github.com/Sn3akyy1/lucid
# Credit: Sn3akyy1 for the original Lucid desktop shell

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="unknown"
if [[ -f "$SRC/VERSION" ]]; then
    VERSION="$(tr -d '[:space:]' < "$SRC/VERSION")"
fi
SHELL_DIR="$HOME/.config/quickshell"
LUCID_DIR="$HOME/.config/lucid"
MATUGEN_DIR="$HOME/.config/matugen"
WALL_SCRIPT_DIR="$HOME/.config/hypr/scripts/wallpaper"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP=""
BEFORE="${XDG_STATE_HOME:-$HOME/.local/state}/lucid/before-install"

WITH_THEMING=1
WITH_LOOK=1
WITH_HYPR=1
WITH_APPS=1
WITH_WALLPAPERS=1
WITH_PLUGINS=1
WITH_SDDM=1
SDDM_CURRENT=0
HYPR_FORCE=0
HYPR_LUA_INSTALLED=0
ASSUME_YES=0
SKIP_DEPS=0
WITH_GUI=""

COPR_REPOS=(
    "solopasha/hyprland"
    "atim/starship"
    "atim/cava"
    "atim/cliphist"
    "atim/hyprpicker"
    "atim/hypridle"
    "atim/hyprsunset"
    "atim/awww"
    "atim/grim"
    "atim/wf-recorder"
    "atim/wl-clipboard"
    "atim/wtype"
    "atim/slurp"
)

FLATPAK_DOCK_APPS=(
    "app.zen_browser.zen"
    "com.vscodium.codium"
    "dev.vencord.Vesktop"
    "com.spotify.Client"
    "com.protonvpn.www"
    "com.valvesoftware.Steam"
)

RPMFUSION_FREE="https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
RPMFUSION_NONFREE="https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

b=$'\e[1m'; dim=$'\e[2m'; red=$'\e[31m'; grn=$'\e[32m'; ylw=$'\e[33m'; r=$'\e[0m'
say()  { printf '%s\n' "$*"; }
step() { printf '\n%s==>%s %s%s\n' "$grn" "$r" "$b" "$*$r"; }
warn() { printf '%s warning:%s %s\n' "$ylw" "$r" "$*" >&2; }
die()  { printf '%s error:%s %s\n' "$red" "$r" "$*" >&2; exit 1; }

usage() {
    cat <<EOF
${b}Lucid $VERSION installer (Fedora Edition)${r}

  ./install-fedora.sh [options]

  --no-theming       skip the palette layer; leave ~/.config/lucid
                     and ~/.config/matugen untouched
  --no-look          don't touch kitty.conf, starship.toml, fastfetch or VSCode
                     settings
  --no-hypr          keep your Hyprland config; Lucid's binds, window
                     rules and blur are not installed
  --no-apps          don't install the apps pinned to the dock by
                     default (Zen, VSCodium, Spotify, Steam, ...)
  --no-wallpapers    don't copy the bundled wallpapers to
                     ~/Pictures/wallpapers
  --with-hypr        reinstall Lucid's Hyprland config even when one
                     is already in place
  --no-plugins       don't build the tilting-cursor Hyprland plugin
                     (hypr-dynamic-cursors)
  --no-sddm          don't install the login screen theme
  --login-screen     make Lucid's theme the one the login screen shows
                     (Current=lucid in /etc/sddm.conf, backed up first),
                     and offer to make SDDM the login screen when it is not
  --skip-deps        don't install packages, only check for them
  -y, --yes          don't prompt, accept every default
  --gui              do all of this from a window (requires Wayland session)
  --terminal         stay in the terminal
  -h, --help         this message

Note: This is a Fedora adaptation. Original by Sn3akyy1 (https://github.com/Sn3akyy1/lucid)
EOF
    exit 0
}

GUI_ARGS=()
for a in "$@"; do
    [[ $a == --gui || $a == --terminal ]] || GUI_ARGS+=("$a")
done
if [[ -z "$WITH_GUI" ]]; then
    WITH_GUI=0
    if [[ $# -eq 0 && -t 0 && -t 1 && -n "${WAYLAND_DISPLAY:-}" && -z "${LUCID_UPDATER:-}" ]]; then
        WITH_GUI=1
    fi
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-theming) WITH_THEMING=0 ;;
        --no-look)    WITH_LOOK=0 ;;
        --no-hypr)    WITH_HYPR=0 ;;
        --no-apps)    WITH_APPS=0 ;;
        --no-wallpapers) WITH_WALLPAPERS=0 ;;
        --with-hypr)  WITH_HYPR=1; HYPR_FORCE=1 ;;
        --no-plugins) WITH_PLUGINS=0 ;;
        --skip-deps)  SKIP_DEPS=1 ;;
        -y|--yes)     ASSUME_YES=1 ;;
        --no-sddm)    WITH_SDDM=0 ;;
        --login-screen) SDDM_CURRENT=1 ;;
        --gui)        WITH_GUI=1 ;;
        --terminal)   WITH_GUI=0 ;;
        -h|--help)    usage ;;
        *) die "unknown option: $1 (try --help)" ;;
    esac
    shift
done

ask() {
    [[ $ASSUME_YES -eq 1 ]] && return 0
    local reply
    read -rp "$1 [Y/n] " reply
    [[ -z "$reply" || "$reply" =~ ^[Yy] ]]
}

remember() {
    mkdir -p "${BEFORE%/*}"
    grep -qs "^$1=" "$BEFORE" || printf '%s=%s\n' "$1" "$2" >> "$BEFORE"
}

if [[ $WITH_GUI -eq 1 ]]; then
    if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
        warn "no Wayland session here, so the install carries on in the terminal"
    else
        [[ -f /etc/fedora-release ]] || die "this installer is Fedora-only. see the README for a manual install."
        [[ $EUID -ne 0 ]] || die "don't run this as root — it installs into your home directory"
        GUI_PKGS=(quickshell qt6-qt5compat qt6-qtdeclarative qt6-qtmultimedia qt6-qtimageformats python3)
        missing=()
        for p in "${GUI_PKGS[@]}"; do
            rpm -q "$p" &>/dev/null || missing+=("$p")
        done
        if [[ ${#missing[@]} -gt 0 ]]; then
            step "Installing what the installer window needs"
            say "  ${missing[*]}"
            sudo dnf install -y "${missing[@]}" || die "could not install ${missing[*]}"
        fi
        say "  opening the installer window (./install-fedora.sh --terminal stays here)"
        LUCID_INSTALL_ARGS="${GUI_ARGS[*]}" exec qs -p "$SRC/installer.qml"
    fi
fi

step "Checking the system"

[[ -f /etc/fedora-release ]] || die "this installer is Fedora-only. see the README for a manual install."
command -v dnf &>/dev/null || die "dnf not found"
[[ $EUID -ne 0 ]] || die "don't run this as root — it installs into your home directory"
[[ -f "$SRC/shell.qml" ]] || die "run this from inside the Lucid repo (no shell.qml next to install.sh)"

say "  fedora linux    ${grn}ok${r}"
say "  install target  $SHELL_DIR"
say "  theming layer   $([[ $WITH_THEMING -eq 1 ]] && echo yes || echo 'no (--no-theming)')"
say "  hyprland config $([[ $WITH_HYPR   -eq 1 ]] && echo yes || echo 'no (--no-hypr)')"
say "  dock apps       $([[ $WITH_APPS   -eq 1 ]] && echo yes || echo 'no (--no-apps)')"
say "  wallpapers      $([[ $WITH_WALLPAPERS -eq 1 ]] && echo yes || echo 'no (--no-wallpapers)')"

PKG_REQUIRED=(
    hyprland
    quickshell
    qt6-qt5compat
    qt6-qtdeclarative
    qt6-qtmultimedia
    qt6-qtwebengine
)

PKG_FEATURES=(
    matugen jq ImageMagick
    git
    NetworkManager qrencode bluez bluez-tools bluez-obex
    kdeconnect sshfs python3-gobject
    pulseaudio-libs wireplumber brightnessctl upower hypridle hyprsunset
    grim wf-recorder ffmpeg wl-clipboard wtype cliphist
    tesseract tesseract-langpack-en hyprpicker
    python3-pillow python3-numpy python3-fonttools
    cava songrec curl libnotify awww fastfetch
    python3-pywal google-noto-emoji-fonts
    python3-dateutil
    xdg-utils zenity polkit
    accountsservice
    gsettings-desktop-schemas qt6ct xdg-desktop-portal-gtk librsvg2 python3-cairo
    xdg-desktop-portal-hyprland
    xdg-terminal-exec
    inotify-tools
    pipewire sound-theme-freedesktop
    smartmontools udisks2
    ffmpegthumbnailer gvfs
    gvfs-smb gvfs-nfs gvfs-dnssd gvfs-wsdd
    qt6-qtimageformats kf6-kimageformats libjpeg-turbo exiv2
)

PKG_HYPR=(
    kitty playerctl gnome-calculator
    starship fish jetbrains-mono-fonts adw-gtk3-theme papirus-icon-theme
)

PKG_SPICETIFY=(spicetify-cli)

missing=()
DEPS_OK=1

step "Resolving dependencies"

if ! dnf repolist | grep -q rpmfusion; then
    warn "RPM Fusion repositories not detected. Some packages (ffmpeg, Steam, etc.) need them."
    if ask "  Enable RPM Fusion free and nonfree repositories?"; then
        sudo dnf install -y "$RPMFUSION_FREE" "$RPMFUSION_NONFREE" || warn "could not enable RPM Fusion"
    fi
fi

step "Enabling COPR repositories for Hyprland ecosystem"
for repo in "${COPR_REPOS[@]}"; do
    if ! dnf copr list | grep -q "$repo"; then
        say "  enabling copr: $repo"
        sudo dnf copr enable -y "$repo" || warn "could not enable $repo"
    else
        say "  ${dim}copr $repo already enabled${r}"
    fi
done

sudo dnf makecache --refresh &>/dev/null || true

WANTED=("${PKG_REQUIRED[@]}" "${PKG_FEATURES[@]}")
[[ $WITH_HYPR -eq 1 || $WITH_LOOK -eq 1 ]] && WANTED+=("${PKG_HYPR[@]}")
[[ $WITH_LOOK -eq 1 ]] && WANTED+=("${PKG_SPICETIFY[@]}")

for p in "${WANTED[@]}"; do
    rpm -q "$p" &>/dev/null || missing+=("$p")
done

if [[ ${#missing[@]} -eq 0 ]]; then
    say "  everything is already installed (rpm packages)"
elif [[ $SKIP_DEPS -eq 1 ]]; then
    DEPS_OK=0
    say "  ${ylw}missing (--skip-deps, not installing):${r}"
    printf '    %s\n' "${missing[@]}"
else
    if ask "  install missing rpm packages now?"; then
        if sudo dnf install -y "${missing[@]}"; then
            say "  rpm packages installed"
        else
            DEPS_OK=0
            warn "some rpm packages failed to install — continuing anyway"
        fi
    else
        DEPS_OK=0
        warn "skipping rpm packages. features backed by missing packages will not work."
    fi
fi

if [[ $WITH_APPS -eq 1 ]]; then
    step "Setting up Flatpak applications for the dock"
    
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo &>/dev/null || true
    
    flatpak_missing=()
    for app in "${FLATPAK_DOCK_APPS[@]}"; do
        if ! flatpak list --app | grep -q "$app"; then
            flatpak_missing+=("$app")
        fi
    done
    
    if [[ ${#flatpak_missing[@]} -gt 0 ]]; then
        say "  missing Flatpak apps: ${flatpak_missing[*]}"
        if [[ $SKIP_DEPS -eq 0 ]] && ask "  install these Flatpak apps now? (several GB)"; then
            for app in "${flatpak_missing[@]}"; do
                say "  installing $app..."
                flatpak install -y flathub "$app" || warn "could not install $app"
            done
        else
            warn "skipping Flatpak apps. the dock will show blank tiles for missing apps."
        fi
    else
        say "  all Flatpak dock apps already installed"
    fi
    
    if ! command -v spicetify &>/dev/null && ! rpm -q spicetify-cli &>/dev/null; then
        if flatpak list --app | grep -q "com.github.PeachCubes.Spice"; then
            say "  ${dim}spicetify available via Flatpak${r}"
        else
            say "  spicetify not found. Install via: flatpak install flathub com.github.PeachCubes.Spice"
        fi
    fi
fi

step "Installing the shell"

[[ -z "${XDG_CURRENT_DESKTOP:-}" ]] || remember desktop "${XDG_CURRENT_DESKTOP##*:}"

if [[ "$SRC" == "$SHELL_DIR" ]]; then
    say "  already at $SHELL_DIR, installing in place"
else
    if [[ -e "$SHELL_DIR" ]]; then
        BACKUP="$SHELL_DIR.backup-$STAMP"
        say "  existing config found, moving it to ${dim}$BACKUP${r}"
        mv "$SHELL_DIR" "$BACKUP"
    fi
    mkdir -p "$SHELL_DIR"
    tar -C "$SRC" -cf - \
        --exclude='.git' --exclude='.github' --exclude='.claude' \
        --exclude='support' --exclude='defaults' --exclude='__pycache__' \
        --exclude='wallpapers' --exclude='*.orig' --exclude='*.rej' \
        --exclude='install.sh' --exclude='uninstall.sh' --exclude='installer.qml' \
        --exclude='README.md' --exclude='LICENSE' --exclude='.gitignore' \
        --exclude='./lucidprefs/prefs.json' \
        --exclude='./lucidbar/blur.json' \
        --exclude='./lucidbar/chrono.json' \
        --exclude='./lucidbar/alarms.json' \
        --exclude='./lucidbar/clock_reminders.json' \
        --exclude='./lucidbar/mpris_shazam.json' \
        --exclude='./luciddocks/pinned.json' \
        --exclude='./luciddocks/usage.json' \
        --exclude='./luciddocks/wallpaper.json' \
        --exclude='./lucidmoji/config.json' \
        --exclude='./lucidmoji/state.json' \
        --exclude='./lucidkeys/state.json' \
        --exclude='./lucidwidgets/widgets.json' \
        --exclude='./luciddesktop/icons.json' \
        . | tar -C "$SHELL_DIR" -xf -
    say "  shell files -> $SHELL_DIR"
fi

if [[ -z "${LUCID_UPDATER:-}" ]] && SHA="$(git -C "$SRC" rev-parse HEAD 2>/dev/null)"; then
    mkdir -p "$HOME/.cache/quickshell/lucid-update"
    printf '{"channel": "git", "ref": "%s", "sha": "%s", "version": "%s", "at": %s000}\n' \
        "$SHA" "$SHA" "$VERSION" "$(date +%s)" > "$HOME/.cache/quickshell/lucid-update/installed.json"
fi

if [[ -x "$SHELL_DIR/lucidlumen/lumen" ]]; then
    "$SHELL_DIR/lucidlumen/lumen" --quit-if-idle || true
    "$SHELL_DIR/lucidlumen/lumen" --default && say "  lumen -> app launcher, opens folders"
    "$SHELL_DIR/lucidlumen/lumen" --portal && say "  lumen -> every app's file dialog"
fi

if [[ -x "$SHELL_DIR/lucidlens/lens" ]]; then
    "$SHELL_DIR/lucidlens/lens" --quit-if-idle || true
    "$SHELL_DIR/lucidlens/lens" --default && say "  lens -> app launcher, opens pictures"
fi

if [[ -x "$SHELL_DIR/lucidclock/clock" ]]; then
    "$SHELL_DIR/lucidclock/clock" --quit-if-idle || true
    "$SHELL_DIR/lucidclock/clock" --install && say "  clock -> app launcher"
fi

if [[ -x "$SHELL_DIR/lucidprint/print" ]]; then
    "$SHELL_DIR/lucidprint/print" --quit-if-idle || true
    "$SHELL_DIR/lucidprint/print" --install && say "  print -> app launcher"
fi

if [[ -f "$SHELL_DIR/lucidprefs/settings.svg" ]]; then
    APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    mkdir -p "$APPS_DIR"
    cat > "$APPS_DIR/org.quickshell.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Lucid Settings
Comment=Change how Lucid looks and works
Exec=qs ipc call settings open
Icon=$SHELL_DIR/lucidprefs/settings.svg
Terminal=false
Categories=Settings;DesktopSettings;
Keywords=settings;preferences;options;configure;
EOF
    say "  lucid settings -> app launcher, its own icon"
fi

if [[ -f "$SRC/assets/fonts/GoogleSansFlex.ttf" ]]; then
    FONT_DIR="$HOME/.local/share/fonts/lucid"
    mkdir -p "$FONT_DIR"
    install -m644 "$SRC/assets/fonts/GoogleSansFlex.ttf" "$FONT_DIR/GoogleSansFlex.ttf"
    install -m644 "$SRC/assets/fonts/OFL-GoogleSansFlex.txt" "$FONT_DIR/OFL-GoogleSansFlex.txt"
    fc-cache -f "$FONT_DIR" &>/dev/null || true
    say "  google sans flex -> $FONT_DIR"
fi

if [[ -f "$SRC/support/lucid/launch-shell.sh" ]]; then
    mkdir -p "$LUCID_DIR"
    install -m755 "$SRC/support/lucid/launch-shell.sh" "$LUCID_DIR/launch-shell.sh"
    say "  shell launcher -> $LUCID_DIR/launch-shell.sh"
else
    warn "support/lucid/launch-shell.sh missing, autostart will run quickshell directly"
fi

seed() {
    local src="$SRC/defaults/$1" dest="$SHELL_DIR/$2"
    mkdir -p "$(dirname "$dest")"
    if [[ -s "$dest" ]]; then
        say "  ${dim}keeping existing $2${r}"
    elif [[ -n "$BACKUP" && -s "$BACKUP/$2" ]]; then
        cp "$BACKUP/$2" "$dest"
        say "  carried over $2"
    else
        cp "$src" "$dest"
        say "  seeded $2"
    fi
}

detect_pinned() {
    local dirs=(
        /usr/share/applications
        "$HOME/.local/share/applications"
        /var/lib/flatpak/exports/share/applications
        "$HOME/.local/share/flatpak/exports/share/applications"
    )
    local slots=(
        "zen zen-browser app.zen_browser.zen firefox librewolf chromium brave-browser google-chrome-stable"
        "vscodium codium code code-oss com.visualstudio.code zed dev.zed.Zed"
        "spotify com.spotify.Client spotify-launcher"
        "vesktop dev.vencord.Vesktop discord com.discordapp.Discord webcord"
        "lucid.lumen org.gnome.Nautilus nautilus org.kde.dolphin dolphin thunar nemo pcmanfm-qt pcmanfm"
        "steam com.valvesoftware.Steam"
        "proton.vpn.app.gtk protonvpn-app"
        "kitty alacritty foot org.wezfurlong.wezterm Alacritty com.mitchellh.ghostty"
    )
    local out="" found=0
    for slot in "${slots[@]}"; do
        for cand in $slot; do
            local f=""
            for d in "${dirs[@]}"; do
                [[ -f "$d/$cand.desktop" ]] && { f="$d/$cand.desktop"; break; }
            done
            [[ -n "$f" ]] || continue

            local name icon exec wm
            name=$(sed -n 's/^Name=//p'           "$f" | head -n1)
            icon=$(sed -n 's/^Icon=//p'           "$f" | head -n1)
            exec=$(sed -n 's/^Exec=//p' "$f" | head -n1 \
                | sed -E 's/%[fFuUdDnNickvm]//g; s/ +-[^ ]*=( |$)/\1/g; s/  +/ /g; s/ +$//')
            wm=$(  sed -n 's/^StartupWMClass=//p' "$f" | head -n1)
            [[ -n "$name" && -n "$exec" ]] || continue
            if [[ "$cand" == *.*.* ]]; then
                wm="$cand"
            else
                [[ -n "$wm" ]] || wm="$cand"
            fi
            [[ -n "$icon" ]] || icon="$cand"
            esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
            [[ $found -eq 1 ]] && out+=","
            out+=$(printf '\n        {\n            "appId": "%s",\n            "appKey": "%s",\n            "command": "%s",\n            "iconName": "%s",\n            "name": "%s"\n        }' \
                "$(esc "$wm")" "$(esc "$cand")" "$(esc "$exec")" "$(esc "$icon")" "$(esc "$name")")
            found=1
            break
        done
    done
    [[ $found -eq 1 ]] || return 1
    printf '{\n    "pinnedApps": [%s\n    ]\n}\n' "$out"
}

seed_pinned() {
    local dest="$SHELL_DIR/luciddocks/pinned.json"
    mkdir -p "$(dirname "$dest")"
    if [[ -s "$dest" ]]; then
        say "  ${dim}keeping existing luciddocks/pinned.json${r}"
    elif [[ -n "$BACKUP" && -s "$BACKUP/luciddocks/pinned.json" ]]; then
        cp "$BACKUP/luciddocks/pinned.json" "$dest"
        say "  carried over luciddocks/pinned.json"
    elif detect_pinned > "$dest.tmp" 2>/dev/null && [[ -s "$dest.tmp" ]]; then
        mv "$dest.tmp" "$dest"
        say "  pinned $(grep -c '"appId"' "$dest") installed apps to the dock"
    else
        rm -f "$dest.tmp"
        cp "$SRC/defaults/pinned.json" "$dest"
        say "  seeded luciddocks/pinned.json (defaults)"
    fi
}

seed prefs.json            lucidprefs/prefs.json
seed blur.json             lucidbar/blur.json
seed clock_reminders.json  lucidbar/clock_reminders.json
seed mpris_shazam.json     lucidbar/mpris_shazam.json
seed_pinned
migrate_files_pin() {
    local pins="$SHELL_DIR/luciddocks/pinned.json"
    local entry="${XDG_DATA_HOME:-$HOME/.local/share}/applications/lucid.lumen.desktop"
    [[ -s "$pins" && -f "$entry" ]] || return 0
    grep -qi 'nautilus' "$pins" || return 0
    python3 - "$pins" "$entry" <<'PY' || return 0
import json, re, sys
pins, entry = sys.argv[1:3]
d = json.load(open(pins, encoding="utf-8"))
apps = d.get("pinnedApps", [])
def is_nautilus(p):
    ids = (p.get("appId", "") + " " + p.get("appKey", "")).lower()
    return "nautilus" in ids or re.match(r"\s*nautilus\b", p.get("command", "")) is not None
if any(p.get("appId") == "lucid.lumen" for p in apps):
    sys.exit(1)
at = next((i for i, p in enumerate(apps) if is_nautilus(p)), -1)
if at < 0:
    sys.exit(1)
keys = {}
for line in open(entry, encoding="utf-8"):
    if line.startswith("[") and keys:
        break
    k, _, v = line.rstrip("\n").partition("=")
    keys.setdefault(k, v)
cmd = re.sub(r"\s*%[fFuUdDnNickvm]", "", keys.get("Exec", "")).strip()
apps[at] = {"appId": "lucid.lumen", "appKey": "lucid.lumen", "command": cmd,
            "iconName": keys.get("Icon", "lucid.lumen"), "name": keys.get("Name", "Lumen")}
json.dump(d, open(pins, "w", encoding="utf-8"), indent=4)
PY
    say "  the dock's files pin is lumen now (it was nautilus)"
}
migrate_files_pin
seed usage.json            luciddocks/usage.json
seed wallpaper.json        luciddocks/wallpaper.json
seed moji-config.json      lucidmoji/config.json
seed moji-state.json       lucidmoji/state.json
seed keys-state.json       lucidkeys/state.json
seed widgets.json          lucidwidgets/widgets.json
for state in luciddesktop/icons.json lucidbar/chrono.json lucidbar/alarms.json; do
    if [[ ! -s "$SHELL_DIR/$state" && -n "$BACKUP" && -s "$BACKUP/$state" ]]; then
        mkdir -p "$(dirname "$SHELL_DIR/$state")"
        cp "$BACKUP/$state" "$SHELL_DIR/$state"
        say "  carried over $state"
    fi
done

CAVA_CFG="$HOME/.config/cava/quickshell.conf"
mkdir -p "$(dirname "$CAVA_CFG")"
if [[ ! -f "$CAVA_CFG" ]]; then
    cp "$SRC/support/cava/quickshell.conf" "$CAVA_CFG"
    say "  cava visualiser config -> ~/.config/cava/quickshell.conf"
elif cmp -s "$SRC/support/cava/quickshell.conf" "$CAVA_CFG"; then
    say "  ${dim}keeping cava/quickshell.conf${r}"
else
    cp "$CAVA_CFG" "$CAVA_CFG.backup-$STAMP"
    cp "$SRC/support/cava/quickshell.conf" "$CAVA_CFG"
    say "  cava/quickshell.conf refreshed (yours -> quickshell.conf.backup-$STAMP)"
fi

QT6CT_CFG="$HOME/.config/qt6ct/qt6ct.conf"
if ! command -v qt6ct &>/dev/null; then
    say "  ${dim}qt6ct is not installed - the Environment page will skip Qt${r}"
elif [[ -f "$QT6CT_CFG" ]]; then
    say "  ${dim}keeping qt6ct/qt6ct.conf${r}"
else
    mkdir -p "$(dirname "$QT6CT_CFG")"
    printf '[Appearance]\nstyle=Fusion\nstandard_dialogs=xdgdesktopportal\n' > "$QT6CT_CFG"
    say "  qt6ct.conf -> ~/.config/qt6ct/qt6ct.conf"
fi

step "Checking who serves notifications"

NOTIFY_RIVALS=()
for f in /usr/share/dbus-1/services/*.service "$HOME/.local/share/dbus-1/services/"*.service; do
    [[ -f "$f" ]] || continue
    grep -q '^Name=org.freedesktop.Notifications' "$f" || continue
    grep -qi 'quickshell' "$f" && continue
    NOTIFY_RIVALS+=("$f")
done

if [[ ${#NOTIFY_RIVALS[@]} -eq 0 ]]; then
    say "  ${dim}nothing else claims the name — Lucid's notifications win${r}"
else
    for f in "${NOTIFY_RIVALS[@]}"; do
        unit=$(sed -n 's/^SystemdService=//p' "$f" | head -n1)
        exe=$(sed -n 's/^Exec=//p' "$f" | head -n1 | awk '{print $1}')
        say "  ${ylw}$(basename "$exe")${r} also claims org.freedesktop.Notifications"
        say "  ${dim}($f)${r}"
    done
    say "  D-Bus starts it on the first notification, and it then keeps the"
    say "  name for the session — Lucid's own notifications never show."

    if ask "  Stop it taking over?"; then
        for f in "${NOTIFY_RIVALS[@]}"; do
            unit=$(sed -n 's/^SystemdService=//p' "$f" | head -n1)
            exe=$(sed -n 's/^Exec=//p' "$f" | head -n1 | awk '{print $1}')
            base=$(basename "$exe")
            if [[ -n "$unit" ]] && command -v systemctl &>/dev/null; then
                systemctl --user mask "$unit" &>/dev/null \
                    && say "  masked $unit (undo: systemctl --user unmask $unit)" \
                    || warn "  could not mask $unit — uninstall $base instead"
            else
                warn "  $base has no systemd unit to mask — uninstall it to be rid of it"
            fi
            if pgrep -x "$base" &>/dev/null; then
                pkill -x "$base" &>/dev/null || true
                say "  stopped the running $base"
            fi
        done
        say "  ${dim}restart Lucid (or log back in) so it claims the name${r}"
    else
        warn "  left alone — expect its notifications instead of Lucid's"
    fi
fi

HYPR_DIR="$HOME/.config/hypr"
HYPR_LUA_INSTALLED=0

add_hypr_module() {
    local name=$1 from=$2
    mkdir -p "$HYPR_DIR/modules"
    cp "$from" "$HYPR_DIR/modules/$name.lua"
    if grep -qF "require(\"modules.$name\")" "$HYPR_DIR/hyprland.lua"; then
        say "  ${dim}hyprland.lua already requires modules.$name${r}"
    else
        [[ -f "$HYPR_DIR/hyprland.lua.backup-$STAMP" ]] \
            || cp "$HYPR_DIR/hyprland.lua" "$HYPR_DIR/hyprland.lua.backup-$STAMP"
        printf '\nrequire("modules.%s")\n' "$name" >> "$HYPR_DIR/hyprland.lua"
        say "  hyprland.lua now requires modules.$name"
    fi
}

HYPR_SHIPPED="$HYPR_DIR/modules/.lucid-shipped"

CURSOR_PLUGIN="$HYPR_DIR/scripts/cursor-plugin.sh"
setup_cursor_plugin() {
    local so="${XDG_DATA_HOME:-$HOME/.local/share}/lucid/plugins/dynamic-cursors.so"
    local in_hypr=0
    [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && in_hypr=1

    if [[ -f "$so" ]]; then
        if [[ $in_hypr -eq 1 ]]; then
            if "$CURSOR_PLUGIN" ensure; then
                say "  cursor plugin up to date and loaded"
            else
                warn "  the cursor plugin did not load — see: $CURSOR_PLUGIN status"
            fi
        else
            say "  ${dim}cursor plugin already built; it is loaded on login${r}"
        fi
        return 0
    fi

    say "  modules/plugins.lua is set up for a cursor that tilts as it moves and"
    say "  grows when you tap Ctrl to find it (hypr-dynamic-cursors). it is compiled"
    say "  here, for your Hyprland."
    ask "  Build it now (about a minute, no password needed)?" || {
        say "  ${dim}skipped — later: $CURSOR_PLUGIN build && $CURSOR_PLUGIN load${r}"
        return 0
    }

    local need=() p
    { command -v make && command -v g++ && command -v pkg-config; } &>/dev/null || need+=(gcc-c++ make pkgconf-pkg-config)
    command -v git &>/dev/null || need+=(git)
    if (( ${#need[@]} )); then
        if [[ $SKIP_DEPS -eq 1 ]]; then
            warn "  the cursor plugin needs ${need[*]} (--skip-deps, not installing)"
            return 0
        fi
        sudo dnf install -y "${need[@]}" || {
            warn "  could not install ${need[*]} — the cursor plugin is left out"
            return 0
        }
    fi

    "$CURSOR_PLUGIN" build || {
        warn "  the cursor plugin did not build — everything else is unaffected"
        return 0
    }
    if [[ $in_hypr -eq 0 ]]; then
        say "  cursor plugin built; modules/autostart.lua loads it on login"
    elif "$CURSOR_PLUGIN" load; then
        say "  cursor plugin loaded; modules/autostart.lua loads it on every login"
    else
        warn "  the cursor plugin built but did not load — see: $CURSOR_PLUGIN status"
    fi

    if [[ -f "/var/cache/hyprpm/$USER/dynamic-cursors/state.toml" ]]; then
        say "  ${dim}hyprpm has a copy of this plugin too; it is no longer needed (hyprpm remove dynamic-cursors)${r}"
    fi
}

if [[ $WITH_HYPR -eq 1 ]]; then
    step "Setting up Hyprland"

    HAS_HYPR_CFG=0
    [[ -f "$HYPR_DIR/hyprland.lua" || -f "$HYPR_DIR/hyprland.conf" ]] && HAS_HYPR_CFG=1

    HYPR_IS_LUCID=0
    if [[ -f "$HYPR_DIR/modules/binds.lua" ]] && grep -q 'qs ipc call' "$HYPR_DIR/modules/binds.lua" 2>/dev/null; then
        HYPR_IS_LUCID=1
    fi

    DO_HYPR=1
    if [[ $HYPR_IS_LUCID -eq 1 ]]; then
        say "  ${dim}already Lucid's — refreshing it${r}"
    elif [[ $HAS_HYPR_CFG -eq 1 && $HYPR_FORCE -eq 0 ]]; then
        say "  you already have a Hyprland config. Lucid's brings the binds,"
        say "  window rules, blur and animations, and yours is backed up first."
        if ! ask "  Replace it with Lucid's?"; then
            DO_HYPR=0
            say "  ${dim}left alone — re-run with --with-hypr to change your mind${r}"
        fi
    fi

    if [[ $DO_HYPR -eq 1 ]] && command -v hyprctl &>/dev/null; then
        HYPR_VER=$(hyprctl version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)
        if [[ -n "$HYPR_VER" ]]; then
            IFS=. read -r hv_major hv_minor _ <<< "$HYPR_VER"
            if (( hv_major == 0 && hv_minor < 55 )); then
                warn "  Hyprland $HYPR_VER predates the lua config (0.55+) — it will ignore hyprland.lua"
                if ! ask "  Install it anyway?"; then
                    DO_HYPR=0
                    say "  ${dim}left alone — update Hyprland, then re-run with --with-hypr${r}"
                fi
            fi
        fi
    fi

    if [[ $DO_HYPR -eq 0 && -f "$HYPR_DIR/hyprland.lua" ]]; then
        add_hypr_module lumen "$SRC/support/hypr/modules/lumen.lua"
    fi

    if [[ $DO_HYPR -eq 1 ]]; then
        if [[ $HAS_HYPR_CFG -eq 1 ]]; then
            cp -r "$HYPR_DIR" "$HYPR_DIR.backup-$STAMP"
            say "  your hypr config -> $HYPR_DIR.backup-$STAMP"
        fi
        if [[ $HYPR_IS_LUCID -eq 0 ]]; then
            if [[ $HAS_HYPR_CFG -eq 1 ]]; then remember hypr "$HYPR_DIR.backup-$STAMP"; else remember hypr none; fi
        fi
        mkdir -p "$HYPR_DIR/modules" "$HYPR_DIR/scripts"
        hypr_new=(); hypr_changed=(); hypr_edited=(); hypr_same=0
        if [[ $HYPR_IS_LUCID -eq 1 ]]; then
            for f in "$SRC/support/hypr/modules/"*.lua; do
                m=$(basename "$f")
                if [[ ! -f "$HYPR_DIR/modules/$m" ]]; then
                    hypr_new+=("$m")
                elif cmp -s "$f" "$HYPR_DIR/modules/$m"; then
                    hypr_same=$((hypr_same + 1))
                elif [[ -f "$HYPR_SHIPPED" ]] \
                     && ! grep -qxF "$(sha256sum < "$HYPR_DIR/modules/$m" | cut -d' ' -f1)  $m" "$HYPR_SHIPPED"; then
                    hypr_edited+=("$m")
                else
                    hypr_changed+=("$m")
                fi
            done
        fi
        cp "$SRC/support/hypr/hyprland.lua" "$HYPR_DIR/hyprland.lua"
        cp "$SRC/support/hypr/modules/"*.lua "$HYPR_DIR/modules/"
        (cd "$SRC/support/hypr/modules" && sha256sum -- *.lua) > "$HYPR_SHIPPED"
        install -m755 "$SRC/support/hypr/scripts/reload.sh" "$HYPR_DIR/scripts/reload.sh"
        install -m755 "$SRC/support/hypr/scripts/cursor-plugin.sh" "$HYPR_DIR/scripts/cursor-plugin.sh"
        
        KB_LAYOUT=""; KB_VARIANT=""
        kb_gnome=$(gsettings get org.gnome.desktop.input-sources sources 2>/dev/null | grep -o "'xkb', '[^']*'" | cut -d"'" -f4 || true)
        if [[ -n "$kb_gnome" ]]; then
            while read -r e; do
                KB_LAYOUT+=",${e%%+*}"
                if [[ $e == *+* ]]; then KB_VARIANT+=",${e#*+}"; else KB_VARIANT+=","; fi
            done <<< "$kb_gnome"
            KB_LAYOUT=${KB_LAYOUT#,}; KB_VARIANT=${KB_VARIANT#,}
        elif grep -qs '^LayoutList=.' "$HOME/.config/kxkbrc"; then
            KB_LAYOUT=$(sed -n 's/^LayoutList=//p' "$HOME/.config/kxkbrc" | head -1)
            KB_VARIANT=$(sed -n 's/^VariantList=//p' "$HOME/.config/kxkbrc" | head -1)
        else
            KB_LAYOUT=$(localectl status 2>/dev/null | sed -n 's/^ *X11 Layout: //p' || true)
            KB_VARIANT=$(localectl status 2>/dev/null | sed -n 's/^ *X11 Variant: //p' || true)
        fi
        if [[ $KB_LAYOUT =~ ^[A-Za-z0-9_,-]+$ && $KB_VARIANT =~ ^[A-Za-z0-9_,-]*$ && "$KB_LAYOUT/$KB_VARIANT" != "us/" ]]; then
            sed -i -E "s/^([[:space:]]*kb_layout  = )\"[^\"]*\"/\1\"$KB_LAYOUT\"/; s/^([[:space:]]*kb_variant = )\"[^\"]*\"/\1\"$KB_VARIANT\"/" "$HYPR_DIR/modules/input.lua"
            say "  keyboard        $KB_LAYOUT, as on this system"
        fi
        if [[ -f "$HYPR_DIR/hyprland.conf" ]]; then
            mv "$HYPR_DIR/hyprland.conf" "$HYPR_DIR/hyprland.conf.replaced-$STAMP"
            say "  hyprland.conf -> hyprland.conf.replaced-$STAMP (lua config wins now)"
            sourced=()
            while IFS= read -r f; do
                [[ -n "$f" ]] && sourced+=("$f")
            done < <(sed -nE 's/^[[:space:]]*source[[:space:]]*=[[:space:]]*//p' \
                        "$HYPR_DIR/hyprland.conf.replaced-$STAMP" \
                     | sed -E 's/[[:space:]]*#.*$//; s/[[:space:]]+$//' || true)
            if (( ${#sourced[@]} )); then
                warn "  it sourced ${#sourced[@]} file(s) that hyprland.lua will not read:"
                for f in "${sourced[@]}"; do
                    say "    $f"
                done
                say "  ${dim}a lua config cannot source .conf files. whatever wrote those needs a lua module instead${r}"
            fi
        fi
        HYPR_LUA_INSTALLED=1
        if [[ $HYPR_IS_LUCID -eq 1 ]]; then
            say "  checked all $(ls "$SRC/support/hypr/modules/"*.lua | wc -l) modules: $hypr_same already current"
            (( ${#hypr_new[@]} )) && say "  new:     ${hypr_new[*]}"
            (( ${#hypr_changed[@]} )) && say "  updated: ${hypr_changed[*]}"
            if (( ${#hypr_edited[@]} )); then
                warn "  you had edited ${hypr_edited[*]} — now Lucid's again"
                say "  ${dim}your versions are in $HYPR_DIR.backup-$STAMP/modules${r}"
            fi
        else
            say "  hyprland.lua + $(ls "$SRC/support/hypr/modules/"*.lua | wc -l) modules -> $HYPR_DIR"
        fi
        say "  ${dim}binds, window rules, blur, animations and autostart come with it${r}"
        if [[ $HYPR_IS_LUCID -eq 1 && -f "$HYPR_DIR.backup-$STAMP/hyprland.lua" ]]; then
            carried=()
            while IFS= read -r line; do
                grep -qxF -- "$line" "$HYPR_DIR/hyprland.lua" && continue
                printf '%s\n' "${carried[@]:-}" | grep -qxF -- "$line" && continue
                carried+=("$line")
            done < <(grep -E '^[[:space:]]*(pcall[[:space:]]*\([[:space:]]*)?(require|dofile)[[:space:]]*[(,]' \
                        "$HYPR_DIR.backup-$STAMP/hyprland.lua" || true)
            if (( ${#carried[@]} )); then
                {
                    printf '\n-- kept by the Lucid installer: these were added to hyprland.lua after it was installed\n'
                    printf '%s\n' "${carried[@]}"
                } >> "$HYPR_DIR/hyprland.lua"
                say "  kept ${#carried[@]} require line(s) added to hyprland.lua since the last install"
            fi
        fi

        mkdir -p "$LUCID_DIR"
        if [[ -s "$LUCID_DIR/keybinds.json" ]]; then
            say "  ${dim}keeping existing $LUCID_DIR/keybinds.json${r}"
            if grep -qE '"cmd"[[:space:]]*:[[:space:]]*"nautilus( --new-window)?"' "$LUCID_DIR/keybinds.json"; then
                if python3 - "$LUCID_DIR/keybinds.json" <<'PY'
import json, re, sys
path = sys.argv[1]
lumen = "$HOME/.config/quickshell/lucidlumen/lumen"
lines = open(path, encoding="utf-8").read().split("\n")
cmd = re.compile(r'("cmd"\s*:\s*)"nautilus( --new-window)?"')
hits = [i for i, l in enumerate(lines) if re.search(r'"id"\s*:\s*"files"', l) and cmd.search(l)]
if len(hits) != 1:
    sys.exit(1)
lines[hits[0]] = cmd.sub(lambda m: m.group(1) + json.dumps(lumen), lines[hits[0]], count=1)
text = "\n".join(lines)
data = json.loads(text)
binds = data.get("binds", []) if isinstance(data, dict) else data
if not any(isinstance(b, dict) and b.get("id") == "files" and b.get("cmd") == lumen for b in binds):
    sys.exit(1)
open(path, "w", encoding="utf-8").write(text)
PY
                then
                    say "  SUPER+E opens lumen now (it opened nautilus)"
                else
                    say "  ${dim}SUPER+E still opens nautilus; Settings > Keybinds can point it at lumen${r}"
                fi
            fi
            if python3 - "$LUCID_DIR/keybinds.json" "$SRC/support/hypr/keybinds.json" <<'PY'
import json, re, sys
path, shipped = sys.argv[1:3]
old = json.dumps('hl.dsp.window.float({ action = "toggle" })')
new = next(b["lua"] for b in json.load(open(shipped, encoding="utf-8"))["binds"] if b.get("id") == "float")
lines = open(path, encoding="utf-8").read().split("\n")
hits = [i for i, l in enumerate(lines) if re.search(r'"id"\s*:\s*"float"', l) and old in l]
if len(hits) != 1:
    sys.exit(1)
lines[hits[0]] = lines[hits[0]].replace(old, json.dumps(new), 1)
text = "\n".join(lines)
json.loads(text)
open(path, "w", encoding="utf-8").write(text)
PY
            then
                say "  floating a window now sets it to 1366x768, centred"
            fi
            if python3 - "$LUCID_DIR/keybinds.json" "$SRC/support/hypr/keybinds.json" <<'PY'
import json, re, sys
path, shipped = sys.argv[1:3]
old = {
    "xf86-next": "playerctl next",
    "xf86-pause": "playerctl play-pause",
    "xf86-play": "playerctl play-pause",
    "xf86-prev": "playerctl previous",
}
new = {b["id"]: b["cmd"] for b in json.load(open(shipped, encoding="utf-8"))["binds"] if b.get("id") in old}
text = open(path, encoding="utf-8").read()
data = json.loads(text)
binds = data.get("binds", []) if isinstance(data, dict) else data
changed = [bind_id for bind_id, old_cmd in old.items()
           if any(isinstance(b, dict) and b.get("id") == bind_id and b.get("cmd") == old_cmd for b in binds)]
if not changed:
    sys.exit(1)
for bind_id in changed:
    pattern = re.compile(r'("id"\s*:\s*' + re.escape(json.dumps(bind_id))
                         + r'(?:(?!"id"\s*:).)*?"cmd"\s*:\s*)'
                         + re.escape(json.dumps(old[bind_id])), re.S)
    text, count = pattern.subn(lambda m: m.group(1) + json.dumps(new[bind_id]), text, count=1)
    if count != 1:
        sys.exit(1)
data = json.loads(text)
binds = data.get("binds", []) if isinstance(data, dict) else data
for bind_id in changed:
    if not any(isinstance(b, dict) and b.get("id") == bind_id and b.get("cmd") == new[bind_id] for b in binds):
        sys.exit(1)
open(path, "w", encoding="utf-8").write(text)
PY
            then
                say "  media keys follow Lucid's active player now"
            fi
            if python3 - "$LUCID_DIR/keybinds.json" "$SRC/support/hypr/keybinds.json" <<'PY'
import json, re, sys
path, shipped = sys.argv[1:3]
text = open(path, encoding="utf-8").read()
data = json.loads(text)
binds = data.get("binds", []) if isinstance(data, dict) else data
old_keys = "SUPER + SHIFT + S"
old_cmd = "qs ipc call snap toggle"
target = next(b for b in json.load(open(shipped, encoding="utf-8"))["binds"] if b.get("id") == "snap-region")
old = next((b for b in binds if isinstance(b, dict) and b.get("id") == "snap-region"
            and b.get("keys") == old_keys and b.get("cmd") == old_cmd), None)
if old is None or not any(isinstance(b, dict) and b.get("id") == "scratchpad"
                          and b.get("keys") == old_keys and b.get("enabled", True) for b in binds):
    sys.exit(1)
pattern = re.compile(r'("id"\s*:\s*"snap-region"(?:(?!"id"\s*:).)*?"keys"\s*:\s*)'
                     + re.escape(json.dumps(old_keys)), re.S)
text, count = pattern.subn(lambda m: m.group(1) + json.dumps(target["keys"]), text, count=1)
if count != 1:
    sys.exit(1)
check = json.loads(text)
check_binds = check.get("binds", []) if isinstance(check, dict) else check
if not any(isinstance(b, dict) and b.get("id") == "snap-region"
           and b.get("keys") == target["keys"] and b.get("cmd") == old_cmd for b in check_binds):
    sys.exit(1)
open(path, "w", encoding="utf-8").write(text)
PY
            then
                say "  region capture moved from SUPER+SHIFT+S to Print; the scratchpad keeps SUPER+SHIFT+S"
            fi
        else
            cp "$SRC/support/hypr/keybinds.json" "$LUCID_DIR/keybinds.json"
            say "  keybinds -> $LUCID_DIR/keybinds.json"
        fi

        if [[ $WITH_PLUGINS -eq 1 ]]; then
            setup_cursor_plugin
        else
            say "  ${dim}cursor plugin skipped (--no-plugins)${r}"
        fi

        for c in kitty playerctl gnome-calculator wpctl brightnessctl; do
            command -v "$c" &>/dev/null || warn "  $c is missing — the binds that use it will do nothing"
        done

    fi
else
    step "Skipping the Hyprland config (--no-hypr)"
    say "  ${dim}the Lucid binds and window rules are not installed${r}"
fi

if [[ $WITH_THEMING -eq 1 ]]; then
    step "Installing the theming layer"

    mkdir -p "$LUCID_DIR/themes" "$MATUGEN_DIR/templates" "$WALL_SCRIPT_DIR" "$HOME/.cache/quickshell"

    cp -r "$SRC/support/lucid/themes/." "$LUCID_DIR/themes/"
    install -m755 "$SRC/support/lucid/apply-theme.sh"      "$LUCID_DIR/apply-theme.sh"
    install -m755 "$SRC/support/lucid/render-templates.sh" "$LUCID_DIR/render-templates.sh"
    install -m755 "$SRC/support/lucid/templates.py"       "$LUCID_DIR/templates.py"
    install -m755 "$SRC/support/lucid/apply-colour.sh"    "$LUCID_DIR/apply-colour.sh"
    install -m755 "$SRC/support/lucid/wallpaper-colours.sh" "$LUCID_DIR/wallpaper-colours.sh"
    install -m755 "$SRC/support/lucid/wallpaper-mode.sh"  "$LUCID_DIR/wallpaper-mode.sh"
    install -m644 "$SRC/support/lucid/matugen-options.sh" "$LUCID_DIR/matugen-options.sh"
    install -m755 "$SRC/support/lucid/gen-pywal-palette.py" "$LUCID_DIR/gen-pywal-palette.py"
    install -m755 "$SRC/support/lucid/add-theme.py"        "$LUCID_DIR/add-theme.py"
    install -m755 "$SRC/support/lucid/scheme-gallery.py"   "$LUCID_DIR/scheme-gallery.py"
    install -m755 "$SRC/support/lucid/palette-edit.py"     "$LUCID_DIR/palette-edit.py"
    install -m755 "$SRC/support/lucid/gen-light-palette.py" "$LUCID_DIR/gen-light-palette.py"
    install -m755 "$SRC/support/lucid/app-palette.py"      "$LUCID_DIR/app-palette.py"
    install -m755 "$SRC/support/lucid/set-mode.sh"         "$LUCID_DIR/set-mode.sh"
    install -m755 "$SRC/support/lucid/sync-sddm.sh"        "$LUCID_DIR/sync-sddm.sh"
    install -m755 "$SRC/support/lucid/sync-starship.sh"    "$LUCID_DIR/sync-starship.sh"
    install -m755 "$SRC/support/lucid/setup-zen.sh"        "$LUCID_DIR/setup-zen.sh"
    mkdir -p "$LUCID_DIR/zen" && cp -r "$SRC/support/zen/." "$LUCID_DIR/zen/"
    install -m644 "$SRC/support/lucid/lucid_palette.py"    "$LUCID_DIR/lucid_palette.py"
    install -m755 "$SRC/support/wallpaper/set-wallpaper.sh" "$WALL_SCRIPT_DIR/set-wallpaper.sh"
    [[ -f "$LUCID_DIR/wallpaper-outputs.conf" ]] || install -m644 "$SRC/support/lucid/wallpaper-outputs.conf" "$LUCID_DIR/wallpaper-outputs.conf"

    DM_UNIT=$(readlink /etc/systemd/system/display-manager.service 2>/dev/null || true)
    DM_UNIT=${DM_UNIT##*/}; CUR_DM=${DM_UNIT%.service}
    EXTRA_DM=()
    for u in /etc/systemd/system/multi-user.target.wants/ly@*.service /etc/systemd/system/graphical.target.wants/xdm.service; do
        [[ -L "$u" ]] && EXTRA_DM+=("${u##*/}")
    done
    if [[ -z "$CUR_DM" && ${#EXTRA_DM[@]} -gt 0 ]]; then
        CUR_DM=${EXTRA_DM[0]%%@*}; CUR_DM=${CUR_DM%.service}
    fi
    case $CUR_DM in
        gdm|lxdm|xdm) DM_NAME=${CUR_DM^^} ;;
        lightdm)      DM_NAME=LightDM ;;
        plasmalogin)  DM_NAME="Plasma Login" ;;
        ly)           DM_NAME=Ly ;;
        *)            DM_NAME=$CUR_DM ;;
    esac
    SDDM_SWITCH=0
    if [[ $WITH_SDDM -eq 1 && $CUR_DM != sddm ]]; then
        if [[ $SDDM_CURRENT -eq 1 || $ASSUME_YES -eq 0 ]] \
            && ask "  Make SDDM your login screen${DM_NAME:+ instead of $DM_NAME}, with Lucid's theme? (from the next restart)"; then
            if sudo dnf install -y sddm && sudo systemctl enable -f sddm.service \
                && { [[ ${#EXTRA_DM[@]} -eq 0 ]] || sudo systemctl disable "${EXTRA_DM[@]}"; }; then
                SDDM_SWITCH=1
                SDDM_CURRENT=1
                DM_BEFORE=$(echo $DM_UNIT "${EXTRA_DM[@]}")
                remember dm "${DM_BEFORE:-none}"
            else
                warn "could not switch the login screen to sddm; skipping its theme"
                WITH_SDDM=0
            fi
        else
            WITH_SDDM=0
            say "  ${dim}login screen left as it is${DM_NAME:+ ($DM_NAME)}, without Lucid's theme${r}"
        fi
    fi
    if [[ $WITH_SDDM -eq 1 ]]; then
        SDDM_THEME_DIR=/usr/share/sddm/themes/lucid
        SDDM_FINGER=()
        if [[ -e /usr/lib/security/pam_fprintd.so ]]; then
            if grep -q '^# >>> lucid: fingerprint login' /etc/pam.d/sddm 2>/dev/null; then
                SDDM_FINGER=(--fingerprint)
            elif ask "  Let the login screen take a fingerprint too? (two lines in /etc/pam.d/sddm, backed up first)"; then
                SDDM_FINGER=(--fingerprint)
            fi
        fi
        SDDM_SET=()
        [[ $SDDM_CURRENT -eq 0 ]] || SDDM_SET=(--current)
        if sudo bash "$SRC/support/sddm/install-theme.sh" "$SDDM_THEME_DIR" "${SDDM_FINGER[@]}" "${SDDM_SET[@]}"; then
            say "  sddm theme      -> $SDDM_THEME_DIR"
            if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
                "$LUCID_DIR/sync-sddm.sh" --missing &>/dev/null || true
            fi
            if [[ $SDDM_SWITCH -eq 1 ]]; then
                say "    sddm is your login screen from the next restart, with this theme"
            elif [[ $SDDM_CURRENT -eq 1 ]]; then
                say "    the login screen shows it from the next login"
            else
                say "    enable it with: Current=lucid under [Theme] in /etc/sddm.conf (or --login-screen)"
            fi
        else
            warn "could not install the sddm theme (needs sudo); skipping"
        fi
    fi

    say "  theme palettes  -> $LUCID_DIR/themes"
    say "  theme scripts   -> $LUCID_DIR"
    say "  wallpaper hook  -> $WALL_SCRIPT_DIR/set-wallpaper.sh"

    cp -r "$SRC/support/matugen/templates/." "$MATUGEN_DIR/templates/"
    say "  matugen templates -> $MATUGEN_DIR/templates/"

    MATUGEN_CFG="$MATUGEN_DIR/config.toml"
    [[ -f "$MATUGEN_CFG" ]] && cp "$MATUGEN_CFG" "$MATUGEN_CFG.backup-$STAMP"
    [[ -f "$MATUGEN_CFG" ]] || printf '[config]\n' > "$MATUGEN_CFG"

    TPL='~/.config/matugen/templates'
    MG_ADDED=(); MG_KEPT=(); MG_SKIPPED=()

    if grep -q '^\[templates\.starship\]' "$MATUGEN_CFG"; then
        awk '
            function flush() { if (!(inblk && lucid)) printf "%s", blk; blk = ""; inblk = 0; lucid = 0 }
            /^\[/ { flush(); if ($0 ~ /^\[templates\.starship\]/) inblk = 1 }
            { blk = blk $0 "\n"; if (inblk && $0 ~ /starship-colors\.toml/) lucid = 1 }
            END { flush() }
        ' "$MATUGEN_CFG" > "$MATUGEN_CFG.lucid-tmp" && cat "$MATUGEN_CFG.lucid-tmp" > "$MATUGEN_CFG"
        rm -f "$MATUGEN_CFG.lucid-tmp"
    fi

    FF_PROFILE=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name '*.default-release' 2>/dev/null | head -1 || true)
    ZEN_PROFILE=$("$LUCID_DIR/setup-zen.sh" profile 2>/dev/null || true)
    if [[ -z "$ZEN_PROFILE" ]] && "$LUCID_DIR/setup-zen.sh" first-run 2>/dev/null; then
        ZEN_PROFILE=$("$LUCID_DIR/setup-zen.sh" profile 2>/dev/null || true)
        say "  zen -> made its profile, so it opens in your colours"
    fi

    if grep -q '^\[templates\.zen\]' "$MATUGEN_CFG"; then
        LUCID_ZEN_OUT="${ZEN_PROFILE:+$ZEN_PROFILE/chrome/lucid-zen.css}" awk '
            function flush() {
                if (inblk && lucid) {
                    if (ENVIRON["LUCID_ZEN_OUT"] != "")
                        sub(/\noutput_path *= *[^\n]*/, "\noutput_path = \047" ENVIRON["LUCID_ZEN_OUT"] "\047", blk)
                    else
                        sub(/\/chrome\/userChrome\.css/, "/chrome/lucid-zen.css", blk)
                }
                printf "%s", blk; blk = ""; inblk = 0; lucid = 0
            }
            /^\[/ { flush(); if ($0 ~ /^\[templates\.zen\]/) inblk = 1 }
            { blk = blk $0 "\n"; if (inblk && $0 ~ /zen-userchrome\.css/) lucid = 1 }
            END { flush() }
        ' "$MATUGEN_CFG" > "$MATUGEN_CFG.lucid-tmp" && cat "$MATUGEN_CFG.lucid-tmp" > "$MATUGEN_CFG"
        rm -f "$MATUGEN_CFG.lucid-tmp"
    fi

    add_template() {
        local name=$1 input=$2 output=$3 guard=${4:-always} hook=${5:-}
        case "$guard" in
            always) ;;
            dir:*)  [[ -d "${guard#dir:}" ]] || { MG_SKIPPED+=("$name"); return 0; } ;;
            file:*) [[ -f "${guard#file:}" ]] || { MG_SKIPPED+=("$name"); return 0; } ;;
            cmd:*)  command -v "${guard#cmd:}" &>/dev/null || { MG_SKIPPED+=("$name"); return 0; } ;;
        esac
        if grep -q "^\[templates\.$name\]" "$MATUGEN_CFG"; then
            MG_KEPT+=("$name"); return 0
        fi
        mkdir -p "$(dirname "${output/#\~/$HOME}")"
        {
            printf '\n[templates.%s]\n' "$name"
            printf "input_path = '%s'\n" "$input"
            printf "output_path = '%s'\n" "$output"
            [[ -n "$hook" ]] && printf "post_hook = '%s'\n" "$hook" || true
        } >> "$MATUGEN_CFG"
        MG_ADDED+=("$name")
    }

    add_template quickshell     "$TPL/quickshell-colors.json"  '~/.cache/quickshell/matugen.json'
    add_template vscode-raw     "$TPL/vscode-colors"           '~/.cache/matugen/vscode-colors'
    add_template vscode-json    "$TPL/vscode-colors.json"      '~/.cache/matugen/vscode-colors.json'
    add_template hyprland       "$TPL/hyprland-colors.lua"     '~/.config/hypr/colors.conf'    "dir:$HOME/.config/hypr"
    add_template kitty          "$TPL/kitty.conf"              '~/.config/kitty/matugen-colors.conf' "cmd:kitty" 'killall -SIGUSR1 kitty 2>/dev/null || true'
    add_template gtk3           "$TPL/gtk-colors.css"          '~/.config/gtk-3.0/colors.css'
    add_template gtk4           "$TPL/gtk-colors.css"          '~/.config/gtk-4.0/colors.css'
    add_template rofi           "$TPL/rofi-colors.rasi"        '~/.config/rofi/colors.rasi'    "dir:$HOME/.config/rofi"
    add_template waybar         "$TPL/colors.css"              '~/.config/waybar/colors.css'   "dir:$HOME/.config/waybar"
    add_template swaync         "$TPL/colors.css"              '~/.config/swaync/colors.css'   "dir:$HOME/.config/swaync"
    add_template wlogout        "$TPL/colors.css"              '~/.config/wlogout/colors.css'  "dir:$HOME/.config/wlogout"
    add_template ags            "$TPL/ags-colors.scss"         '~/.config/ags/style/_colors.scss' "dir:$HOME/.config/ags"
    add_template vesktop        "$TPL/midnight-discord.css"    '~/.config/vesktop/themes/midnight-discord.css' "dir:$HOME/.config/vesktop"
    add_template pywalfox       "$TPL/pywalfox-colors.json"    '~/.cache/wal/colors.json'      "cmd:pywalfox" 'pywalfox update'
    add_template steam-material "$TPL/steam-material.css"      '~/.local/share/Steam/millennium/themes/Material-Theme/css/main/colors/matugen.css' \
                                "dir:$HOME/.local/share/Steam/millennium/themes/Material-Theme"
    add_template qt6ct          "$TPL/qt6ct-colors.conf"       '~/.config/qt6ct/colors/lucid.conf' "cmd:qt6ct" \
                                'touch -c ~/.config/qt6ct/qt6ct.conf'
    add_template kde            "$TPL/kde-colors.colors"       '~/.local/share/color-schemes/Lucid.colors' "cmd:qt6ct"

    if command -v spicetify &>/dev/null || flatpak list --app | grep -q "com.github.PeachCubes.Spice"; then
        SPICE_THEME="$HOME/.config/spicetify/Themes/Lucid"
        if [[ ! -e "$SPICE_THEME" || -f "$SPICE_THEME/.lucid" ]]; then
            mkdir -p "$SPICE_THEME"
            for f in user.css theme.js .lucid; do
                install -m644 "$SRC/support/spicetify/Lucid/$f" "$SPICE_THEME/$f"
            done
            [[ -f "$SPICE_THEME/color.ini" ]] || install -m644 "$SRC/support/spicetify/Lucid/color.ini" "$SPICE_THEME/color.ini"
            say "  spotify theme   -> $SPICE_THEME"
        else
            warn "  $SPICE_THEME is another theme of that name; Lucid's stays in support/spicetify/Lucid"
        fi
    fi
    add_template spicetify-lucid "$TPL/spicetify-colors.ini"   '~/.config/spicetify/Themes/Lucid/color.ini' "dir:$HOME/.config/spicetify/Themes/Lucid" \
                                '[ "$(spicetify config current_theme 2>/dev/null)" = Lucid ] && spicetify -q -n refresh >/dev/null 2>&1; true'

    if [[ -n "$FF_PROFILE" ]]; then
        add_template firefox-website-colors "$TPL/firefox-colors.css" "$FF_PROFILE/chrome/colors.css"
    else
        MG_SKIPPED+=(firefox-website-colors)
    fi
    if [[ -n "$ZEN_PROFILE" ]]; then
        add_template zen "$TPL/zen-userchrome.css" "$ZEN_PROFILE/chrome/lucid-zen.css"
        add_template zen-sites "$TPL/zen-sites.css" "$ZEN_PROFILE/chrome/lucid-sites.css"
        "$LUCID_DIR/setup-zen.sh" install || warn "could not point zen's userChrome.css at Lucid's colours"
        "$LUCID_DIR/setup-zen.sh" program --check && ZEN_LOADER=0 || ZEN_LOADER=$?
        if (( ZEN_LOADER == 1 )) \
            && ask "  Let Zen change colours while it runs? (puts fx-autoconfig's loader in Zen's folder, needs sudo)"; then
            "$LUCID_DIR/setup-zen.sh" program || warn "could not add zen's loader; its colours change when it restarts"
        fi
    else
        MG_SKIPPED+=(zen)
    fi

    (( ${#MG_ADDED[@]} ))   && say "  matugen added:   ${MG_ADDED[*]}"                                || true
    (( ${#MG_KEPT[@]} ))    && say "  ${dim}matugen kept:    ${MG_KEPT[*]}${r}"                       || true
    (( ${#MG_SKIPPED[@]} )) && say "  ${dim}matugen skipped: ${MG_SKIPPED[*]} (not installed)${r}"    || true

    ini_add_keys() {
        local file=$1 section=$2 keys=$3
        mkdir -p "$(dirname "$file")"
        if [[ ! -f "$file" ]]; then
            printf '[%s]\n%s\n' "$section" "$keys" > "$file"
        elif grep -qxF "[$section]" "$file"; then
            awk -v s="[$section]" -v k="$keys" '{ print } $0 == s { print k }' "$file" > "$file.lucid-tmp" \
                && cat "$file.lucid-tmp" > "$file"
            rm -f "$file.lucid-tmp"
        else
            printf '\n[%s]\n%s\n' "$section" "$keys" >> "$file"
        fi
    }

    QT6CT_CFG="$HOME/.config/qt6ct/qt6ct.conf"
    if command -v qt6ct &>/dev/null && grep -q '^\[templates\.qt6ct\]' "$MATUGEN_CFG"; then
        if grep -qE '^(custom_palette|color_scheme_path)=' "$QT6CT_CFG" 2>/dev/null; then
            say "  ${dim}qt6ct already has a palette${r}"
        else
            ini_add_keys "$QT6CT_CFG" Appearance \
                "color_scheme_path=$HOME/.config/qt6ct/colors/lucid.conf"$'\n'"custom_palette=true"
            say "  qt6ct now uses the theme's palette"
        fi
    fi

    KDEGLOBALS="$HOME/.config/kdeglobals"
    if command -v qt6ct &>/dev/null && grep -q '^\[templates\.kde\]' "$MATUGEN_CFG"; then
        if grep -q '^ColorScheme=' "$KDEGLOBALS" 2>/dev/null; then
            say "  ${dim}kdeglobals already names a colour scheme${r}"
        else
            ini_add_keys "$KDEGLOBALS" UiSettings "ColorScheme=Lucid"
            say "  KDE apps now use the theme's colour scheme"
        fi
    fi

    for gtkver in 3.0 4.0; do
        gtkdir="$HOME/.config/gtk-$gtkver"
        mkdir -p "$gtkdir"
        if [[ -f "$gtkdir/gtk.css" ]] && grep -q "colors.css" "$gtkdir/gtk.css"; then
            say "  ${dim}gtk-$gtkver already imports colors.css${r}"
        else
            [[ -f "$gtkdir/gtk.css" ]] && cp "$gtkdir/gtk.css" "$gtkdir/gtk.css.backup-$STAMP"
            printf "@import url('colors.css');\n" >> "$gtkdir/gtk.css"
            say "  gtk-$gtkver now imports colors.css"
        fi
    done

    if [[ $WITH_LOOK -eq 1 ]] && ask "  Apply the Lucid look (kitty, starship prompt, fastfetch, VSCode and Spotify themes, GTK theme + icons)?"; then

        GTK_THEME_NAME=adw-gtk3-dark
        ICON_THEME_NAME=FairyWren_Dark

        ini_set() {
            local f=$1 k=$2 v=$3
            mkdir -p "$(dirname "$f")"
            if [[ ! -f "$f" ]]; then
                printf '[Settings]\n%s=%s\n' "$k" "$v" > "$f"
                return 0
            fi
            grep -q '^\[Settings\]' "$f" || printf '\n[Settings]\n' >> "$f"
            if grep -q "^$k=" "$f"; then
                sed -i "s|^$k=.*|$k=$v|" "$f"
            else
                sed -i "0,/^\[Settings\]/s|^\[Settings\]|[Settings]\n$k=$v|" "$f"
            fi
        }

        ICONS_DIR="$HOME/.local/share/icons"
        if [[ -d "$ICONS_DIR/$ICON_THEME_NAME" ]]; then
            say "  ${dim}keeping the FairyWren icons already in $ICONS_DIR${r}"
        elif ! command -v git &>/dev/null; then
            warn "  git is not installed — skipping the FairyWren icon theme"
            ICON_THEME_NAME=""
        else
            say "  fetching the FairyWren icon theme (~140MB, one-time)"
            FW_TMP=$(mktemp -d)
            if git clone --depth 1 https://gitlab.com/FreshDoctor/FairyWren-Icons.git \
                 "$FW_TMP/fw" &>/dev/null \
               && [[ -d "$FW_TMP/fw/FairyWren_Dark" && -d "$FW_TMP/fw/FairyWren_Light" ]]; then
                mkdir -p "$ICONS_DIR"
                cp -r "$FW_TMP/fw/FairyWren_Dark" "$FW_TMP/fw/FairyWren_Light" "$ICONS_DIR/"
                say "  FairyWren icons -> $ICONS_DIR"
            else
                warn "  could not fetch the FairyWren icons — leaving the icon theme alone"
                ICON_THEME_NAME=""
            fi
            rm -rf "$FW_TMP"
        fi

        if [[ -n "$ICON_THEME_NAME" ]] && command -v gtk-update-icon-cache &>/dev/null; then
            for v in Dark Light; do
                [[ -d "$ICONS_DIR/FairyWren_$v" ]] || continue
                gtk-update-icon-cache -qtf "$ICONS_DIR/FairyWren_$v" &>/dev/null || true
            done
        fi

        if [[ ! -d /usr/share/themes/$GTK_THEME_NAME && ! -d "$HOME/.themes/$GTK_THEME_NAME" ]]; then
            warn "  $GTK_THEME_NAME is not installed — install adw-gtk3-theme"
        fi

        for gtkver in 3.0 4.0; do
            gtkini="$HOME/.config/gtk-$gtkver/settings.ini"
            [[ -f "$gtkini" ]] && cp "$gtkini" "$gtkini.backup-$STAMP"
            ini_set "$gtkini" gtk-theme-name "$GTK_THEME_NAME"
            ini_set "$gtkini" gtk-application-prefer-dark-theme 1
            [[ -n "$ICON_THEME_NAME" ]] && ini_set "$gtkini" gtk-icon-theme-name "$ICON_THEME_NAME"
        done
        say "  gtk-3.0 and gtk-4.0 settings.ini -> $GTK_THEME_NAME${ICON_THEME_NAME:+ + $ICON_THEME_NAME}"

        if command -v gsettings &>/dev/null; then
            for kv in gtk-theme="$GTK_THEME_NAME" color-scheme=prefer-dark icon-theme="$ICON_THEME_NAME"; do
                [[ -n "${kv#*=}" ]] || continue
                old=$(gsettings get org.gnome.desktop.interface "${kv%%=*}" 2>/dev/null) || continue
                [[ "$old" == "'${kv#*=}'" ]] || remember "gsettings.${kv%%=*}" "$old"
            done
            gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME_NAME" 2>/dev/null || true
            gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
            [[ -n "$ICON_THEME_NAME" ]] && \
                gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME_NAME" 2>/dev/null || true
            say "  gsettings -> $GTK_THEME_NAME, prefer-dark${ICON_THEME_NAME:+, $ICON_THEME_NAME}"
        else
            warn "  gsettings not found — GNOME apps may ignore the theme"
        fi

        KITTY_CFG="$HOME/.config/kitty/kitty.conf"
        KITTY_EXISTED=0; [[ -f "$KITTY_CFG" ]] && KITTY_EXISTED=1

        kitty_is_lucids() {
            [[ $(head -n1 "$1") == "# Lucid — kitty" ]] || return 1
            local ours extra
            ours=$(grep -vE '^[[:space:]]*(#|$)' "$SRC/support/look/kitty.conf"; printf '%s\n' "background_opacity 0.7")
            extra=$(grep -vE '^[[:space:]]*(#|$)' "$1" | grep -vxF -e "$ours" || true)
            [[ -z $extra ]]
        }
        if [[ -f "$KITTY_CFG" ]] && ! cmp -s "$KITTY_CFG" "$SRC/support/look/kitty.conf" && kitty_is_lucids "$KITTY_CFG"; then
            cp "$KITTY_CFG" "$KITTY_CFG.backup-$STAMP"
            cp "$SRC/support/look/kitty.conf" "$KITTY_CFG"
            say "  kitty.conf -> the current Lucid one (the old copy: kitty.conf.backup-$STAMP)"
        fi

        if [[ -f "$HOME/.config/kitty/kitty.conf" ]]; then
            if grep -q "matugen-colors.conf" "$HOME/.config/kitty/kitty.conf"; then
                say "  ${dim}kitty.conf already includes matugen-colors.conf${r}"
            else
                cp "$HOME/.config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf.backup-$STAMP"
                printf '\n# added by Lucid — colours follow the active theme\ninclude ./matugen-colors.conf\n' \
                    >> "$HOME/.config/kitty/kitty.conf"
                say "  kitty.conf now includes matugen-colors.conf"
            fi
        else
            mkdir -p "$HOME/.config/kitty"
            cp "$SRC/support/look/kitty.conf" "$HOME/.config/kitty/kitty.conf"
            say "  kitty.conf -> ~/.config/kitty/kitty.conf"
        fi

        if [[ ! -f "$HOME/.config/kitty/lucid-glass.conf" ]]; then
            printf '# generated by lucid settings\ndynamic_background_opacity yes\nbackground_opacity 1.00\n' \
                > "$HOME/.config/kitty/lucid-glass.conf"
            say "  lucid-glass.conf -> ~/.config/kitty/lucid-glass.conf"
        fi
        if grep -q "lucid-glass.conf" "$KITTY_CFG"; then
            say "  ${dim}kitty.conf already includes lucid-glass.conf${r}"
        else
            [[ $KITTY_EXISTED -eq 1 && ! -f "$KITTY_CFG.backup-$STAMP" ]] \
                && cp "$KITTY_CFG" "$KITTY_CFG.backup-$STAMP"
            printf '\n# added by Lucid — opacity follows the Glass slider\ninclude ./lucid-glass.conf\n' \
                >> "$KITTY_CFG"
            say "  kitty.conf now follows the Glass slider"
        fi

        if command -v fish &>/dev/null; then
            if grep -qE '^[[:space:]]*shell[[:space:]]+' "$KITTY_CFG"; then
                say "  ${dim}kitty.conf already sets a shell${r}"
            else
                [[ $KITTY_EXISTED -eq 1 && ! -f "$KITTY_CFG.backup-$STAMP" ]] \
                    && cp "$KITTY_CFG" "$KITTY_CFG.backup-$STAMP"
                printf '\n# added by Lucid\nshell fish\n' >> "$KITTY_CFG"
                say "  kitty.conf now opens fish"
            fi
        else
            sed -i '/^# kitty opens fish rather than the login shell$/d; /^shell fish$/d' "$KITTY_CFG"
            warn "  fish is not installed — kitty will use your login shell"
        fi

        vscode_wire() {
            local cli=$1 cfg=$2
            command -v "$cli" &>/dev/null || return 0
            if "$cli" --list-extensions 2>/dev/null | grep -i "matugen-theme" >/dev/null; then
                say "  ${dim}$cli already has the Matugen theme${r}"
            elif "$cli" --install-extension haikalllp.matugen-theme &>/dev/null; then
                say "  installed the Matugen theme extension for $cli"
            else
                warn "  could not install the Matugen theme for $cli — do it by hand"
            fi

            mkdir -p "$(dirname "$cfg")"
            if [[ ! -f "$cfg" ]]; then
                printf '{\n  "workbench.colorTheme": "Matugen"\n}\n' > "$cfg"
                say "  $cli settings.json -> Matugen theme"
            elif grep -q '"workbench.colorTheme"' "$cfg"; then
                say "  ${dim}$cli already sets workbench.colorTheme${r}"
            else
                cp "$cfg" "$cfg.backup-$STAMP"
                awk 'ins != 1 && /\{/ { print; print "  \"workbench.colorTheme\": \"Matugen\","; ins = 1; next } 1' \
                    "$cfg" > "$cfg.lucid-tmp" && mv "$cfg.lucid-tmp" "$cfg"
                if grep -q '"workbench.colorTheme"' "$cfg"; then
                    say "  $cli now uses the Matugen theme"
                else
                    cp "$cfg.backup-$STAMP" "$cfg"
                    warn "  couldn't edit $cli settings.json — set the Matugen theme by hand"
                fi
            fi
        }

        vscode_wire codium   "$HOME/.config/VSCodium/User/settings.json"
        vscode_wire code     "$HOME/.config/Code/User/settings.json"
        vscode_wire code-oss "$HOME/.config/Code - OSS/User/settings.json"

        if command -v spicetify &>/dev/null && [[ -f "$HOME/.config/spicetify/Themes/Lucid/.lucid" ]]; then
            spice_theme=$(spicetify config current_theme 2>/dev/null || true)
            if [[ -z "$spice_theme" || "$spice_theme" == SpicetifyDefault || "$spice_theme" == Lucid ]]; then
                spicetify -q config current_theme Lucid color_scheme lucid inject_css 1 replace_colors 1 inject_theme_js 1 || true
                spice_app=$(spicetify config spotify_path 2>/dev/null || true)
                spice_app="${spice_app%/}"
                spice_prefs=$(spicetify config prefs_path 2>/dev/null || true)
                if [[ -n "$spice_app" && -d "$spice_app/Apps" && ( -z "$spice_prefs" || ! -f "$spice_prefs" ) ]]; then
                    say "  ${dim}spotify takes Lucid's theme after its first start: open it once, close it, then${r}"
                    if [[ -w "$spice_app/Apps" ]]; then
                        say "  ${dim}  spicetify backup apply${r}"
                    else
                        say "  ${dim}  sudo chown -R \$USER $spice_app/Apps && spicetify backup apply${r}"
                    fi
                elif [[ -n "$spice_app" && -d "$spice_app/Apps" ]]; then
                    if [[ ! -w "$spice_app/Apps" ]] \
                        && ask "  Let Spicetify theme Spotify? (makes you the owner of $spice_app/Apps, needs sudo)"; then
                        sudo chown -R "$USER" "$spice_app/Apps" || warn "  could not take $spice_app/Apps"
                    fi
                    if [[ -w "$spice_app/Apps" ]]; then
                        if spicetify -q -n apply &>/dev/null || spicetify -q -n backup apply &>/dev/null; then
                            say "  spotify -> Lucid's theme (it shows once Spotify restarts)"
                        else
                            warn "  spicetify could not patch Spotify; run: spicetify backup apply"
                        fi
                    else
                        warn "  Spotify's folder isn't yours, so it keeps its own look; for Lucid's: sudo chown -R \$USER $spice_app/Apps && spicetify backup apply"
                    fi
                fi
            else
                say "  ${dim}spicetify uses $spice_theme; Lucid's: spicetify config current_theme Lucid color_scheme lucid && spicetify apply${r}"
            fi
        fi

        if grep -qs 'spotify-flags.conf' /usr/bin/spotify 2>/dev/null; then
            spotify_flags="${XDG_CONFIG_HOME:-$HOME/.config}/spotify-flags.conf"
            spotify_added=()
            [[ -s "$spotify_flags" && -n "$(tail -c1 "$spotify_flags")" ]] && printf '\n' >> "$spotify_flags"
            if ! grep -qs -- '^--enable-smooth-scrolling' "$spotify_flags"; then
                printf '%s\n' "# added by Lucid: smooth wheel scrolling (Chromium keeps it off on Linux)" \
                    "--enable-smooth-scrolling" >> "$spotify_flags"
                spotify_added+=(smooth-scrolling)
            fi
            if ! grep -qs -- '^--ozone-platform' "$spotify_flags"; then
                printf '%s\n' "# added by Lucid: native Wayland, so Hyprland draws the pointer from the shell's own theme" \
                    "# (under XWayland Spotify keeps the cursor colours it loaded at start)" \
                    "--ozone-platform=wayland" >> "$spotify_flags"
                spotify_added+=(wayland)
            fi
            (( ${#spotify_added[@]} )) && say "  spotify flags   -> $spotify_flags (${spotify_added[*]})"
        fi

        STARSHIP_CFG="$HOME/.config/starship.toml"
        starship_shape() { awk '/^\[/ { skip = ($0 == "[palettes.colors]") } !skip' "$1" | md5sum | cut -c1-32; }
        STARSHIP_OLD_SHAPES="45f0cc0634e505763613a1c4b8bbdbc5 fc6cc84e525ac275570158a41d7dfc66"
        if [[ ! -f "$STARSHIP_CFG" ]]; then
            cp "$SRC/support/look/starship.toml" "$STARSHIP_CFG"
            say "  starship.toml -> ~/.config/starship.toml"
        elif grep -q '^\[palettes.colors\]' "$STARSHIP_CFG"; then
            shape=$(starship_shape "$STARSHIP_CFG")
            if [[ $shape == "$(starship_shape "$SRC/support/look/starship.toml")" ]]; then
                say "  ${dim}keeping your starship.toml (already the Lucid prompt)${r}"
            elif [[ " $STARSHIP_OLD_SHAPES " == *" $shape "* ]]; then
                cp "$STARSHIP_CFG" "$STARSHIP_CFG.backup-$STAMP"
                cp "$SRC/support/look/starship.toml" "$STARSHIP_CFG"
                [[ -x "$LUCID_DIR/sync-starship.sh" ]] && "$LUCID_DIR/sync-starship.sh" &>/dev/null || true
                say "  starship.toml -> the new Lucid prompt (the old one: starship.toml.backup-$STAMP)"
            else
                say "  ${dim}keeping your starship.toml; the new Lucid prompt is support/look/starship.toml${r}"
            fi
        else
            cp "$STARSHIP_CFG" "$STARSHIP_CFG.backup-$STAMP"
            cp "$SRC/support/look/starship.toml" "$STARSHIP_CFG"
            say "  your starship.toml -> starship.toml.backup-$STAMP"
            say "  starship.toml -> ~/.config/starship.toml"
        fi
        command -v starship &>/dev/null \
            || warn "  starship is not installed — the prompt config is in place but unused"

        LOGIN_SH=$(basename "${SHELL:-}")
        starship_init() {
            local rc=$1 line=$2 shname=$3 always=${4:-0}
            if [[ ! -f "$rc" ]]; then
                [[ "$shname" == "$LOGIN_SH" || $always -eq 1 ]] || return 0
                mkdir -p "$(dirname "$rc")"
                printf '# added by Lucid\n%s\n' "$line" > "$rc"
                say "  created $(basename "$rc") to start starship"
                return 0
            fi
            if grep -F 'starship init' "$rc" >/dev/null; then
                say "  ${dim}$(basename "$rc") already starts starship${r}"
            else
                cp "$rc" "$rc.backup-$STAMP"
                printf '\n# added by Lucid\n%s\n' "$line" >> "$rc"
                say "  $(basename "$rc") now starts starship"
            fi
        }
        starship_init "$HOME/.bashrc"                  'eval "$(starship init bash)"'   bash
        starship_init "$HOME/.zshrc" 'eval "$(starship init zsh)"
TRAPWINCH() { zle && { zle reset-prompt; zle -R } }'    zsh
        starship_init "$HOME/.config/fish/config.fish" 'starship init fish | source'    fish 1

        FISH_CFG="$HOME/.config/fish/config.fish"
        if [[ -f "$HOME/.config/fish/functions/fish_greeting.fish" ]] \
           || grep -qE '^SETUVAR fish_greeting:' "$HOME/.config/fish/fish_variables" 2>/dev/null \
           || grep -qE '^[[:space:]]*(set[[:space:]]+(-{1,2}[[:alpha:]]+[[:space:]]+)*fish_greeting([[:space:]]|$)|function[[:space:]]+fish_greeting)' "$FISH_CFG" 2>/dev/null; then
            say "  ${dim}fish already has its greeting set${r}"
        elif [[ -f "$FISH_CFG" ]]; then
            [[ -f "$FISH_CFG.backup-$STAMP" ]] || cp "$FISH_CFG" "$FISH_CFG.backup-$STAMP"
            printf '\n# added by Lucid: no greeting when a terminal opens\nset -g fish_greeting\n' >> "$FISH_CFG"
            say "  fish no longer greets every new terminal"
        fi

        fc-list 2>/dev/null | grep -i 'JetBrainsMono Nerd Font' >/dev/null \
            || warn "  JetBrainsMono Nerd Font is missing — the prompt will show boxes"

        FASTFETCH_CFG="$HOME/.config/fastfetch/config.jsonc"
        if [[ ! -f "$FASTFETCH_CFG" ]]; then
            mkdir -p "$(dirname "$FASTFETCH_CFG")"
            cp "$SRC/support/look/fastfetch.jsonc" "$FASTFETCH_CFG"
            say "  fastfetch config -> ~/.config/fastfetch/config.jsonc"
        elif cmp -s "$FASTFETCH_CFG" "$SRC/support/look/fastfetch.jsonc"; then
            say "  ${dim}fastfetch config is already Lucid's${r}"
        else
            say "  ${dim}keeping your fastfetch config; Lucid's is support/look/fastfetch.jsonc${r}"
        fi

        if [[ $HYPR_LUA_INSTALLED -eq 1 ]]; then
            say "  ${dim}blur comes from modules/decorations.lua${r}"
        elif [[ -f "$HYPR_DIR/hyprland.lua" ]]; then
            add_hypr_module lucid-look "$SRC/support/look/lucid-look.lua"
            add_hypr_module glass "$SRC/support/hypr/modules/glass.lua"
            add_hypr_module settings "$SRC/support/hypr/modules/settings.lua"
            add_hypr_module startup "$SRC/support/hypr/modules/startup.lua"
        elif [[ -f "$HYPR_DIR/hyprland.conf" ]]; then
            cp "$SRC/support/look/lucid-look.conf" "$HYPR_DIR/lucid-look.conf"
            if grep -q "lucid-look.conf" "$HYPR_DIR/hyprland.conf"; then
                say "  ${dim}hyprland.conf already sources lucid-look.conf${r}"
            else
                cp "$HYPR_DIR/hyprland.conf" "$HYPR_DIR/hyprland.conf.backup-$STAMP"
                printf '\nsource = ~/.config/hypr/lucid-look.conf\n' >> "$HYPR_DIR/hyprland.conf"
                say "  hyprland.conf now sources lucid-look.conf"
            fi
        else
            mkdir -p "$HYPR_DIR"
            cp "$SRC/support/look/lucid-look.conf" "$HYPR_DIR/lucid-look.conf"
            warn "  no hyprland config found — source lucid-look.conf yourself"
        fi
    fi

    [[ -f "$HOME/.cache/current_theme" ]] || printf 'matugen' > "$HOME/.cache/current_theme"
    if [[ ! -s "$HOME/.cache/quickshell/matugen.json" ]]; then
        cp "$SRC/support/lucid/themes/nord/quickshell.json" "$HOME/.cache/quickshell/matugen.json"
        say "  seeded a starter palette (nord) — pick a theme in Settings to change it"
    fi
else
    step "Skipping the theming layer (--no-theming)"
    say "  the theme picker and wallpaper strip will not work until it is installed"
fi

if [[ $WITH_WALLPAPERS -eq 1 ]]; then
    step "Installing wallpapers"
    WALL_DIR="$HOME/Pictures/wallpapers"
    mkdir -p "$WALL_DIR"
    if [[ -d "$SRC/wallpapers" ]]; then
        cp -rn "$SRC/wallpapers/." "$WALL_DIR/" 2>/dev/null || true
        say "  wallpapers -> $WALL_DIR"
    else
        warn "  wallpapers directory not found in source"
    fi
else
    step "Skipping wallpapers (--no-wallpapers)"
fi

step "Installation complete"

if [[ $DEPS_OK -eq 0 ]]; then
    warn "some dependencies were not installed — some features may not work"
fi

if [[ $SDDM_SWITCH -eq 1 ]]; then
    say ""
    say "  ${b}SDDM is now your login screen.${r} Reboot to see Lucid's login theme."
fi

say ""
say "  To start Lucid, log into a Hyprland session (Wayland)."
say "  The shell will autostart via ~/.config/hypr/modules/autostart.lua"
say ""
say "  On first run, open Settings → General and pick a wallpaper."
say "  That wallpaper generates your colour palette."
say ""
say "  Credit: Original Lucid by Sn3akyy1 (https://github.com/Sn3akyy1/lucid)"
say "  Fedora adaptation by benedekchess"