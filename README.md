# Crimson Dusk

Navy, cream and red. My Hyprland setup on Arch Linux, with a bar and panels built in Quickshell.

![The desktop](screenshots/01-desktop.png)

![System info, the matrix rain and the file manager](screenshots/02-terminals-and-files.png)

| | |
|---|---|
| ![Firefox, the music player, cava and pipes](screenshots/03-firefox-and-player.png) | ![Firefox new tab](screenshots/04-firefox-new-tab.png) |
| ![Terminal and music player](screenshots/05-music-player.png) | ![System monitor, cava and pipes](screenshots/06-system-monitor.png) |
| ![App launcher](screenshots/07-app-launcher.png) | ![btop](screenshots/08-btop.png) |
| ![Drawing app and calculator](screenshots/09-drawing-and-calculator.png) | |

These are from my own desktop. The download shows the Arch logo instead of the can in the terminal, standard app icons and its own wallpaper.

## Descriptions

- **OS:** Arch Linux
- **Window Manager:** Hyprland
- **Bar, panels, notifications:** Quickshell
- **Launcher:** Quickshell (made for this setup)
- **Terminal:** Ghostty
- **Shell:** fish
- **File Manager:** Thunar
- **Primary Browser:** Firefox
- **Code Editor:** VS Code
- **Music:** Spotify, with cava for the waves
- **Image Viewer:** imv
- **Lock screen:** hyprlock
- **Screenshot Tool:** grim, slurp and hyprpicker
- **Fonts:** JetBrains Mono (terminal, built into Ghostty), Noto Sans (lock screen), Symbols Nerd Font (icons)
- **Policykit:** hyprpolkitagent
- **Wallpaper Utility:** hyprpaper

Firefox, VS Code and Spotify are not installed by `install.sh`.

## What is in it

- **Side bar and panels** (Quickshell): app launcher, Wi-Fi, Bluetooth, volume, battery, power, calendar, system monitor, Spotify player, notifications with a history that survives a restart
- **On-screen keyboard** you can drag, in English, with an emoji page and search
- **Floating windows** you can resize from any edge, one direction at a time
- **Battery steps**: the screen dims at 25%, power saver at 10%, a last warning at 5%
- **Lock screen, terminal and prompt, file manager, pointer** in the same colors
- **Extras**: styles for Firefox, Spotify and VS Code

## Install

For Arch Linux with Hyprland 0.57 or newer (the settings are in Lua). Read `install.sh` first: it is short.

```bash
git clone https://github.com/nikisiim/crimson-dusk-hyprland.git
cd crimson-dusk-hyprland
./install.sh
```

It installs the packages in `packages.txt`, keeps every file it replaces in `~/dots-backup-<date>`, and copies the settings. It does not touch your login screen, boot menu, firewall or services. For settings without packages: `./install.sh files`.

To go back, copy the files from the backup folder over your home folder.

## Change it to fit you

| What | Where |
|---|---|
| Colors of the bar | `~/.config/quickshell/Theme.qml` |
| Screen scale (I use 1.25) | `hl.monitor` in `~/.config/hypr/hyprland.lua`, and `QT_SCALE_FACTOR` at the top of `quickshell/shell.qml` for the bar |
| Keyboard layout | `kb_layout` in `hyprland.lua`; the installer fills in yours |
| Wallpaper | `~/.config/hypr/hyprpaper.conf` and `hyprlock.conf` |
| Lock screen positions | `hyprlock.conf`, made for 1920x1080 |

## The wallpaper I use

The sun and hills in this repository are the default. On my own desktop I use [this one from Wallhaven](https://wallhaven.cc/w/8xjpqo), which the colors come from. It is not included because it is licensed poster art for *The Lord of the Rings: The Return of the King*, and the rights belong to its owners.

To use it, download it from that page and save it as `~/Pictures/Wallpapers/crimson-dusk.jpg`, then log in again. The desktop and the lock screen both use that file.

## Main shortcuts

| Keys | |
|---|---|
| Super + Q / E / B | Terminal / files / Firefox |
| Super + R | App launcher |
| Super + K / I | Calculator / on-screen keyboard |
| Super + C | Close window |
| Super + V | Floating on or off; then drag an edge to resize |
| Super + Shift + V | Floating window back to its first size |
| Super + F | Hide both bars |
| Super + L | Lock |
| Super + M | Log out |
| Print / Shift + Print | Screenshot of the screen / of an area |
| Super + 1…0 | Workspaces; add Shift to move a window there |
| Ctrl + click a link | Open it in Firefox without leaving your window |

## Extras

- **Firefox**: link `extras/firefox/chrome` and `extras/firefox/user.js` into your profile folder (`about:profiles` shows it). `user.js` also slows scrolling and turns off address completion.
- **Spotify** (needs [Spicetify](https://spicetify.app)): copy `extras/spicetify-CrimsonDusk` to `~/.config/spicetify/Themes/CrimsonDusk`, then `spicetify config current_theme CrimsonDusk && spicetify apply`
- **VS Code**: add the colors in `extras/vscode-settings.json` to your settings
- **Terminal toys** (`donut`, `weather`, `aquarium`, `solitaire`…) are fish functions. All except `donut` need their program installed first.

## Credits

- Pointer: [Bibata](https://github.com/ful1e5/Bibata_Cursor) by ful1e5, recolored, GPL-3.0
- Folder icons: [Adwaita](https://gitlab.gnome.org/GNOME/adwaita-icon-theme) by the GNOME Project, recolored, CC BY-SA 3.0
- Can photo in the screenshots: [TurnOnTheNight on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Monster_Energy_Zero_Ultra_(China_Version)_330ml_20260628130320.jpg), CC0
- Built with help from Claude

Everything else, the wallpaper included, is under the MIT license.
