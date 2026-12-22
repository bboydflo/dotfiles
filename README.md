# Dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). One repo for macOS, Omarchy, Arch and other Linux.

## Set up a machine

`chezmoi init` clones this repo (from `github.com/bboydflo/dotfiles`) into `~/development/dotfiles`, so no separate `git clone` is needed. If you already have a checkout somewhere else, pass that path to `--source`.

**macOS**

```sh
xcode-select --install
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin
~/.local/bin/chezmoi init --source ~/development/dotfiles bboydflo
~/.local/bin/chezmoi diff
~/.local/bin/chezmoi apply
```

**Arch and Omarchy**

```sh
sudo pacman -S --needed chezmoi git
chezmoi init --source ~/development/dotfiles bboydflo
chezmoi diff
chezmoi apply
```

On other Linux distributions, [install chezmoi](https://www.chezmoi.io/install/) and run the same `chezmoi` commands. You get the config, but you install the packages yourself.

`init` asks for a profile (personal or work) and your git name and email. The answers stay in `~/.config/chezmoi/chezmoi.toml` on that machine.

> `chezmoi apply` replaces existing files without a backup. Read the `chezmoi diff` first, and copy aside anything you want to keep.

Then:

- **Vite+** manages Node.js and package managers. Homebrew installs it on macOS; run `vp` once to finish the setup. On Linux: `curl -fsSL https://vite.plus | bash`.
- **SSH key**: `ssh-keygen -t ed25519 -C "<email>"`, then `ssh-add ~/.ssh/id_ed25519` (on macOS add `--apple-use-keychain`), then `gh ssh-key add ~/.ssh/id_ed25519.pub`. Hosts for one machine go in `~/.ssh/config.d/`.
- **Rex**: set the theme and font in the app (`cmd+,`).
- **Tinycast** replaces Raycast. In its welcome screen, pick the launcher shortcut, turn on Launch at login and import a Raycast `.rayconfig` export if you have one. Turn on **Settings → Window Management** and give Tinycast Accessibility access: the Hyper-key window shortcuts in Karabiner call `tinycast://window-command/…` links, and each one asks once; choose **Always Allow**. On a Mac that still has Raycast: `brew uninstall --cask raycast`.
- **Work profile on Linux**: install [Git Credential Manager](https://github.com/git-ecosystem/git-credential-manager) yourself; git uses it for non-GitHub hosts.

### Moving a Mac from the old layout

- The first apply deletes the files only the old layout deployed, listed in `home/.chezmoiremove`, including `~/.config/alacritty` and `~/.profile`. Delete `home/.chezmoiremove` once every Mac is moved.
- `~/.config/karabiner` becomes a link to `karabiner/`. If you changed settings in the Karabiner app since the last commit, copy the live `karabiner.json` into `karabiner/` first.
- Run `rex keymap` and check that the actions in `home/dot_config/rex/keys.lua` exist.

## Daily use

| Task | Command |
| --- | --- |
| Edit a file | Edit it in `home/`, or run `chezmoi edit <file>` |
| Preview and apply | `chezmoi diff`, `chezmoi apply` |
| Save an edit made in `~` | `chezmoi re-add <file>` (not for `.tmpl` files) |
| Pull and apply | `chezmoi update` |
| Test every platform | `bash tests/render.sh` |
| Run the setup scripts again | `chezmoi state delete-bucket --bucket=entryState`, then `chezmoi apply` |

## Change things

- **Add a file:** `chezmoi add ~/.config/foo/config`
- **Differs per platform:** `chezmoi chattr +template <file>`, then use `{{ if eq .platform "macos" }}`. The platforms are `macos`, `omarchy`, `arch` and `linux`.
- **Only on some platforms:** add it to `home/.chezmoiignore`.
- **Differs for work:** use `{{ if eq .profile "work" }}`.
- **Add a package:** edit `packages/Brewfile` or `packages/arch.txt`. The next apply installs it. `Brewfile.personal` and `Brewfile.work` only apply to that profile.
- **Secrets:** never in this repo. It is public.

## Layout

| Path | Contents |
| --- | --- |
| `home/` | Everything that ends up in `~` |
| `home/.chezmoiscripts/` | Packages, login shell, plugins, macOS settings |
| `packages/` | Package lists |
| `karabiner/` | `~/.config/karabiner` links here, so changes made in the app show up in `git status` |
| `tests/` | Render test, also run in CI |

On Omarchy, tmux and Alacritty are left to Omarchy. In Omarchy's ghostty config, chezmoi only sets `command = fish` and leaves the rest to Omarchy and its theme and font tools.
