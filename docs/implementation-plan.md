# Modular NixOS & Linux Desktop Architecture Plan (`feat/ai_bloat` Refactor)

## Goal Description

Your `feat/ai_bloat` branch currently provides a working Hyprland + UWSM + Matugen + Nixvim + Home Manager desktop, but all NixOS and Home Manager concerns are flattened at the repository root and tightly coupled together. Swapping Hyprland for another Wayland compositor (such as MangoWC, Niri, or Sway) or cleanly removing an application (such as `ghostty`, `mako`, `waybar`, `nemo`, or `hyprlauncher`) currently requires editing multiple files (`configuration.nix`, `home.nix`, `theme/default.nix`, `hyprland/keybinds.lua`, `waybar/default.nix`, `hypridle/default.nix`) and manually pruning orphaned Matugen templates, activation seeds, and systemd path watchers.

This plan:
1. **Benchmarks well-known modular NixOS repositories** and selects the strongest architectural patterns from each.
2. **Audits the current `feat/ai_bloat` codebase** to document every coupling, duplication, and boundary violation found.
3. **Defines a layered, option-driven target architecture** with strict isolation between OS core, hardware, compositor, desktop shell, CLI/terminal environment, theming engine, and user applications.
4. **Establishes concrete rules and step-by-step processes (SOPs)** for writing modules, adding apps, swapping compositors, and removing components cleanly.
5. **Provides a file-by-file migration plan and verification strategy** before any code is modified.

---

## 1. Benchmark of Known Modular NixOS Repositories & What to Adopt

| Repository / Pattern | Core Philosophy | Strengths | Trade-offs / Weaknesses | What We Adopt |
| :--- | :--- | :--- | :--- | :--- |
| **`Misterio77/nix-starter-configs`** & **`Misterio77/Foundry`** | Layered `hosts/` + `modules/{nixos,home}` + `overlays/` | Crystal-clear entry point, strict `inputs.*.follows` hygiene, clean separation between machine hardware (`hosts/`) and reusable modules (`modules/`). | Standard template uses direct `imports` without option gates unless you add them yourself. | Top-level `hosts/`, `modules/nixos/`, `modules/home/`, `overlays/`, and `lib/` layout + `follows` discipline. |
| **`NotAShelf/nyx`** | Option-driven NixOS + Home Manager monorepo (`modules.system.*` / `modules.usrEnv.*`) | Every feature is gated behind `mkEnableOption` / `mkIf`; clean separation between `core`, `roles`, `hardware`, `desktop`, and `programs`; custom `lib` helpers. | Very large surface area with heavy abstractions for single-machine users. | **Every module is an option-gated unit** (`enable = mkEnableOption ...`) + **roles/profiles** that compose options cleanly. |
| **`fufexan/dotfiles`** | Wayland/Hyprland-first modular desktop | Clean isolation of compositor stack (`hyprland`, `uwsm`, portals) vs desktop shell (`waybar`, `mako`/dunst, lock/idle) vs user programs. | Slightly NixOS-centric around Hyprland defaults if switching WMs often. | **Compositor vs Desktop Shell split**: WM-specific config stays inside `compositors/<name>/`, while bar/notifications/idle adapt via shared options. |
| **`EmergentMind/nix-config`** | Multi-host, security- & role-oriented layout (`hosts/common`, `modules/`, `home/`) | Clear separation of `common` baseline vs host overrides vs user home profiles; consistent module boilerplate. | Less focus on dynamic theming across apps. | `hosts/common` baseline + `hosts/<hostname>` hardware/host composition. |
| **`flake-parts` + Dendritic (`import-tree`, `vic/vix`, `keanuk/nix-config`)** | Every file is a `flake-parts` module auto-discovered via `import-tree` | Zero manual `imports = [ ... ]` maintenance; easy `formatter`/`checks` outputs in `flake.nix`. | Blurs the physical distinction between NixOS, Home Manager, and Desktop layers unless disciplined. | **Auto-import helper in `lib/`** (for module directories) + optional `flake.nix` `formatter`/`checks` outputs, while **keeping explicit `nixos` vs `home` directory boundaries**. |
| **`denful/den` & `flake-aspects`** | Aspect-oriented cross-class configuration (`<aspect>.nixos` + `<aspect>.homeManager`) | Solves cross-cutting features (e.g., an app needing both OS service + HM config + theme template) in one place. | High framework magic and steeper learning curve when debugging `nix eval`. | **Capability Registration Pattern (in plain Nix)**: apps declare their own Matugen template/seed/watcher via `my.home.theme.matugen.targets.<name>` instead of a central god-file knowing every app. |
| **`Snowfall Lib`** | Rigid convention-over-configuration directory scanner | Fast initial scaffolding if you follow its exact naming rules. | High framework lock-in; awkward for custom sub-hierarchies like `desktop/shell` vs `apps/`. | **Rejected** — plain Nix module system + a tiny `lib/` helper gives equal convenience with zero lock-in. |

---

## 2. Audit of Current `feat/ai_bloat` Repository (Everything Found Wrong)

Based on reading every Nix, Lua, and template file currently on `feat/ai_bloat`:

### 2.1 Structural & Hierarchy Flaws
1. **Flat root directory**: `configuration.nix`, `hardware-configuration.nix`, `home.nix`, `hyprland/`, `hypridle/`, `hyprlock/`, `hyprpolkitagent/`, `mako/`, `waybar/`, `nixvim/`, and `theme/` all sit directly at the repo root with no domain grouping (`hosts/`, `modules/nixos/`, `modules/home/`, `profiles/`).
2. **Monolithic `configuration.nix` (209 lines) and `home.nix` (250 lines)**:
   - `configuration.nix` mixes bootloader, NetworkManager, timezone/locale, `services.keyd`, `nix.settings`, user declaration, `programs.hyprland` + UWSM, `programs.gpu-screen-recorder`, `programs.firefox`, `programs.brave`, `greetd`/`regreet`, PipeWire, Bluetooth/Blueman, `udisks2`/`gvfs`/`tumbler`, `kitty`, fonts, and `openssh` in one file.
   - `home.nix` mixes user identity, GUI apps (`nemo-with-extensions`, `obsidian`, `obs-studio`), CLI packages (`unzip`, `zip`, `p7zip`, `bluetui`, `wl-clipboard`, `antigravity-cli`), `ghostty`, `nixvim`, GTK/Qt theming, `git`, `ssh`, `yazi`, cursor theme, `hyprlauncher`, `xdg.mimeApps`, `bash`, `udiskie`, and systemd theme watchers (`ghostty-theme`, `hyprlauncher-theme`).
3. **No `enable` option gates anywhere**: Importing `./waybar`, `./mako`, `./hyprland`, `./hyprlock`, `./hypridle`, `./hyprpolkitagent`, or `./theme` in `home.nix` unconditionally enables them. You cannot disable or swap a component cleanly via declarative configuration.
4. **Hardcoded host/user/overlays in `flake.nix`**:
   - Host `nixos`, `system = "x86_64-linux"`, user `lakshay`, and inline `nixpkgs.overlays` (`hyprcapture`, `wallr`) are baked directly into `flake.nix`.
   - No `formatter` or `checks` flake outputs exist, even though `nixvim/default.nix` installs `nixfmt` and `stylua`.

### 2.2 Tight Coupling Blocking Compositor Swaps & App Removal
5. **Hyprland assumptions leak into 5 separate places**:
   - `configuration.nix`: `services.keyd` remaps `leftmeta`/`rightmeta` to `overload(meta, f13)` specifically to feed `hyprland/keybinds.lua` (`XF86Tools` / `F13`).
   - `configuration.nix`: `programs.hyprland` (`withUWSM = true`, `xwayland.enable = true`) is hardcoded at system level while the user config lives in `hyprland/default.nix`.
   - `waybar/default.nix`: unconditionally uses `"hyprland/workspaces"`, `"hyprland/submap"`, and `"hyprland/window"`.
   - `hypridle/default.nix`: hardcodes `pidof hyprlock || hyprlock` and `hyprctl dispatch dpms off/on`.
   - `theme/default.nix`: hardcodes `hyprland` and `hyprtoolkit` templates and seeds `hyprland.lua`.
6. **Hardcoded concrete apps across modules**:
   - `hyprland/keybinds.lua` hardcodes `terminal = "ghostty"`, `fileManager = "nemo"`, `menu = "hyprlauncher"`, `browser = "brave"`, plus `"wallpaper-picker"` and `"hyprlock"`. Removing any of those apps leaves dead keybindings.
   - `home.nix` hardcodes `brave-browser.desktop` and `nemo.desktop` in `xdg.mimeApps`.
7. **`theme/default.nix` (499 lines) is a god-module with scattered side effects**:
   - `theme/default.nix` owns: `matugen` config + all 9 app templates, `wallr` config + `systemd.user.services.wallr`, `programs.rofi.enable = true` + `rofi/wallpaper.rasi`, `wallpaper-picker` script, AND `home.activation.initMatugenCache` seeding defaults for 9 apps.
   - Meanwhile, the **reload watchers** for those generated theme files are scattered across 4 different files: `home.nix` (`ghostty-theme`, `hyprlauncher-theme`), `hyprland/default.nix` (`hyprland-theme`), `waybar/default.nix` (`waybar-theme`), and `mako/default.nix` (`mako-theme`).
   - Deleting `ghostty` or `mako` leaves dead Matugen templates and dead fallback seeds inside `theme/default.nix`.
8. **Split ownership & inconsistencies**:
   - **Browsers & Terminals split across NixOS and HM**: `programs.firefox.enable` and `programs.brave.enable` and `pkgs.kitty` live in `configuration.nix`, while `programs.ghostty` lives in `home.nix`.
   - **Duplicate package**: `pkgs.tree` appears in both `users.users.lakshay.packages` and `environment.systemPackages`.
   - **Repeated hardcoded font name**: `"BigBlueTermPlus Nerd Font Mono"` / `"BigBlueTermPlus Nerd Font"` is duplicated in 5 places (`configuration.nix`, `home.nix`, `waybar/default.nix`, `theme/default.nix`, `theme/templates/hyprtoolkit.conf`).
   - **Mako unit override**: `mako/default.nix` manually defines `systemd.user.services.mako` alongside `services.mako.enable = true`.
   - **System-level desktop dependencies have no semantic link**: `udisks2`/`gvfs`/`tumbler` (for Nemo) and `gpu-screen-recorder` (for HyprCapture) live unconditionally in `configuration.nix` with no module ownership.

---

## 3. Proposed Modular Architecture & Directory Hierarchy

### 3.1 Conceptual Separation of Concerns (6 Isolated Layers)

```mermaid
flowchart TB
    Flake["flake.nix (Inputs, Overlays, Host Entrypoints, Checks)"]
    Hosts["hosts/nixos/ (Hardware, Boot, User Binding, Profile Selection)"]
    Profiles["profiles/ (Composable Presets: desktop-wayland, hyprland-rice, dev-cli)"]
    
    subgraph NixOS["modules/nixos/ (OS & Privilege Boundary)"]
        N_Core["core/ (nix, locale, users, security, ssh, firewall)"]
        N_HW["hardware/ (audio, bluetooth, graphics, keyd, removable-media)"]
        N_Desk["desktop/ (greetd/regreet, fonts, compositor-sys, screen-recorder)"]
    end

    subgraph Home["modules/home/ (User Space Boundary)"]
        H_Core["core/ (identity, xdg, mime-defaults, session)"]
        H_Shell["shell/ (bash/zsh, cli-tools, git, ssh, yazi, nixvim)"]
        H_Comp["desktop/compositors/ (hyprland/ | future mango/, niri/)"]
        H_DShell["desktop/shell/ (waybar, mako, hyprlauncher, rofi, hyprlock, hypridle, polkit, udiskie)"]
        H_Theme["desktop/theme/ (matugen engine, wallr, wallpaper-picker, gtk/qt/cursor)"]
        H_Apps["apps/ (terminals/, browsers/, media/, productivity/, files/, ai/)"]
    end

    Contracts["Shared Contracts: my.home.desktop.defaults + my.home.theme.matugen.targets"]

    Flake --> Hosts
    Hosts --> Profiles
    Profiles --> NixOS
    Profiles --> Home
    H_Comp -.-> Contracts
    H_DShell -.-> Contracts
    H_Apps -.-> Contracts
    H_Theme -.-> Contracts
```

### 3.2 Complete Target Directory Tree

```text
.
├── flake.nix                          # Minimal: inputs, follows, overlays, mkSystem calls, formatter, checks
├── flake.lock
├── README.md
├── docs/
│   └── implementation-plan.md         # Stored architectural plan & SOP reference
├── lib/
│   └── default.nix                    # Custom helpers: mkSystem, scanModules (auto-discovery)
├── overlays/
│   └── default.nix                    # hyprcapture, wallr, custom package overrides
├── hosts/
│   ├── common/
│   │   └── default.nix                # Shared baseline across all machines
│   └── nixos/
│       ├── default.nix                # Machine config: imports hardware + profiles + enables host modules
│       └── hardware-configuration.nix # Untouched nixos-generate-config output
├── profiles/
│   ├── nixos/
│   │   └── workstation.nix            # Enables OS core + hardware + greetd + chosen compositor system support
│   └── home/
│       ├── base.nix                   # CLI/shell baseline (git, ssh, bash, yazi, nixvim, archives)
│       ├── desktop-hyprland.nix       # Enables compositor=hyprland + desktop shell + theme + defaults
│       └── apps-daily.nix             # Enables user apps (ghostty, brave, obsidian, obs, nemo, antigravity)
├── modules/
│   ├── nixos/
│   │   ├── default.nix                # Auto-imports all subfolders below
│   │   ├── core/
│   │   │   ├── boot.nix               # systemd-boot / EFI
│   │   │   ├── locale.nix             # timeZone, i18n, console
│   │   │   ├── network.nix            # NetworkManager, firewall
│   │   │   ├── nix.nix                # flakes, allowUnfree
│   │   │   ├── security.nix           # sudo, sshd
│   │   │   └── users.nix              # User creation
│   │   ├── hardware/
│   │   │   ├── audio.nix              # PipeWire + ALSA + Pulse
│   │   │   ├── bluetooth.nix          # hardware.bluetooth + blueman
│   │   │   ├── graphics.nix           # hardware.graphics
│   │   │   ├── keyd.nix               # keyd daemon (generic modal trigger option)
│   │   │   └── storage.nix            # udisks2, gvfs, tumbler, exfat/ntfs
│   │   └── desktop/
│   │       ├── display-manager.nix    # greetd + regreet
│   │       ├── fonts.nix              # Nerd fonts + fontconfig defaults
│   │       ├── screen-recorder.nix    # programs.gpu-screen-recorder
│   │       └── compositors/
│   │           └── hyprland.nix       # programs.hyprland + UWSM + xwayland
│   └── home/
│       ├── default.nix                # Auto-imports all subfolders below
│       ├── core/
│       │   ├── identity.nix           # username, homeDirectory, stateVersion
│       │   ├── defaults.nix           # CONTRACT: default terminal, browser, launcher, fileManager, locker, font, compositor
│       │   └── mime.nix               # xdg.mimeApps driven dynamically by enabled apps + defaults
│       ├── shell/                     # CLI / Terminal / Dev environment (WM-agnostic!)
│       │   ├── bash.nix
│       │   ├── cli-tools.nix          # unzip, zip, p7zip, wl-clipboard, libnotify, bluetui
│       │   ├── git.nix
│       │   ├── ssh.nix
│       │   ├── yazi.nix
│       │   └── nixvim/
│       │       ├── default.nix
│       │       ├── config.nix
│       │       └── keymaps.nix
│       ├── desktop/
│       │   ├── compositors/
│       │   │   └── hyprland/
│       │   │       ├── default.nix    # Option-gated HM module + matugen border target + reload service
│       │   │       ├── hyprcapture.lua
│       │   │       ├── input.lua
│       │   │       ├── keybinds.lua   # Imports generated defaults.lua (no hardcoded apps)
│       │   │       ├── look.lua
│       │   │       ├── monitor.lua
│       │   │       └── windows_and_workspaces.lua
│       │   ├── shell/                 # Desktop Shell UI (bars, notifications, launchers, lock/idle)
│       │   │   ├── hypridle.nix       # Uses defaults.locker & compositor DPMS hooks
│       │   │   ├── hyprlauncher.nix   # Registers its own hyprtoolkit matugen target + reload watcher
│       │   │   ├── hyprlock.nix       # Registers its own matugen target + seed
│       │   │   ├── hyprpolkitagent.nix
│       │   │   ├── mako.nix           # Registers its own matugen target + reload watcher
│       │   │   ├── rofi.nix           # Registers its own matugen target + wallpaper.rasi
│       │   │   ├── udiskie.nix
│       │   │   └── waybar.nix         # Adapts modules dynamically to active compositor + matugen watcher
│       │   └── theme/                 # Pure Theme Engine (knows NOTHING about specific apps!)
│       │       ├── default.nix        # Defines my.home.theme.matugen.targets option + renders config.toml + init seeds
│       │       ├── gtk.nix            # GTK + registers gtk.css matugen target
│       │       ├── qt.nix             # Qt5/6 + registers qtct.conf matugen target
│       │       ├── cursor.nix         # home.pointerCursor
│       │       └── wallr.nix          # wallr daemon + wallpaper-picker script
│       └── apps/                      # User Applications (100% isolated, toggleable individually)
│           ├── ai/
│           │   └── antigravity.nix    # antigravity-cli
│           ├── browsers/
│           │   ├── brave.nix
│           │   └── firefox.nix
│           ├── files/
│           │   └── nemo.nix           # nemo-with-extensions + file-roller
│           ├── media/
│           │   └── obs-studio.nix
│           ├── productivity/
│           │   └── obsidian.nix
│           └── terminals/
│               ├── ghostty.nix        # Ghostty + registers its own matugen target & reload watcher
│               └── kitty.nix
```

---

## 4. How Things Should Be Written: Rules, Contracts & Processes (SOPs)

### Rule 1 — Strict Separation of Domains (Where Does a Thing Go?)
| Domain | Belongs Here | Never Put Here |
| :--- | :--- | :--- |
| **`modules/nixos/core`** | Boot, networking, firewall, locale, Nix daemon, users, sudo, SSH daemon | Desktop apps, WM config, fonts, user dotfiles |
| **`modules/nixos/hardware`** | Kernel/driver-backed hardware (`pipewire`, `bluetooth`, `graphics`, `keyd`, `udisks2`) | User GUI launchers or bar applets |
| **`modules/nixos/desktop`** | Login manager (`greetd`), system compositor packages/UWSM/portals, system fonts, SUID wrappers (`gpu-screen-recorder`) | Compositor keybinds, theme colors, user apps |
| **`modules/home/shell`** | CLI shells, terminal tools, `git`, `ssh`, `yazi`, `nixvim` | Anything requiring Wayland or a GUI compositor |
| **`modules/home/desktop/compositors/<wm>`** | Compositor config, WM-specific plugins (`hyprcapture`), WM-specific keybinds & rules | App configs, status bar, notification daemon |
| **`modules/home/desktop/shell`** | Status bar, notification daemon, app launcher, lock screen, idle daemon, polkit agent, tray daemons | Hardcoded references to a single WM without checking `defaults.compositor` |
| **`modules/home/desktop/theme`** | Matugen template compiler, `wallr`, `wallpaper-picker`, GTK/Qt/Cursor base | Hardcoded list of apps! Theme engine only compiles `targets` registered by enabled modules |
| **`modules/home/apps/<cat>/<app>`** | End-user GUI/standalone applications (`ghostty`, `brave`, `obsidian`, `obs-studio`, `nemo`, `antigravity`) | Cross-app logic or compositor rules |

### Rule 2 — The Standard Module Contract
Every file under `modules/nixos/` or `modules/home/` MUST:
1. Never activate anything unconditionally at top-level.
2. Declare an option namespace matching its folder path (`my.nixos.<domain>.<name>.enable` or `my.home.<domain>.<name>.enable`).
3. Wrap all config in `lib.mkIf cfg.enable { ... }`.
4. Co-locate everything that belongs exclusively to that app/component (packages, settings, systemd watchers, Matugen theme target).

### Rule 3 — Standard Operating Procedures (Process for Each Task)

#### Process A: Adding a New User Application
1. Pick the category under `modules/home/apps/<category>/<app>.nix`.
2. Create `<app>.nix` using the Standard Module Contract (`options.my.home.apps.<cat>.<app>.enable` + `mkIf cfg.enable`).
3. If the app needs Matugen colors, declare `my.home.theme.matugen.targets.<app>` and its `systemd.user.{paths,services}.<app>-theme` **inside the same file**.
4. If the app needs OS-level support, create a paired toggle in `modules/nixos/` (never dump it directly in `hosts/nixos/default.nix`).
5. Enable it in `profiles/home/apps-daily.nix` (or host/user override).
6. Run `nix flake check` and `sudo nixos-rebuild test --flake .#nixos`.

#### Process B: Removing an Application Cleanly
1. Set `my.home.apps.<cat>.<app>.enable = false;` in your profile (or delete the line enabling it).
2. If it was set as a provider in `my.home.desktop.defaults`, update that single default line to your replacement.
3. Optionally delete `modules/home/apps/<cat>/<app>.nix` — because of directory auto-discovery and co-located theme targets, **zero other files need to be touched**.

#### Process C: Swapping Hyprland for Another Compositor
1. **System side**: Create `modules/nixos/desktop/compositors/<new-wm>.nix`, disable `my.nixos.desktop.compositors.hyprland.enable`, and enable `<new-wm>`.
2. **Home side**: Create `modules/home/desktop/compositors/<new-wm>/default.nix` reading `my.home.desktop.defaults` for keybinds and optionally registering `matugen.targets.<new-wm>`.
3. **Switch contract**: Update `my.home.desktop.defaults.compositor`, `dpmsOffCmd`, and `dpmsOnCmd`.

#### Process D: Adding a New Host Machine
1. Generate `hardware-configuration.nix` into `hosts/<new-host>/hardware-configuration.nix`.
2. Create `hosts/<new-host>/default.nix` importing `../common`, `./hardware-configuration.nix`, and desired `profiles/`.
3. Add `<new-host> = myLib.mkSystem { hostname = "<new-host>"; ... };` in `flake.nix`.
