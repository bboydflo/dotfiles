function tat --description "Attach to, or create, a tmux session named after the current directory"
    set -l name $argv[1]
    test -n "$name"; or set name (path basename -- $PWD)
    # tmux does not allow . or : in session names
    set name (string replace -ra '[.:]' - -- $name)

    if not set -q TMUX
        tmux new-session -A -s $name
        return
    end

    tmux has-session -t "=$name" 2>/dev/null; or tmux new-session -d -s $name
    tmux switch-client -t "=$name"
end
