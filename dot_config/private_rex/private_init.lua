-- Herdr-style prefix shortcuts for Rex.
-- Press Ctrl+A, release it, then press the second key. Escape cancels.
-- Source: ~/.config/herdr/config.toml and Herdr's default key bindings.
-- Rex sessions correspond to Herdr workspaces. Tabs and panes keep their names.
-- Remove this file and run `rex config reload` to restore Rex defaults.
-- Ctrl+H/J/K/L first navigate Neovim windows; at an editor edge the
-- ~/.config/nvim/after/plugin/herdr_nav.lua integration hands focus to Rex.
-- Ordinary terminal applications navigate Rex directly. Prefix keys still work.
require("vim_navigation")(rex)

-- Sidebar, settings and command palette (Rex's shortcut-help equivalent).
rex.bind("ctrl+a>b", "client.sidebar.toggle")
rex.bind("ctrl+a>s", "client.settings")
rex.bind("ctrl+a>shift+/", "client.palette.toggle")
rex.bind("ctrl+a>shift+r", "client.config.reload")

-- Workspaces (sessions in Rex).
rex.bind("ctrl+a>shift+n", "session.new")
rex.bind("ctrl+a>shift+w", "session.rename")
rex.bind("ctrl+a>shift+d", "herdr_close_session")
rex.bind("ctrl+a>w", "session.switch")
rex.bind("ctrl+a>g", "session.switch")

-- Tabs.
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>shift+t", "client.tab.rename")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>shift+x", "herdr_close_tab")
-- Ctrl+A then 1..9 selects a tab within the focused session only.
require("session_tabs")(rex)

-- Splits: the local Herdr config changes the horizontal split key to D.
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>d", "pane.split", { direction = "down" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>tab", "pane.focus_next")
rex.bind("ctrl+a>shift+tab", "pane.focus_previous")
rex.bind("ctrl+a>shift+p", "pane.rename")
rex.bind("ctrl+a>x", "herdr_close_pane")
rex.bind("ctrl+a>z", "pane.zoom")

-- Send literal Ctrl+A to the terminal (for example, shell start-of-line).
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Native keyboard copy/selection mode, with Rex's own copy-mode controls.
-- Movement and selection happen in terminal scrollback, not in the program.
rex.bind("ctrl+a>[", "pane.copy_mode.enter")

-- Move/rearrange panes using the same shifted direction keys as Herdr.
-- Rex calls this Move Pane; layouts need not swap exactly as Herdr does.
rex.bind("ctrl+a>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.move", { direction = "right" })

-- Resize mode: Ctrl+A then R, followed by H/J/K/L or arrow keys.
-- Shift takes larger steps; = balances splits; Escape/Enter/Q exits.
-- Exclusive mode prevents accidental typing into the foreground program.
rex.mode("herdr-resize", { exclusive = true })
rex.bind("ctrl+a>r", "client.mode.enter", { name = "herdr-resize" })
local directions = { h = "left", j = "down", k = "up", l = "right",
                     left = "left", down = "down", up = "up", right = "right" }
for key, direction in pairs(directions) do
  rex.bind("herdr-resize/" .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("herdr-resize/shift+" .. key, "pane.resize", { direction = direction, amount = 15 })
end
rex.bind("herdr-resize/=", "pane.balance")
rex.bind("herdr-resize/escape", "client.mode.exit")
rex.bind("herdr-resize/enter", "client.mode.exit")
rex.bind("herdr-resize/q", "client.mode.exit")

-- Confirm every close. X closes the pane, its last tab, or its last session;
-- Shift+X closes the tab and Shift+D closes the session. Close is first for Enter.
-- Ctrl+X alone is intentionally left to the terminal program.
require("herdr_close")(rex)

-- Not mapped to misleading substitutes: Herdr-only worktrees, agent indexing,
-- detach and external scrollback-editor commands. Neovim integration is above.
