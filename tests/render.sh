#!/bin/bash
# Renders the dotfiles for every platform into a temporary directory and checks
# the result. Runs no install scripts and does not touch your home directory.
# Checks whose tool is not installed are skipped.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

has() { command -v "$1" >/dev/null; }
fail() { echo "FAIL: $*" >&2; exit 1; }
for tool in fish zsh ghostty shellcheck starship rex; do
  has "$tool" || echo "skipping $tool checks: not installed"
done

for target in macos omarchy arch linux macos/work linux/work; do
  platform=${target%/*} profile=personal
  if [ "$target" != "$platform" ]; then profile=${target#*/}; fi
  run=$platform-$profile
  home=$tmp/$run
  mkdir -p "$home"
  os=linux arch=amd64
  if [ "$platform" = macos ]; then os=darwin arch=arm64; fi
  cat >"$tmp/$run.toml" <<EOF
sourceDir = "$repo"
[data]
platform = "$platform"
profile = "$profile"
name = "Test User"
email = "test@example.com"
EOF
  cm() {
    chezmoi --config "$tmp/$run.toml" --destination "$home" \
      --persistent-state "$tmp/$run.db" --cache "$tmp/cache" \
      --override-data "{\"chezmoi\":{\"os\":\"$os\",\"arch\":\"$arch\"}}" "$@"
  }
  cm apply --force --exclude scripts,externals
  [ -z "$(cm status --exclude scripts,externals)" ] || fail "$platform: apply is not idempotent"

  # Which files belong to which platform
  expect() {
    local want=$1 path=$2 got=no
    if [ -e "$home/$path" ]; then got=yes; fi
    [ "$got" = "$want" ] || fail "$platform: $path present=$got, expected $want"
  }
  mac=no omarchy=no tmux=yes
  if [ "$platform" = macos ]; then mac=yes; fi
  if [ "$platform" = omarchy ]; then omarchy=yes tmux=no; fi
  expect yes .config/fish/config.fish
  expect yes .config/ghostty/config
  expect yes .config/starship.toml
  expect yes .ssh/config
  expect "$mac" .config/rex/init.lua
  expect "$mac" .config/karabiner/karabiner.json
  expect "$mac" .zprofile
  expect "$omarchy" .config/fish/conf.d/omarchy.fish
  expect "$tmux" .config/tmux/tmux.conf
  expect no README.md

  external=$(cm managed --include externals)
  [ -n "$external" ] || [ "$tmux" = no ] || fail "$platform: tpm is missing"
  [ -z "$external" ] || [ "$tmux" = yes ] || fail "$platform: unexpected external $external"

  git config --file "$home/.gitconfig" --list >/dev/null
  # Git Credential Manager only on work machines; GitHub always goes through gh
  gcm=$(git config --file "$home/.gitconfig" --get-all credential.helper | grep -c manager || true)
  [ "$gcm" = "$([ "$profile" = work ] && echo 1 || echo 0)" ] || fail "$run: Git Credential Manager set=$gcm"
  [ "$(git config --file "$home/.gitconfig" --get-all credential.https://github.com.helper | tail -1)" = '!gh auth git-credential' ] ||
    fail "$run: github.com does not use gh"
  if has fish; then
    find "$home/.config/fish" -name '*.fish' -print0 | xargs -0 -n1 fish --no-execute
  fi
  if has zsh; then zsh -n "$home/.zshrc"; fi
  if has ghostty; then ghostty +validate-config --config-file="$home/.config/ghostty/config"; fi
  if has rex && [ "$mac" = yes ]; then rex config check "$home/.config/rex/init.lua" >/dev/null; fi
  if has starship; then
    warnings=$(TERM=xterm-256color STARSHIP_CONFIG=$home/.config/starship.toml starship prompt 2>&1 >/dev/null)
    [ -z "$warnings" ] || fail "starship: $warnings"
  fi

  for script in "$repo"/home/.chezmoiscripts/*.tmpl; do
    out=$tmp/$run-$(basename "$script" .tmpl)
    cm execute-template <"$script" >"$out"
    grep -q '[^[:space:]]' "$out" || continue # chezmoi skips blank scripts too
    [ "$(head -c 2 "$out")" = '#!' ] || fail "$platform: $(basename "$script") has no shebang"
    bash -n "$out"
    if has shellcheck; then shellcheck "$out"; fi
  done
  if [ "$platform" = macos ]; then
    gcm=$(grep -c '^cask "git-credential-manager"' "$tmp/$run-run_onchange_after_10-packages.sh" || true)
    [ "$gcm" = "$([ "$profile" = work ] && echo 1 || echo 0)" ] || fail "$run: Brewfile.work included=$gcm"
  fi
  echo "ok: $run"
done
