<div align="center">
  <img src="./assets/antigravity-app.png" alt="Google Antigravity App Logo" width="128" height="128" />
  <h1>Google Antigravity App on NixOS</h1>
  <p>Nix Flake packaging the official <a href="https://antigravity.google/product/antigravity-2/">Google Antigravity App</a> — your dedicated platform to orchestrate multiple autonomous AI agents in parallel across independent projects</p>

  <p>
    <a href="https://github.com/B-Shinchan/antigravity-app-nixos/actions/workflows/ci.yml"><img src="https://github.com/B-Shinchan/antigravity-app-nixos/actions/workflows/ci.yml/badge.svg" alt="CI Status" /></a>
    <a href="https://github.com/B-Shinchan/antigravity-app-nixos/actions/workflows/update.yml"><img src="https://github.com/B-Shinchan/antigravity-app-nixos/actions/workflows/update.yml/badge.svg" alt="Upstream Update" /></a>
    <a href="https://github.com/B-Shinchan/antigravity-app-nixos/releases"><img src="https://img.shields.io/github/v/release/B-Shinchan/antigravity-app-nixos?logo=github&label=Release" alt="Latest Release" /></a>
    <a href="https://nixos.org"><img src="https://img.shields.io/badge/Nix_Flake-blue?logo=nixos&logoColor=white" alt="Nix Flake" /></a>
    <a href="https://wayland.freedesktop.org/"><img src="https://img.shields.io/badge/Wayland-Ready-green?logo=wayland&logoColor=white" alt="Wayland Ready" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License" /></a>
  </p>
</div>

Nix Flake packaging the official **[Google Antigravity App](https://antigravity.google/product/antigravity-2/)** — your dedicated platform to orchestrate multiple autonomous AI agents in parallel across independent projects. Ships with NixOS & Home Manager modules, overlays, FHS bubblewrap sandboxing, native Wayland/X11 integration, SHA-256 SRI verification, and automated weekly updates via Google CDN.

---

## What is Google Antigravity App?

The [Google Antigravity App](https://antigravity.google/product/antigravity-2/) is Google's dedicated desktop platform to work with agents—allowing you to launch, monitor, and orchestrate multiple autonomous agents working in parallel across independent projects, with support for dynamic subagents, scheduled cron tasks, artifacts, custom skills/MCPs, and live voice transcription.

> [!NOTE]
> **Antigravity App vs. Antigravity IDE**:
> - **Antigravity App** (this repository): Google's standalone agent platform and mission control desktop application (`antigravity-app`). It provides the agent orchestration UI, artifact viewers, project management, and background language server.
> - **Antigravity IDE**: Google's agent-first code editor built on VS Code (`antigravity-ide`). If you are looking for the editor, see [B-Shinchan/antigravity-ide-nixos](https://github.com/B-Shinchan/antigravity-ide-nixos).
>
> Both applications can be installed and run concurrently with zero conflict in desktop docks, window switchers, or user data directories.

---

## Features

- **Official Upstream Binaries**: Packaged directly from Google's canonical distribution at `https://antigravity.google/download`.
- **Automated Updates**: A scheduled GitHub Actions workflow checks for new Google releases every Sunday at 09:37 IST, validates SHA-256 SRI hashes, runs automated tests, and updates the package without manual intervention.
- **Flawless Desktop Integration**: Standard Freedesktop desktop entries (`antigravity-app.desktop`), complete hicolor icon sets (16×16 to 1024×1024), and proper `StartupWMClass` matching.
- **Hardware Acceleration**: GPU-accelerated rendering under Wayland and X11 with Vulkan, VA-API, and OpenGL support.
- **Isolated User State**: Stores data in `~/.config/Antigravity` and `~/.gemini/antigravity`, completely isolated from other applications.

---

## Quick Start

Try Google Antigravity App without installing:

```bash
nix run github:B-Shinchan/antigravity-app-nixos
```

---

## Installation

### 1. In NixOS Configuration (`flake.nix`)

Add the repository to your flake inputs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    antigravity-app-nixos.url = "github:B-Shinchan/antigravity-app-nixos";
  };

  outputs = { self, nixpkgs, antigravity-app-nixos, ... }@inputs: {
    nixosConfigurations.yourhostname = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        # Method A: Use the included NixOS module
        antigravity-app-nixos.nixosModules.default
        {
          programs.antigravity-app.enable = true;
          # Ensure 3D graphics acceleration is enabled
          hardware.graphics.enable = true;
        }

        # OR Method B: Add directly to systemPackages
        # ({ pkgs, ... }: {
        #   environment.systemPackages = [
        #     inputs.antigravity-app-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default
        #   ];
        # })
      ];
    };
  };
}
```

### 2. With Home Manager

```nix
{ inputs, pkgs, ... }: {
  # Method A: Home Manager module
  imports = [ inputs.antigravity-app-nixos.homeManagerModules.default ];
  programs.antigravity-app.enable = true;

  # OR Method B: Direct package inclusion
  # home.packages = [
  #   inputs.antigravity-app-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default
  # ];
}
```

### 3. Using the Flake Overlay

```nix
{
  nixpkgs.overlays = [
    inputs.antigravity-app-nixos.overlays.default
  ];
}
```

Then reference `pkgs.antigravity-app` anywhere in your system or user configuration.

### 4. Imperative Installation

```bash
nix profile install github:B-Shinchan/antigravity-app-nixos
```

---

## Migrating from `antigravity-hub-nixos`

This repository was previously named `antigravity-hub-nixos` (`antigravity-hub`). To prevent breakage for existing configurations while migrating to the official `antigravity-app` naming:

- GitHub automatically redirects `github:B-Shinchan/antigravity-hub-nixos` to `github:B-Shinchan/antigravity-app-nixos`.
- `packages.x86_64-linux.antigravity-hub` and `overlays.default` (`pkgs.antigravity-hub`) remain available as compatibility aliases for `antigravity-app`.
- `$out/bin/antigravity-hub` is symlinked to `antigravity-app` so existing scripts and window manager keybindings continue to launch smoothly.
- `nixosModules.default` and `homeManagerModules.default` automatically migrate `programs.antigravity-hub.*` options to `programs.antigravity-app.*`.

Update your `flake.nix` input URL to `github:B-Shinchan/antigravity-app-nixos` and switch references from `antigravity-hub` to `antigravity-app` at your convenience.

---

## Desktop Environment & Window Identification

Starting in upstream `2.42.0`, the binary and Electron `desktopName` both use `antigravity-app` (`antigravity-app.desktop`).

To guarantee that your taskbar, dock, and window switcher associate the running window with the correct icon and title without colliding with `antigravity-ide`, this package provides:
- Canonical desktop entry: `/share/applications/antigravity-app.desktop` (`Exec=antigravity-app %U`, `Icon=antigravity-app`)
- Standardized `StartupWMClass` matching for Wayland and X11 compositors (GNOME, KDE, Niri, Sway, and Hyprland)

Both Antigravity App and Antigravity IDE can run side-by-side with independent dock icons and independent running-app indicators.

---

## Automated Update Architecture

This repository uses a two-phase GitHub Actions workflow that runs every Sunday at 09:37 IST (`04:07 UTC`):

```mermaid
flowchart TD
    A["Cron: Weekly on Sunday at 09:37 IST"] --> B["Inspect Official Google Download Page"]
    B --> C{"New Version Available?"}
    C -- "No" --> D["Exit 0: Up to date"]
    C -- "Yes" --> E["Download New Archive & Compute SRI Hash"]
    E --> F["Run Unit Tests & nix flake check"]
    F --> G["Build Derivation & Test Desktop Assets"]
    G --> H["Verify Launcher & Package Metadata"]
    H --> I{"All Checks Pass?"}
    I -- "Yes" --> J["Publish Job: Apply Candidate & Push Commit"]
    I -- "No" --> K["Fail Workflow: Do not publish"]
```

Updates are never committed unless:
1. The downloaded tarball is verified against Google's official download page and SHA-256 SRI hash.
2. The package compiles and all lint/style checks (`ruff`, `nixfmt`) pass.
3. Integration tests verify launcher executability and desktop file validity.

---

## 📌 Version Management & Pinning

This repository publishes structured [GitHub Releases](https://github.com/B-Shinchan/antigravity-app-nixos/releases) tracking each upstream Google Antigravity App release.

### Understanding Versions

1. **Upstream Application Version**: The official version released by Google (e.g., `2.42.0`, build `6194469217894400`).
2. **Nix Package Version**: Declared in `package.nix` (`version = "2.42.0"`) and exposed via Flake outputs (`packages.x86_64-linux.default.version`).
3. **GitHub Packaging Release**: Git tags formatted as `v<UPSTREAM_VERSION>` (e.g., `v2.42.0`). Packaging-only fixes use `v<UPSTREAM_VERSION>-<REVISION>` (e.g., `v2.42.0-1`).

### Pinning a Specific Release

By default, referencing `github:B-Shinchan/antigravity-app-nixos` tracks the latest release on `main`. To pin an exact validated version in your `flake.nix`:

```nix
inputs.antigravity-app-nixos.url = "github:B-Shinchan/antigravity-app-nixos/v2.42.0";
```

To update pinned inputs:

```bash
nix flake update antigravity-app-nixos
```

---

## Verification & Local Testing

You can run the full test suite locally:

```bash
# Verify flake checks, desktop validation, and unit tests
nix flake check --print-build-logs

# Run a dry-run upstream check
python3 scripts/update.py --dry-run

# Run updater test suite
python3 -m unittest discover -s tests -v
```

---

## Companion Applications

This package is part of a suite of official vendor AI applications packaged for NixOS:

| Application | Command | Repository |
| :--- | :--- | :--- |
| **ChatGPT Desktop** | `chatgpt` | [chatgpt-desktop-nixos](https://github.com/B-Shinchan/chatgpt-desktop-nixos) |
| **Claude Desktop** | `claude-desktop` | [claude-desktop-nixos](https://github.com/B-Shinchan/claude-desktop-nixos) |
| **Google Antigravity IDE** | `antigravity-ide` | [antigravity-ide-nixos](https://github.com/B-Shinchan/antigravity-ide-nixos) |
| **Google Antigravity App** | `antigravity-app` | [antigravity-app-nixos](https://github.com/B-Shinchan/antigravity-app-nixos) |

---

## Contributing

Contributions, bug reports, and suggestions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

---

## Security

Please report any security concerns privately as outlined in [SECURITY.md](SECURITY.md).

---

## License & Trademarks

- **Packaging & Code**: Licensed under the [MIT License](LICENSE).
- **Upstream Application**: Google Antigravity is a proprietary application provided by Google LLC under its own Terms of Service. This repository is an independent community packaging project and is not affiliated with or endorsed by Google LLC.
