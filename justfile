deploy MACHINE:
  nh os switch --build-host {{MACHINE}} --target-host {{MACHINE}}

# Move every stable-release input (nixpkgs, nix-darwin, home-manager, nixvim,
# catppuccin) to a new release, e.g. `just bump-release 27.05`. Flake inputs
# can't share a variable, so this rewrites the literal versions instead.
bump-release VERSION:
  #!/usr/bin/env bash
  set -euo pipefail
  new='{{VERSION}}'
  if [[ ! "$new" =~ ^[0-9]{2}\.(05|11)$ ]]; then
    echo "expected a release like 26.11, got '$new'" >&2
    exit 1
  fi
  # The current release is whatever the main nixpkgs input tracks
  old=$(sed -nE 's|^ *nixpkgs\.url = "github:nixos/nixpkgs/nixos-([0-9]+\.[0-9]+)";|\1|p' flake.nix)
  if [[ -z "$old" ]]; then
    echo "couldn't find the nixpkgs input's release in flake.nix" >&2
    exit 1
  fi
  if [[ "$old" == "$new" ]]; then
    echo "already on $new"
    exit 0
  fi
  # Only rewrite branch names on the current release, so pinned inputs like
  # nixos-24.11 are left alone. -i.bak works with both GNU and BSD sed.
  sed -i.bak -E "s/(nixos|nix-darwin|release)-${old//./\\.}\"/\1-${new}\"/g" flake.nix
  rm flake.nix.bak
  echo "flake.nix: $old -> $new"
  grep -n -- "-${new}\"" flake.nix
  nix flake lock
