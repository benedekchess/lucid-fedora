<div align="center">

<img src="assets/logo.svg" width="96" alt="Lucid">

# Lucid

### Lucid is an ecosystem.

A Material 3 Expressive desktop for Hyprland, built on [Quickshell](https://quickshell.org).<br>
The shell, its own apps, its own icons, pointer and login screen, all coloured by your wallpaper.

**[Website](https://sn3akyy1.github.io/lucid/)** &nbsp;·&nbsp;
**[Install](#install)** &nbsp;·&nbsp;
**[Fedora Install](#fedora-install)** &nbsp;·&nbsp;
**[Tour](#a-tour)** &nbsp;·&nbsp;
**[What's in it](#whats-in-it)** &nbsp;·&nbsp;
**[Keybinds](#keybinds)** &nbsp;·&nbsp;
**[IPC](#ipc-reference)** &nbsp;·&nbsp;
**[Changelog](CHANGELOG.md)**

<p>
  <a href="https://github.com/Sn3akyy1/lucid/releases"><img alt="Version" src="https://img.shields.io/badge/VERSION-v1.21.2-00F0FF?style=for-the-badge&labelColor=00363A"></a>
  <a href="https://github.com/Sn3akyy1/lucid/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Sn3akyy1/lucid?style=for-the-badge&label=STARS&labelColor=00363A&color=B7C7EA"></a>
  <a href="https://github.com/Sn3akyy1/lucid/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/Sn3akyy1/lucid?style=for-the-badge&label=LAST%20COMMIT&labelColor=00363A&color=80D4DC"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/LICENSE-MIT-80CBC4?style=for-the-badge&labelColor=00363A"></a>
</p>
<p>
  <img alt="Arch Linux" src="https://img.shields.io/badge/ARCH%20LINUX-80D4DC?style=for-the-badge&logo=archlinux&logoColor=00363A">
  <img alt="Fedora Linux" src="https://img.shields.io/badge/FEDORA%20LINUX-294172?style=for-the-badge&logo=fedora&logoColor=white">
  <img alt="Hyprland" src="https://img.shields.io/badge/HYPRLAND%200.55%2B-80CBC4?style=for-the-badge&labelColor=00363A">
  <a href="https://quickshell.org"><img alt="Built on Quickshell" src="https://img.shields.io/badge/BUILT%20ON-QUICKSHELL-B7C7EA?style=for-the-badge&labelColor=00363A"></a>
  <a href="https://sn3akyy1.github.io/lucid/"><img alt="Website" src="https://img.shields.io/badge/WEBSITE-SN3AKYY1.GITHUB.IO%2FLUCID-00F0FF?style=for-the-badge&labelColor=00363A"></a>
</p>

<img src="assets/desktop.webp" alt="The Lucid desktop in blue: a clock, a calendar, the song playing and the weather on the left, battery, system and to-do widgets on the right, and the visualiser along the bottom">

</div>

> [!TIP]
> **New in v1.21.2: a screen that dozes, and notifications made over.**
> An always-on display when the idle settings turn the screen off; a
> notification centre rebuilt in Material You, with cards in the corner while
> the bar is off; your other calendars beside your reminders; a wallpaper sheet
> in edit mode; and Spotify in Lucid's colours. The shell shows the highlights
> once after you update; everything is in the
> [changelog](CHANGELOG.md#v1212--2026-12-02).

> [!NOTE]
> **Hear about new versions** with **Watch → Custom → Releases** at the top of
> this page, or let Lucid tell you: it asks GitHub once a day and updates itself
> from *Settings → About* when a release is out. See [Updating](#updating).

## The ecosystem

<table>
<tr>
<th width="33%">The shell</th>
<th width="33%">Its apps</th>
<th width="33%">Its look</th>
</tr>
<tr valign="top">
<td>

[The bar](#the-bar) in islands, notches or one full strip, top or bottom<br>
[A dock that grows into the launcher](#dock-and-launcher)<br>
[The control centre](#control-centre), laid out by you<br>
[Desktop widgets](#desktop-widgets) and [desktop icons](#desktop-icons)<br>
[Edit mode](#edit-mode) to arrange it all in place<br>
[Notifications, the OSD and toasts](#notifications-osd-and-sounds)<br>
[Lock and login screen](#lock-login-and-session)

</td>
<td>

[**Lumen**](#lumen), files and every file dialog<br>
[**Lens**](#lens), pictures and videos<br>
[**LucidShot**](#lucidshot), screenshots, text, colour and recording<br>
[**Settings**](#settings), the whole desktop without a config file<br>
[Lyrics, music and the visualiser](#music)<br>
[Emoji, GIFs and the clipboard](#dock-and-launcher)<br>
[A phone, over KDE Connect](#settings)

</td>
<td>

[One palette from your wallpaper](#theming), light or dark<br>
Every app themed along: GTK, Qt, KDE, kitty, Zen, VSCodium<br>
[Icons of Lucid's own](#look-and-motion)<br>
[A pointer of Lucid's own](#look-and-motion)<br>
[Sounds of its own](#notifications-osd-and-sounds)<br>
[Motion on springs](#look-and-motion)<br>
Google Sans Flex, built in

</td>
</tr>
</table>

## A tour

<table>
<tr>
<td width="50%"><img src="assets/apps.webp" alt="Settings, Lumen and Lens open together in a red palette"><br><sub><b>Its own apps.</b> Settings, Lumen and Lens, all in the colours of the wallpaper.</sub></td>
<td width="50%"><img src="assets/edit-mode.webp" alt="Edit mode with the widget panel open"><br><sub><b>Edit mode.</b> The widget panel beside the desktop it arranges.</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/control-centre-editor.webp" alt="The control centre's editor: blocks to add, the panel and layouts to start from"><br><sub><b>The control centre's editor.</b> Blocks to add, the panel itself, and layouts to start from.</sub></td>
<td width="50%"><img src="assets/lumen.webp" alt="Lumen in a green palette"><br><sub><b>Lumen.</b> Places, folders and a preview pane, in a green palette.</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/lyrics-widget.webp" alt="The Lyrics widget singing along word by word"><br><sub><b>Lyrics on the desktop.</b> The widget sings along, word by word.</sub></td>
<td width="50%"><img src="assets/lyrics-panel.webp" alt="The media panel's Lyrics page"><br><sub><b>Lyrics in the bar.</b> The media panel follows the song line by line.</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/bottom-bar.webp" alt="The bar as one strip along the bottom edge"><br><sub><b>The bottom edge.</b> One full bar, the dock's apps in the middle of it.</sub></td>
<td width="50%"><img src="assets/lucidshot.webp" alt="LucidShot over a frozen screen"><br><sub><b>LucidShot.</b> Drag out a region or click a window on the frozen screen.</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/lock-screen.webp" alt="The lock screen with a big two-tone clock, the song playing and the weather"><br><sub><b>The lock screen.</b> Ten styles and widgets you place yourself; the login screen wears it too.</sub></td>
<td width="50%"><img src="assets/language.webp" alt="Settings in German, with the on-screen keyboard in the German layout"><br><sub><b>Your language.</b> Settings in German, and the on-screen keyboard in your layout.</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/workspaces-overview.webp" alt="The workspace overview pulled down from the top of the screen"><br><sub><b>The workspace overview.</b> Down from the top: every workspace with live pictures of its windows, and the scratchpads beneath.</sub></td>
<td width="50%"><img src="assets/desktop-icons.webp" alt="Desktop icons beside a shaped clock, the song playing, today's date and the day's progress"><br><sub><b>Desktop icons and widgets.</b> Your Desktop folder on the wallpaper, a shaped clock, what is playing, today and how much of the day has gone.</sub></td>
</tr>
</table>

## Fedora Install

> **This is a Fedora adaptation of the original Arch Linux installer by Sn3akyy1.**
> Original: https://github.com/Sn3akyy1/lucid
> Credit: Sn3akyy1 for the original Lucid desktop shell

Lucid on Fedora uses **dnf**, **Flatpak**, and **COPR repositories** instead of pacman/AUR.

### Prerequisites

- **Fedora Linux** (Workstation or Silverblue)
- **Hyprland 0.55+** (installed by the script via COPR)
- A Wayland session (for the GUI installer) or terminal access

### Quick Install

```bash
git clone https://github.com/benedekchess/lucid-fedora.git
cd lucid-fedora
./install-fedora.sh
```

In a Wayland session, this opens a graphical installer window. In a terminal or with any option, it runs in the terminal.

### What the Fedora installer does

1. **Checks your system** — Fedora-only, refuses to run on other distros
2. **Enables RPM Fusion** — for ffmpeg, Steam, and multimedia codecs (asked first)
3. **Enables COPR repositories** — for Hyprland ecosystem packages:
   - `solopasha/hyprland` — Hyprland, hypridle, hyprsunset, hyprpicker, hyprland-protocols
   - `atim/*` — starship, cava, cliphist, grim, wf-recorder, wl-clipboard, wtype, slurp, awww, hyprpicker
4. **Installs RPM packages** — all core dependencies via dnf
5. **Installs Flatpak apps** — dock apps from Flathub:
   - Zen Browser, VSCodium, Vesktop (Discord), Spotify, Proton VPN, Steam
6. **Copies the shell** to `~/.config/quickshell` (backs up existing)
7. **Sets up Hyprland** — lua config, binds, window rules, blur, animations, autostart
8. **Sets up theming** — matugen templates, palettes, wallpaper hook
9. **Applies the Lucid look** — kitty, starship, fastfetch, VSCode, GTK theme + FairyWren icons
10. **Optional: SDDM theme** — Lucid's login screen theme

### Installer Options

| Flag | What it does |
|------|--------------|
| `--no-theming` | Skip palette layer; leave `~/.config/lucid` and `~/.config/matugen` alone |
| `--no-look` | Don't touch kitty.conf, starship.toml, fastfetch, VSCode settings |
| `--no-hypr` | Keep your Hyprland config; Lucid's binds/rules/blur not installed |
| `--no-apps` | Don't install Flatpak dock apps (Zen, VSCodium, Spotify, Steam, ...) |
| `--no-wallpapers` | Don't copy bundled wallpapers to `~/Pictures/wallpapers` |
| `--with-hypr` | Reinstall Lucid's Hyprland config even when one is in place |
| `--no-plugins` | Don't build the tilting-cursor Hyprland plugin |
| `--no-sddm` | Don't install the login screen theme |
| `--login-screen` | Make Lucid's theme the login screen (Current=lucid in /etc/sddm.conf) |
| `--skip-deps` | Only check for packages, don't install |
| `-y, --yes` | Accept every prompt automatically |
| `--gui` | Force graphical installer window |
| `--terminal` | Force terminal mode |

### Updating

From v1.21+, **Settings → About** has an **Update button** when a new release is out. It runs the new release's installer.

By hand:
```bash
git pull
./install-fedora.sh
```

### Uninstall

```bash
./uninstall.sh
```

Moves `~/.config/quickshell` aside (settings survive), leaves packages alone. Offers to restore: login screen, GTK theme, icons, dark mode, and your Hyprland config.

## Install (Arch Linux - Original)

> The original Arch Linux installation method by Sn3akyy1

Lucid needs **Arch Linux** and **Hyprland 0.55 or newer** (the installer brings Hyprland if it is missing), and installs to `~/.config/quickshell`:

```bash
git clone https://github.com/Sn3akyy1/lucid.git
cd lucid
./install.sh
```

In a Wayland session that opens the installer in a window, with a tour of Lucid playing while it works: pick what comes with it with switches, enter your password once, and answer anything it asks with buttons. **Start Lucid** at the end puts the new binds live and starts the shell. Without a Wayland session, with any option on the command line, or with `--terminal`, it runs in the terminal instead. Set a wallpaper from **Settings → General** on first run; that is what your colours come from.

**What the installer does**

1. **Checks your system** and refuses to start anything it cannot finish, rather than leaving you half-installed.
2. **Installs dependencies** through `paru` or `yay` when there is one, `pacman` otherwise. It lists everything and asks first; say no and it carries on, naming the features that won't work. This includes the apps the dock ships pinned, several GB and mostly from the AUR (`--no-apps` skips them).
3. **Copies the shell** to `~/.config/quickshell`, moving an existing one to `~/.config/quickshell.backup-<timestamp>` first, and carries your settings, pins, reminders and keys forward. Lumen and Lens come with it: Lumen opens folders, `SUPER`+`E` and every app's open and save dialog, and Lens opens pictures.
4. **Sets up Hyprland:** `hyprland.lua` and its modules, the keybinds, window and layer rules, blur, animations and an autostart. A config of your own is backed up and you are asked first (`--no-hypr` keeps it untouched, and it still gets the one module Lumen's dialogs need). On a re-run every module is checked against the one in place: new and updated ones are named, and so is one you edited, with your version in the backup.
5. **Sets up theming:** the palettes, the wallpaper hook and the matugen templates. An existing `matugen/config.toml` is appended to, never replaced.
6. **Applies the look:** kitty's colours, opacity and fish, the starship prompt, a fastfetch config (only where you have none), the VSCodium theme, and GTK as `adw-gtk3-dark` with the FairyWren icons, in `gsettings` and both `settings.ini`. `--no-look` skips it.
7. **Builds the tilting cursor**, a Hyprland plugin compiled against your own Hyprland and rebuilt by itself after an update (`--no-plugins` skips it).
8. **Offers the login screen** when SDDM is there, or to make SDDM the login screen, and **pins the dock** with the apps you actually have.

**Installer options**

| Flag | What it does |
|------|--------------|
| `--no-theming` | Skip the palette layer; leave `~/.config/lucid` and `~/.config/matugen` untouched |
| `--no-look` | Don't touch kitty.conf, starship.toml, fastfetch or VSCode settings |
| `--no-hypr` | Keep your Hyprland config; Lucid's binds, window rules and blur are not installed |
| `--no-apps` | Don't install the apps the dock ships pinned (Zen, VSCodium, Spotify, Steam, ...) |
| `--no-wallpapers` | Don't copy the bundled wallpapers to `~/Pictures/wallpapers` |
| `--with-hypr` | Reinstall Lucid's Hyprland config even when one is already in place |
| `--no-plugins` | Don't build the tilting-cursor Hyprland plugin (hypr-dynamic-cursors) |
| `--no-sddm` | Don't install the login screen theme |
| `--login-screen` | Make Lucid's theme the one the login screen shows (Current=lucid in /etc/sddm.conf, backed up first), and offer to make SDDM the login screen when it is not |
| `--skip-deps` | Never installs packages, only reports what is missing |
| `-y, --yes` | Accepts every prompt |
| `--gui` | The installer window, its switches set from the other options given. The default in a Wayland session |
| `--terminal` | Stays in the terminal |

### Updating

From v1.21 on, **Settings → About** has an **Update** button whenever a new release is out: a warning, your password once, then a pop-up with a progress bar that also asks anything the installer would ask in a terminal. It runs that release's own installer and offers to restart Lucid at the end.

By hand it is the same as installing:

```bash
git pull
./install.sh
```

**How the update check works, and older versions**

Once a day Lucid asks GitHub's public API for the newest release, a plain `curl` for `api.github.com/repos/Sn3akyy1/lucid/releases/latest` that carries nothing about you, and posts one notification per version. *Settings → About* shows what it found and turns it off.

```bash
qs ipc call updates status   # what it knows
qs ipc call updates check    # ask now
qs ipc call updates update   # install the new release (warning first)
```

Older versions stay on the [releases page](https://github.com/Sn3akyy1/lucid/releases) and as tags: `git clone --branch v1.20.1 https://github.com/Sn3akyy1/lucid.git`.

### Uninstall

```bash
./uninstall.sh
```

It moves `~/.config/quickshell` aside rather than deleting it, so your settings survive, and leaves the packages alone. The installer notes how things stood before it first changed them, and the uninstaller offers to put those back: the login screen, the GTK theme, icons and dark mode, and your own Hyprland config (or Hyprland's default). It ends by naming the desktop to log back into, and lists what else it left in place, each with a timestamped backup beside it.

## What's in it

Every surface is themed from the same palette and moves the same way. Click a part to open it.

### The bar

**Islands, notches or one full strip, along the top or the bottom**

Eleven modules, each a pill that opens into a panel: **Workspaces**, **Media**, **Tray**, **Clock**, **Notifications**, **System**, **Privacy**, **Power**, the **window title**, **Start** and **Apps**. Three shapes: **islands** (floating pills), **notches** (flush with the edge, blending into it) and the **full bar** (one strip across the screen, hanging into its corners). *Position* puts it on the top or the bottom edge, and it slides over to the new one.

- **Panels open as one shape with the bar.** On a full bar and with notches an open panel grows out of the bar with no seam, panels side by side merge, and a module at either end can meet the screen's side and curve into it.
- **Joins.** In edit mode the link between two neighbours joins them into one island or one notch, and a join holds across a module that has emptied out.
- **Workspaces** with live window previews, a run of dots per display, and the scratchpad's apps as glyphs while it is open.
- **Media** as a turning disc, a still cover, bars, a progress pill or with previous, play and next; its panel side by side, with a large cover, as a turning record, over the blurred cover, or mini. Lyrics are a click away.
- **Tray**, rebuilt: each app in a slot of its own, or three stacked with a count. A click opens the tray, where each app is a row with its real name and its menu opens right in the row.
- **Clock** with the date, the time on an accent chip, and behind it today, the month with reminders, timers and a pomodoro, a stopwatch and world clocks.
- **System**: whichever of Wi-Fi, Bluetooth, the volume and its level, the microphone and the battery you pick, opening onto the control centre.
- **Start** opens the launcher, drawn as the dock's launcher button, Lucid's mark, your distro's logo, your picture or the word Start. **Apps** puts the dock's apps on the bar, with dots, names, menus and drag to reorder.
- **On the bottom edge** the dock steps aside, and on a full bar the launcher rises out of the bar itself, one piece of glass with it.
- *Open on hover*, *Auto-hide*, a bar on every display, and **Content size**, which scales what is in the bar from 80 to 140% without changing its height.

### Control centre

**Quick settings on a grid you lay out yourself**

The System pill opens the control centre: brightness and volume with their devices behind them, Wi-Fi and Bluetooth with full panels, tiles, what is playing, and gauges for the CPU, memory, disk and battery. Untouched it is one column; the pencil opens its editor, lifted off the bar to the middle of the display. Drag blocks in from the library on the left (sliders lying or standing, big tiles and small ones, media, gauges, the weather, the network, power profiles and what is up next), stretch them by any edge, and pick each one's look on the right, or start from a layout. Undo, a right-click menu, keys for everything, and tiles of your own that run your commands. `qs ipc call controlcentre toggle` opens it from a keybind.

### Dock and launcher

**A dock that grows into the launcher, with eight modes in one field**

A floating toolbar with your pinned apps and running windows, drag to reorder, optional magnification, and auto-hide that can be *Dynamic*: tucked away only while a window is in the way. Three styles: **island**, **notch** (with edge blends) and **split**, the launcher, the pins and the running apps as three islands that fuse when the launcher opens and spring apart again. Pull a pin up onto the desktop for a shortcut there. With the dock hidden the launcher opens as a notch from the bottom edge.

The launcher is one search field over eight modes, each reachable by a pill, `Ctrl` and its number, `Tab`, or a prefix:

| Mode | Prefix | What it does |
|------|--------|--------------|
| Apps | | Fuzzy search over your apps, their own actions and open windows; `vsc` finds Visual Studio Code |
| Commands | `>` | The shell's commands, power actions included |
| Emoji | `:` | The emoji picker's list; Return copies one |
| Web | `?` | Searches your engine, or opens what you typed if it is an address |
| Run | `$` | Runs a command, in the background or in a terminal that stays open |
| Theme | `>theme` | Switches palettes |
| Wallpaper | `>wallpaper` | Your wallpapers as a strip, pills, tiles or a bento grid, live ones beside them |
| Clipboard | `>clip` | What you copied, images included |

Type a sum for a calculator. Wallpapers change with a transition you pick (fade, wipe, wave, grow and the rest of what `awww` does), and **live wallpapers** play videos behind the desktop, holding still under a fullscreen window.

### Desktop widgets

**Twenty-five kinds, close to ninety looks, placed on the wallpaper**

Open the widget panel (edit mode, the desktop's right-click menu or the launcher's Widgets pill) and drag a widget out, or click it to drop it in the first free spot. Each one has a sheet with every look drawn live, its colour, size and own options, and snaps to the edges, the centre lines and the others.

| Widget | Looks |
|--------|-------|
| Clock | Digital, stacked, analog, inside an expressive shape, minimal, world clocks, a band across a round face, a scalloped dial, or the hour over the minute as a poster on the bare wallpaper |
| Calendar | The month, this week, today, or your next reminders |
| Progress | How much of the day, week, month and year has gone, as a wavy ring, bars or dots |
| System | Rings, meters, a graph, tiles or network throughput |
| Quick toggles | Round switches that turn into shapes, a pill of buttons, or Quick Settings tiles |
| Battery | A ring, a cell, full detail, or every wireless device that reports a charge |
| Media | Eight looks, from an artwork card to a cover cut to a shape that morphs with every track |
| Lyrics | Word by word, karaoke, or the whole song scrolling by |
| Visualiser | Bars, mirrored bands or a wave, sized by dragging any edge |
| Weather and Sun | Now, a forecast, a curve of the next hours, sunrise and sunset |
| Notes and To-do | A sticky note, a ruled sheet, one line; a checklist or just the next thing |
| Timer | Countdown, pomodoro or stopwatch |
| At a Glance | The date, the weather and the one thing worth knowing now |
| And more | Photo, Fetch, Thermals, Network, Games, Shortcuts, Search, GitHub, Palette, Phone |

### Desktop icons

**Your Desktop folder on the wallpaper, the way a real desktop has it**

Turned on in **Settings → General → Desktop icons**. Icons from your icon theme (or Lucid's own), thumbnails, the Trash and your drives; click, Ctrl- or Shift-click or draw a box, drag into folders, the Trash, a drive or another app. Right-click for Cut, Copy, Rename and Delete along the top, *Open With*, Quick Look (Space), *Get Info*, Compress and Extract, *Send To* (folders and phones), tags and more; right-click the desktop for *New Item*, *View* and *Arrange By*. Everything can be undone, and every key can be changed on the Keybinds page. Widgets keep their space: icons step aside together and come back after.

### Edit mode

**Arrange the bar, the dock and the widgets where they stand**

Pick **Edit Desktop** from the desktop's right-click menu, or right-click any bar module, and the wallpaper shades over. Drag a bar module along the bar, into another group, or down off it; join neighbours into one island; drag the dock's handle up to float it or down into the edge to make it a notch. Right-click a module or the dock for a sheet of its options beside it. The toolbar opens the bar, dock, widgets and wallpaper; **Undo** (Ctrl+Z) and **Revert** take changes back, and **Done** or Escape leaves.

### Lumen

**A file manager of Lucid's own, and every app's file dialog**

`SUPER`+`E`, the dock or any folder opens it, and every app's *Open* and *Save* dialog is a Lumen window, with filters and an overwrite check. Tabs you can pin, colour and drag out into a window of their own; bookmarks with names and colours (Ctrl+D); Recent, Trash and your drives; a grid or a list from 24 to 256 pixels and a preview pane. **Network drives**: *Connect to server* (Ctrl+K) opens `smb://`, `sftp://`, `ftp://` or a Windows `\\server\share`, signs in as a user or a guest with the password in your keyring, and shows the computers nearby. Copies and moves run in the background, and Lumen waits for them before it quits.

### Lens

**Pictures and videos, with an editor that never loses the original**

Open a picture and its whole folder comes along: arrow keys, swipes and a filmstrip, *All pictures* (G) to search the folder, zoom and pan with a map. *Edit* (E) crops, turns, straightens, adjusts light and colour or applies one of twelve looks; *Draw* (D) adds pens, arrows, shapes, words and pixelation. Saving over a picture keeps its original for good, to bring back whenever you like. Videos play in place with a waving time line, speed, frames to save and *Trim*. Details, slideshow, full screen, and sending to your phone.

### LucidShot

**Screenshots, recordings, text and colours from one toolbar**

Print freezes the screen under a toolbar: **Screenshot**, **Record**, **Text** or **Colour**, of a region, a window or the whole screen. A magnifier, edges that snap to windows, Shift for a square, Space to move. The capture flies into a card to open in Lens, mark up, pin over your windows, read the text off or drag into an app. *Text* reads the words in any part of the screen (tesseract, emoji and QR codes included) and pastes paragraphs as paragraphs; *Colour* copies HEX, RGB or HSL and collects palettes; *Record* takes what is playing and the microphone, with a countdown, a pill in the bar, and a GIF from the card.

### Music

**Lyrics, covers, song identification and a visualiser**

The media panel's **Lyrics** page scrolls with the song: the line being sung springs up and fills with colour letter by letter, and a click on a line seeks there. The **Lyrics widget** sings along on the desktop word by word, as karaoke, or as the whole song scrolling by. Words come from lrclib.net, looked up only while something shows them and kept on disk. **Identify** names the song playing around you (`songrec`), and **cava** draws the visualiser, resting while nothing plays.

### Lock, login and session

**A lock screen, a matching login screen, and the session screen**

- **Lock screen**: a real session lock checked through PAM, laid out your way: six styles to start from (one made for music) and widgets you place in a full-screen editor, such as the clock, the weather, battery, network and Bluetooth, what is playing, notifications and the power buttons. It counts your tries against faillock, warns about Caps Lock, plays a live wallpaper behind its blur, and takes a fingerprint (with `fprintd`) as well as the password.
- **Always-on display**: when the idle settings turn the screen off, it dozes instead, over the lock or the desktop: the lock screen's clock, the date, the weather, the battery, the next alarm, who wrote to you and what is playing, dim on true black. The backlight sinks with it, everything shifts a few pixels a minute against burn-in, and any key or a nudge of the mouse brings the screen straight back. One switch under *Settings → Idle* puts the dark screen back. Your own hypridle can call `qs ipc call aod idle` in its screen-off step (it answers `true` when it dozed).
- **Login screen**: the lock ported to SDDM, painted from the shell's own colours, each account with its own wallpaper and palette, live wallpapers included, and fingerprint login if you want it.
- **Session screen** (`SUPER`+`Esc`): lock, sleep, log out, restart and shut down on expressive shapes; the ones that cost you work ask twice.
- **Authentication**: Lucid is the session's polkit agent, so every administrator prompt comes up in its own dialog.

### Notifications, OSD and sounds

**Grouped notifications, a notch OSD, toasts and Lucid's own sounds**

Notifications are grouped by app with inline reply and progress bars, the newest growing out of the bell; do-not-disturb has quiet hours and a rule for fullscreen windows. The **OSD** shows volume, brightness, the microphone, Caps Lock and Num Lock as a card or as a notch rising out of the bottom edge, and with the dock a notch too, the dock itself turns into it. **Toasts** say small things under the bar, and any script can raise one (`qs ipc call -- toast show game "Game Mode On"`). **Sounds**: eight notification sounds and the system's own, synthesised for Lucid, each with a switch.

### Settings

**The whole desktop, without a config file**

A searchable app (`Ctrl+F`, or just type) with a page for every part of the system, a reset arrow on anything you changed, and a What's new sheet after each update. Among the pages:

- **General** with *Interface size* (75 to 125%), *Corner rounding* and *Motion*
- **Bar**, **Dock**, **Launcher**, **Widgets** and **Workspaces**
- **Theme**, **Colours**, **Palettes** and **Glass**
- **Windows** (gaps, borders, corners, shadows, tiling, focus) and **Input** (layouts, repeat, mouse, touchpad, swipes), live through Hyprland
- **Displays**: resolution, refresh, scale, rotation, arrangement and mirroring
- **Network**, **Bluetooth** (files both ways) and **Phone**, a full KDE Connect client with files, notifications, a media remote and a touchpad
- **Sound**, every device, socket and profile, a slider per app, and outputs played together
- **Notifications**, **Idle** (hypridle with sliders), **Storage** (what fills the disk, as a map), **Date & Time** (location, weather, units, time zone)
- **Environment**: cursor, icons, GTK and Qt themes and fonts, set everywhere at once, Lucid's own pointer included
- **Startup**: apps at login, system autostart and environment variables
- **Language**: the shell in another language (Spanish, Russian, Turkish and German come with it), and adding, importing or exporting a translation as a `.json` file
- **Keybinds**, **Users and Accounts**, **Screenshots**, **About** and **About System**, populated from the machine itself

### Special workspaces

**Scratchpads for music, chats, to-dos and the system monitor**

| Keys | Workspace | Opens |
|------|-----------|-------|
| `SUPER` + `SHIFT` + `S` | Scratchpad | Somewhere to park windows |
| `SUPER` + `SHIFT` + `M` | Music | Spotify, Feishin, Cider, YouTube Music, TIDAL… |
| `SUPER` + `SHIFT` + `D` | Comms | Discord, Vesktop, Telegram, Signal, Element, Slack… |
| `SUPER` + `SHIFT` + `R` | To-do | Todoist, Planify, Errands, Obsidian… |
| `CTRL` + `SHIFT` + `Esc` | System | btop, Mission Center, Resources… |

### Theming

**One palette from your wallpaper, light or dark**

Lucid uses [matugen](https://github.com/matugen/matugen) (Material You colour extraction) to generate a full palette from your wallpaper. That palette drives everything: the shell, GTK, Qt, kitty, starship, fastfetch, VSCode, Spotify, Firefox/Zen, and more.

- **Light/dark** — one switch, instant
- **Contrast** — low, medium, high
- **Saturation** — muted to vivid
- **Hue shift** — rotate the palette
- **Custom palettes** — import from a URL or create your own

### Look and motion

**One design language everywhere**

- **Icons of Lucid's own** — Material 3 Expressive, coloured by your palette
- **A pointer of Lucid's own** — tilts as it moves, grows on Ctrl-tap to find it
- **Sounds of its own** — eight notification sounds, synthesised for Lucid
- **Motion on springs** — every animation uses spring physics, consistent feel
- **Google Sans Flex, built in** — the font loads from the shell, no system install needed
- **Glass** — configurable blur, opacity, noise, tint; a slider in Settings

### Keybinds

**All the default binds, editable in Settings**

| Keys | Action |
|------|--------|
| `SUPER` + `Return` | Terminal (kitty) |
| `SUPER` + `E` | File manager (Lumen) |
| `SUPER` + `D` | Launcher |
| `SUPER` + `SHIFT` + `D` | Launcher (commands mode) |
| `SUPER` + `Q` | Close window |
| `SUPER` + `SHIFT` + `Q` | Kill window |
| `SUPER` + `F` | Fullscreen |
| `SUPER` + `SHIFT` + `F` | Float window |
| `SUPER` + `V` | Float + size to 1366×768 centered |
| `SUPER` + `SHIFT` + `S` | Scratchpad |
| `SUPER` + `SHIFT` + `M` | Music workspace |
| `SUPER` + `SHIFT` + `D` | Comms workspace |
| `SUPER` + `SHIFT` + `R` | To-do workspace |
| `CTRL` + `SHIFT` + `Esc` | System workspace |
| `SUPER` + `1-9` | Workspace 1-9 |
| `SUPER` + `SHIFT` + `1-9` | Move window to workspace 1-9 |
| `SUPER` + `TAB` | Workspace overview |
| `SUPER` + `Esc` | Session screen |
| `Print` | Screenshot region |
| `SHIFT` + `Print` | Screenshot window |
| `CTRL` + `Print` | Screenshot screen |
| `SUPER` + `Print` | Screen recorder |
| `SUPER` + `SHIFT` + `Print` | Colour picker |
| `SUPER` + `CTRL` + `Print` | Text capture |

All binds are editable in **Settings → Keybinds**.

### IPC reference

Lucid exposes a comprehensive IPC API for scripting and integration:

```bash
# Bar
qs ipc call bar toggle
qs ipc call bar set-position top

# Dock
qs ipc call dock toggle
qs ipc call dock set-style island

# Control centre
qs ipc call controlcentre toggle

# Notifications
qs ipc call notif toggle-dnd
qs ipc call toast show "title" "body"

# Theme
qs ipc call theme set "nord"
qs ipc call theme next

# Wallpaper
qs ipc call wallpaper set "~/Pictures/wallpapers/my.jpg"
qs ipc call wallpaper next

# Widgets
qs ipc call widget add clock
qs ipc call widget remove <id>

# System
qs ipc call system reboot
qs ipc call system suspend

# Lucid apps
qs ipc call lumen open
qs ipc call lens open
qs ipc call lucidshot screenshot region
```

See the full reference in the shell's IPC handlers or run `qs ipc call --help` for discoverable commands.

## Credit

**Original Lucid by [Sn3akyy1](https://github.com/Sn3akyy1)** — https://github.com/Sn3akyy1/lucid

**Fedora adaptation by [benedekchess](https://github.com/benedekchess)** — This fork adds Fedora support via dnf, Flatpak, and COPR repositories.

All Lucid code, designs, and assets remain the intellectual property of Sn3akyy1. This adaptation only modifies the installation scripts and documentation for Fedora compatibility.

## License

MIT — see [LICENSE](LICENSE)