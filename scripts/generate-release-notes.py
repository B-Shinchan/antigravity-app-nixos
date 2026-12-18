#!/usr/bin/env python3
"""Generate structured GitHub Release notes for Google Antigravity App."""

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE_FILE = ROOT / "package.nix"


def main():
    tag = sys.argv[1] if len(sys.argv) > 1 else ""
    if not PACKAGE_FILE.exists():
        sys.exit(f"Error: {PACKAGE_FILE} not found")

    content = PACKAGE_FILE.read_text()

    # Extract version
    version_match = re.search(r'version = "([^"]+)";', content)
    version = version_match.group(1) if version_match else "unknown"

    # Extract hash
    hash_match = re.search(r'hash = "(sha256-[^"]+)";', content)
    sri_hash = hash_match.group(1) if hash_match else "unknown"

    # Extract download URL and build ID
    url_match = re.search(
        r'url = "(https://storage\.googleapis\.com/antigravity-public/antigravity-(?:hub|app)/([0-9.]+)-([0-9]+)/linux-x64/Antigravity[^"]*\.tar\.gz)";',
        content,
    )
    if url_match:
        url = url_match.group(1)
        build = url_match.group(3)
    else:
        build = "unknown"
        url = f"https://storage.googleapis.com/antigravity-public/antigravity-hub/{version}/linux-x64/Antigravity.tar.gz"

    if not tag:
        tag = f"v{version}"

    # Determine title
    rev_match = re.search(r"-([0-9]+)$", tag)
    if rev_match:
        title = f"Google Antigravity App v{version} (Packaging Revision {rev_match.group(1)})"
    else:
        title = f"Google Antigravity App v{version} (NixOS Release)"

    body = f"""### Google Antigravity App `{version}` (Build `{build}`)

Official vendor binary packaging of **Google Antigravity App** for NixOS.

#### Upstream Artifact Details

| Property | Value |
| :--- | :--- |
| **Application** | Google Antigravity App |
| **Upstream Version** | `{version}` |
| **Build Identifier** | `{build}` |
| **Upstream Source** | [Official Google Cloud Storage Archive]({url}) |
| **x86_64-linux SRI** | `{sri_hash}` |

#### Automated CI Verification

- **Flake Evaluation**: Verified Flake outputs and Nix formatting (`nix flake check`)
- **Package Build**: Compiled sandboxed FHS environment with bubblewrap (`nix build`)
- **Desktop Integration**: Validated XDG desktop entry (`antigravity-app.desktop`) and icon specification
- **Runtime Check**: Executable launcher and package metadata check (`scripts/check-runtime.sh`)

#### Installation & Pinning

##### Immediate Run
```bash
nix run github:B-Shinchan/antigravity-app-nixos/{tag}
```

##### Flake Input (`flake.nix`)
Pin this specific release in your system flake:
```nix
inputs.antigravity-app.url = "github:B-Shinchan/antigravity-app-nixos/{tag}";
```

##### NixOS Module (`configuration.nix`)
```nix
imports = [ inputs.antigravity-app.nixosModules.default ];
programs.antigravity-app.enable = true;
```

##### Home Manager (`home.nix`)
```nix
imports = [ inputs.antigravity-app.homeManagerModules.default ];
programs.antigravity-app.enable = true;
```

---
> [!NOTE]
> **Antigravity App vs. Antigravity IDE**:
> - **Antigravity App** (this repository): Google's dedicated agentic platform and mission control application (`antigravity-app`).
> - **Antigravity IDE**: Google's agent-first code editor built on VS Code (`antigravity-ide`), packaged at [B-Shinchan/antigravity-ide-nixos](https://github.com/B-Shinchan/antigravity-ide-nixos).
>
> Both applications can run simultaneously with fully isolated desktop identities and window matching.
"""

    if output := os.environ.get("GITHUB_OUTPUT"):
        with open(output, "a") as f:
            f.write(f"title={title}\n")

    print(body.strip())


if __name__ == "__main__":
    main()
