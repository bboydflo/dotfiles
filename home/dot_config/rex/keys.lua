-- Only what differs from the Rex for Mac defaults, to match the tmux shortcuts
-- in the ghostty config. Keys in [brackets] are physical, whatever the layout.
-- Defaults: https://www.superlogical.com/rex/docs/reference/mac-actions

rex.bind("cmd+[Backslash]", "pane.split", { direction = "right" })
rex.bind("cmd+alt+[Backslash]", "pane.split", { direction = "down" })

for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("cmd+" .. direction, "pane.focus", { direction = direction })
end

rex.bind("cmd+shift+left", "client.tab.previous")
rex.bind("cmd+shift+right", "client.tab.next")

rex.bind("cmd+z", "pane.zoom")
rex.bind("cmd+b", "pane.move_to_new_tab")
rex.bind("cmd+j", "pane.go_to")
rex.bind("cmd+r", "client.config.reload")
