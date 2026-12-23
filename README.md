# NixOS Desktop Setup Checklist

> **Architecture & Rules:** See [docs/implementation-plan.md](docs/implementation-plan.md) for the full modular architecture, domain separation rules, and step-by-step SOPs (adding/removing apps, swapping compositors, adding hosts).

## Modular Repository Layout
- `flake.nix` — Flake inputs, overlays, host entrypoints (`myLib.mkSystem`), and formatter (`nixfmt`).
- `lib/` — `scanModules` auto-discovery and `mkSystem` builder.
- `overlays/` — Custom package overlays (`hyprcapture`, `wallr`).
- `hosts/` — Machine-specific hardware and profile wiring (`common/`, `nixos/`).
- `profiles/` — Composable option presets (`nixos/workstation.nix`, `home/{base,dev,desktop-hyprland,apps-daily}.nix`).
- `modules/nixos/{core,hardware,desktop}/` — Option-gated OS-level modules (`my.nixos.*`).
- `modules/home/{core,shell,dev,desktop/{compositors,shell,theme},apps}/` — Option-gated user modules (`my.home.*`) with co-located Matugen theme targets and systemd watchers.

## Core system
- [x] NixOS + flakes
- [x] Git-managed configuration
- [x] GitHub remote
- [x] Home Manager
- [x] systemd-boot
- [x] NetworkManager
- [x] SSH
- [ ] Firewall

## Hyprland / Wayland
- [x] Hyprland
- [x] Wayland
- [x] XWayland
- [x] UWSM
- [x] greetd
- [x] ReGreet
- [x] Hyprland configuration / keybindings
- [x] hyprpolkitagent
- [x] XDG desktop portals
- [x] wl-clipboard
- [x] Mako notifications
- [x] Qt Wayland integration

## Desktop utilities
- [x] Waybar
- [x] hyprlauncher
- [x] hyprpaper
- [x] FileManager: yazi + nemo(gui)
- [x] ghostty(default), Kitty
- [x] Firefox

## Session / usability
- [x] hyprlock
- [x] hypridle
- [x] Screenshot + screen-recording utility 
- [x] Clipboard workflow
- [x] MIME / default applications
- [x] Fonts
- [x] hyprCursor

## Shell / development
- [ ] Zsh
- [x] fastfetch
- [x] Neovim
- [ ] Shell aliases / environment
- [ ] CLI utilities
- [x] Git SSH authentication
- [x] Git commit signing

## Polish
- [ ] Waybar styling
- [x] Hyprland animations / gaps / borders
- [x] Wallpaper
- [x] Notification styling
- [x] Lock / idle behavior
- [ ] Power management
- [x] Final cleanup / configuration refactor

## Applications
- [x] Obsidian
- [x] ObsStudio
- [x] antigravity-cli

## Issues
- [x] Cursor is not visible in screen-sharing

## Modal Keybindings (LazyVim-Style)

All window-management keybindings use a **tap-and-release** modal flow powered by `keyd` (`Win` tap → virtual `F13`/`XF86Tools`) and Hyprland Lua submaps, with `catchall` swallowing unmapped keys so they never leak into apps.

- **Default (Typing):** Normal typing in apps.
- **Tap `Win`:** Enter `NORMAL` mode (`Esc` / `CapsLock` or tap `Win` again to exit).

### `NORMAL` Mode (Tap `Win`)
| Key | Action |
| :--- | :--- |
| `h` / `j` / `k` / `l` | Focus window (monocle-aware cycling on `h` / `l`) |
| `Shift+h` / `Shift+l`, `,` / `.` | Previous / next workspace |
| `1..9`, `0` | Jump to workspace 1–10 |
| `d` | Close active window |
| `v` | Toggle floating |
| `f` | Toggle fullscreen |
| `p` | Toggle pseudo-tiling |
| `s` | Toggle scratchpad (`special:magic`) |
| `Tab` | Cycle workspace layout (`dwindle` → `master` → `scrolling` → `monocle`) |
| `Shift+Tab` | Toggle `scrolling` direction & per-axis size (`right` 50% ↔ `down` 85%) |
| `r` | Cycle focused `scrolling` window size (`50%` → `85%` → `100%`) |
| `Shift+r` | Cycle **all** `scrolling` windows size (`50%` → `85%` → `100%`) |
| `Space` | Enter `LEADER` mode |
| `w` | Enter `WINDOW` mode |
| `Esc` / `Win` | Exit to typing mode |

### `LEADER` Mode (`Win` → `Space`)
App launches stay in `LEADER` so you can open multiple apps in a row; interactive overlays (`Space`, `c`/`Shift+c`, `m`/`Shift+m`, `r`/`Shift+r`, `l`) auto-exit to typing.

| Key | Action |
| :--- | :--- |
| `Space` | App launcher (`hyprlauncher`, auto-exits) |
| `t` / `Return` | Terminal (`ghostty`) |
| `e` | File manager (`nemo`) |
| `b` | Browser (`brave`) |
| `m` / `Shift+m` | Screenshot editor / fullscreen capture (HyprCapture, auto-exits) |
| `r` / `Shift+r` | Toggle screen recording / fullscreen recording (HyprCapture, auto-exits) |
| `c` / `Shift+c` / `Shift+w` | Wallpaper & Matugen picker (`--static`/`--live` auto-exit, `--random` stays) |
| `l` | Lock screen (`hyprlock`, auto-exits) |
| `w` | Switch to `WINDOW` mode |
| `BackSpace` | Back to `NORMAL` mode |
| `Esc` / `Win` | Exit to typing mode |

### `WINDOW` Mode (`Win` → `w`, or `Win` → `Space` → `w`)
| Key | Action |
| :--- | :--- |
| `h` / `j` / `k` / `l` | Move active window |
| `Shift+h` / `Shift+j` / `Shift+k` / `Shift+l` | Resize active window (repeating) |
| `1..9`, `0` | Move active window to workspace 1–10 |
| `,` / `.` | Move active window to previous / next workspace |
| `s` | Toggle dwindle split |
| `f` | Toggle floating |
| `m` | Move window to scratchpad (`special:magic`) |
| `d` | Close active window |
| `BackSpace` | Back to `NORMAL` mode |
| `Esc` / `Win` | Exit to typing mode |

### Global Mouse & Hardware Keys (Active in All Modes)
- `Win + Scroll` — previous / next workspace
- `Win + LMB / RMB` — drag / resize window
- `Print` / `Shift+Print` / `Alt+Print` — HyprCapture editor / fullscreen / recording
- `XF86Audio*` / `XF86MonBrightness*` — volume, mute, media playback, brightness

