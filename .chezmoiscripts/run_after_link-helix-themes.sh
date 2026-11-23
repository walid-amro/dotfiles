#!/usr/bin/env bash
set -euo pipefail

themes="$HOME/.config/helix/themes"
cd "$themes" 2>/dev/null || exit 0
shopt -s nullglob

link() {  # link <path relative to $themes>
  local src=$1 dest
  dest=$(basename "$src")
  if [[ -e $dest && ! -L $dest ]]; then
    echo "helix-themes: skipping $dest (a regular file already exists)" >&2
    return
  fi
  ln -sfn "$src" "$dest"
}

# sgob/helix-themes: every .toml at the repo root
for f in repos/sgob/helix-themes/*.toml; do
  link "$f"
done

# wolf/alabaster-for-helix: every file under helix/dot-config/helix/themes
for f in repos/wolf/alabaster-for-helix/helix/dot-config/helix/themes/*; do
  [[ -f $f ]] && link "$f"
done

# Remove links into repos/ whose target disappeared upstream
for l in *; do
  if [[ -L $l && $(readlink "$l") == repos/* && ! -e $l ]]; then
    rm -- "$l"
  fi
done
