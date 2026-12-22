# Shared by every platform. conf.d/ loads first: homebrew.fish, omarchy.fish.

set -q LANG; or set -gx LANG en_US.UTF-8
if not set -q EDITOR; and command -q nvim
    set -gx EDITOR nvim
end

fish_add_path -g ~/.local/bin

# Vite+ manages Node.js and npm/pnpm/yarn/bun. Keep node out of mise: mise puts
# its own tools back in front of PATH whenever the directory changes.
if test -f ~/.config/vite-plus/env.fish
    source ~/.config/vite-plus/env.fish
    fish_add_path -gm ~/.local/share/vite-plus/bin
end

# A standalone pnpm, when installed, goes ahead of the Vite+ shim
if test -d ~/.local/share/pnpm
    set -gx PNPM_HOME ~/.local/share/pnpm
    fish_add_path -gm $PNPM_HOME/bin
end

if command -q bat
    set -gx BAT_THEME ansi
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

status is-interactive; or exit

set -g fish_greeting

if command -q starship; and test "$TERM" != dumb
    starship init fish | source
end

if command -q zoxide
    zoxide init fish --cmd cd | source
    alias z cd
end

if command -q fzf
    set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border"
    fzf --fish 2>/dev/null | source # needs fzf 0.48 or later
    alias f fzf
    alias ff "fzf --preview 'bat --style=numbers --color=always {}'"
    function eff --description "Find a file and open it in the editor"
        set -l file (ff); and test -n "$file"; and eval $EDITOR (string escape -- $file) $argv
    end
end

if command -q eza
    alias ls 'eza -lh --group-directories-first --icons=auto'
    alias lsa 'ls -a'
    alias lt 'eza --tree --level=2 --long --icons --git'
    alias lta 'lt -a'
    alias ll 'eza -lg --icons=auto'
    alias lla 'll -a'
end

if command -q bat
    alias cat 'bat --style=numbers --paging=never'
end

function n --description "Open Neovim, in the current directory by default"
    if test (count $argv) -eq 0
        command nvim .
    else
        command nvim $argv
    end
end

alias d docker

abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a g git
abbr -a gcm 'git commit -m'
abbr -a gcam 'git commit -a -m'
abbr -a gcad 'git commit -a --amend'
