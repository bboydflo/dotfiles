# Omarchy only. Its PATH/env bootstrap is inherited from the session
# (bash login shell / uwsm), so it is not repeated here.

set -q EDITOR; or set -gx EDITOR "omarchy-launch-editor --inline"
set -gx SUDO_EDITOR $EDITOR
set -gx BROWSER omarchy-launch-browser

status is-interactive; or exit

if command -q mise
    mise activate fish | source
end

# Omarchy's agent-account dispatchers stay first on PATH. Registered after the
# mise hook so it runs last; mise re-prepends its own entries on each prompt.
function _omarchy_prioritize_agent_accounts_path --on-event fish_prompt --on-variable PWD
    set -l dir $HOME/.local/state/omarchy/agent-accounts/bin
    test -d $dir; or return
    test "$PATH[1]" = "$dir"; and return
    set -gx PATH $dir (string match -v -- $dir $PATH)
end

function open
    xdg-open $argv >/dev/null 2>&1 &
    disown
end

alias a 'omarchy-agent --inline'
alias c 'opencode --auto'
alias cx 'printf "\033[2J\033[3J\033[H"; and claude --permission-mode auto'
alias cy 'codex --approve-for-me'
alias ca 'agy --dangerously-skip-permissions'
alias r rails
alias t 'tmux attach || tmux new -s Work'
alias h herdr
alias ic 'tdl c'
alias ix 'tdl cx'
alias icx 'tdl c cx'
alias mup 'MISE_MINIMUM_RELEASE_AGE=0 mise up'
